import 'package:asmrapp/core/audio/events/playback_event.dart';
import 'package:asmrapp/core/audio/models/audio_track_info.dart';
import 'package:asmrapp/core/audio/models/play_mode.dart';
import 'package:asmrapp/core/audio/models/playback_context.dart';
import 'package:asmrapp/core/history/playback_history_repository.dart';
import 'package:asmrapp/core/subtitle/i_subtitle_service.dart';
import 'package:asmrapp/utils/logger.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:asmrapp/core/audio/i_audio_player_service.dart';
import 'package:asmrapp/core/audio/models/subtitle.dart';
import 'dart:async';
import 'package:asmrapp/core/subtitle/subtitle_loader.dart';
import 'package:asmrapp/core/audio/events/playback_event_hub.dart';

class PlayerViewModel extends ChangeNotifier {
  final IAudioPlayerService _audioService;
  final PlaybackEventHub _eventHub;
  final ISubtitleService _subtitleService;
  final _subtitleLoader = SubtitleLoader();

  final _historyRepository = GetIt.I<PlaybackHistoryRepository>();
  int? _lastRecordedWorkId;

  bool _isPlaying = false;
  Duration? _position;
  Duration? _duration;
  Subtitle? _currentSubtitle;
  double _speed = 1.0;
  PlayMode _playMode = PlayMode.sequence;
  Timer? _sleepTimer;
  int? _sleepRemainingSeconds;

  Duration? _repeatStart; // A点
  Duration? _repeatEnd;   // B点
  bool _isRepeatSeeking = false;

  final List<StreamSubscription> _subscriptions = [];

  static const _tag = 'PlayerViewModel';

  PlayerViewModel({
    required IAudioPlayerService audioService,
    required PlaybackEventHub eventHub,
    required ISubtitleService subtitleService,
  }) : _audioService = audioService,
       _eventHub = eventHub,
       _subtitleService = subtitleService {
    _initStreams();
    _requestInitialState();
  }

  void _initStreams() {
    // 播放状态事件
    _subscriptions.add(
      _eventHub.playbackState.listen(
        (event) {
          _isPlaying = event.state.playing;
          _position = event.position;
          _duration = event.duration;
          notifyListeners();
          // 再生開始時に再生履歴を記録（直前と同じ workId のときはスキップ）
          if (event.state.playing) {
            _recordPlaybackHistory(event.position);
          } else {
            // 一時停止/停止時は記録済み ID をリセットし、同一作品の再開時も記録できるようにする
            _lastRecordedWorkId = null;
          }
        },
        onError: (error) => debugPrint('$_tag - 播放状态流错误: $error'),
      ),
    );

    // 音轨变更事件
    _subscriptions.add(
      _eventHub.trackChange.listen(
        (event) {
          // A/B点は曲ごとの情報のため、トラック変更時にリセットする
          _repeatStart = null;
          _repeatEnd = null;
          _isRepeatSeeking = false;
          notifyListeners();
        },
        onError: (error) => debugPrint('$_tag - 音轨变更流错误: $error'),
      ),
    );

    // 播放进度事件
    _subscriptions.add(
      _eventHub.playbackProgress.listen(
        (event) {
          _position = event.position;
          _checkRepeatBoundary();
          if (_position != null) {
            _subtitleService.updatePosition(_position!);
          }
          notifyListeners();
        },
        onError: (error) => debugPrint('$_tag - 播放进度流错误: $error'),
      ),
    );

    // 上下文变更事件
    _subscriptions.add(
      _eventHub.contextChange.listen(
        (event) async {
          try {
            if (_playMode != event.context.playMode) {
              _playMode = event.context.playMode;
              notifyListeners();
            }
            await _loadSubtitleIfAvailable(event.context);
            // 如果有保存的位置，在字幕加载完成后更新位置
            if (_position != null) {
              _subtitleService.updatePosition(_position!);
            }
          } catch (e) {
            try {
              _subtitleService.clearSubtitle();
            } catch (_) {
              // clear自体は失敗しても無視する
            }
            debugPrint('$_tag - 字幕ロードに失敗: $e');
          }
        },
        onError: (error) => debugPrint('$_tag - 上下文流错误: $error'),
      ),
    );

    // 使用新添加的 initialState 流
    _subscriptions.add(
      _eventHub.initialState.listen(
        (event) async {
          try {
            if (event.track != null) {
              notifyListeners();
            }
            if (event.context != null) {
              _playMode = event.context!.playMode;
              await _loadSubtitleIfAvailable(event.context!);
            }
          } catch (e) {
            try {
              _subtitleService.clearSubtitle();
            } catch (_) {
              // clear自体は失敗しても無視する
            }
            debugPrint('$_tag - 字幕ロードに失敗: $e');
          }
        },
        onError: (error) => debugPrint('$_tag - 初始状态流错误: $error'),
      ),
    );

    _initSubtitleStreams();
  }

  void _initSubtitleStreams() {
    _subscriptions.add(
      _subtitleService.subtitleStream.listen(
        (subtitleList) {
          debugPrint('$_tag - 字幕列表更新: ${subtitleList != null ? '已加载' : '未加载'}');
        },
        onError: (error) => debugPrint('$_tag - 字幕流错误: $error'),
      ),
    );

    _subscriptions.add(
      _subtitleService.currentSubtitleStream.listen(
        (subtitle) {
          _currentSubtitle = subtitle;
          notifyListeners();
        },
        onError: (error) => debugPrint('$_tag - 当前字幕流错误: $error'),
      ),
    );
  }

  bool get isPlaying => _isPlaying;
  Duration? get position => _position;
  Duration? get duration => _duration;
  Subtitle? get currentSubtitle => _currentSubtitle;
  double get speed => _speed;
  // audio サービス側の context が正とする (復元直後も正しく表示するため)。
  PlayMode get playMode => _audioService.currentContext?.playMode ?? _playMode;

  bool get isSleepTimerActive => _sleepRemainingSeconds != null;
  int? get sleepRemainingSeconds => _sleepRemainingSeconds;

  Duration? get repeatStart => _repeatStart;
  Duration? get repeatEnd => _repeatEnd;
  bool get isRepeatActive => _repeatStart != null && _repeatEnd != null;

  void setRepeatPointA() {
    _repeatStart = _position ?? Duration.zero;
    _repeatEnd = null; // B点リセット
    notifyListeners();
  }

  void setRepeatPointB() {
    final pos = _position ?? Duration.zero;
    if (_repeatStart != null && pos > _repeatStart!) {
      _repeatEnd = pos;
      notifyListeners();
    }
  }

  void clearRepeat() {
    _repeatStart = null;
    _repeatEnd = null;
    _isRepeatSeeking = false;
    notifyListeners();
  }

  // 呼び出し: playbackProgress stream 内で
  void _checkRepeatBoundary() {
    if (!isRepeatActive) return;
    if (_isRepeatSeeking) return;
    final pos = _position;
    final end = _repeatEnd;
    final start = _repeatStart;
    if (pos != null && end != null && start != null && pos >= end) {
      _isRepeatSeeking = true;
      // 高頻度Streamによる多重seek・順序逆転を防ぐため、一度だけseekし、
      // 完了まで再入を抑止する。楽観的に位置を更新して即時再トリガも防ぐ。
      _position = start;
      unawaited(
        seek(start).then((_) {
          _isRepeatSeeking = false;
        }).catchError((Object e) {
          _isRepeatSeeking = false;
          debugPrint('$_tag - ABリピートseekに失敗: $e');
        }),
      );
    }
  }

  Future<void> playPause() async {
    if (_isPlaying) {
      await _audioService.pause();
    } else {
      await _audioService.resume();
    }
  }

  Future<void> pause() async {
    await _audioService.pause();
  }

  Future<void> seek(Duration position) async {
    await _audioService.seek(position);
  }

  Future<void> previous() async {
    await _audioService.previous();
  }

  Future<void> next() async {
    await _audioService.next();
  }

  Future<void> setSpeed(double speed) async {
    try {
      await _audioService.setSpeed(speed);
      _speed = speed;
      notifyListeners();
    } catch (e) {
      debugPrint('$_tag - 设置播放速度失败: $e');
    }
  }

  Future<void> setPlayMode(PlayMode mode) async {
    if (playMode == mode) return;
    try {
      await _audioService.setPlayMode(mode);
      _playMode = mode;
      notifyListeners();
    } catch (e) {
      debugPrint('$_tag - 再生モード切替に失敗: $e');
    }
  }

  Future<void> cyclePlayMode() async {
    switch (playMode) {
      case PlayMode.single:
        await setPlayMode(PlayMode.loop);
      case PlayMode.loop:
        await setPlayMode(PlayMode.sequence);
      case PlayMode.sequence:
        await setPlayMode(PlayMode.single);
    }
  }

  void setSleepTimer(Duration duration) {
    cancelSleepTimer();
    _sleepRemainingSeconds = duration.inSeconds;
    notifyListeners();
    _sleepTimer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      if (_sleepRemainingSeconds == null || _sleepRemainingSeconds! <= 1) {
        cancelSleepTimer();
        await pause();
        return;
      }
      _sleepRemainingSeconds = _sleepRemainingSeconds! - 1;
      notifyListeners();
    });
  }

  void cancelSleepTimer() {
    _sleepTimer?.cancel();
    _sleepTimer = null;
    _sleepRemainingSeconds = null;
    notifyListeners();
  }

  void setSleepAtTrackEnd() {
    final pos = _position ?? Duration.zero;
    final dur = _duration ?? Duration.zero;
    final remaining = dur - pos;
    if (remaining.inSeconds > 0) {
      setSleepTimer(remaining);
    }
  }

  Future<void> stop() async {
    await _audioService.stop();
    _position = Duration.zero;
    notifyListeners();
  }

  @override
  void dispose() {
    _sleepTimer?.cancel();
    _repeatStart = null;
    _repeatEnd = null;
    _isRepeatSeeking = false;
    for (var subscription in _subscriptions) {
      subscription.cancel();
    }
    _subscriptions.clear();
    super.dispose();
  }

  // 请求初始状态
  void _requestInitialState() {
    _eventHub.emit(RequestInitialStateEvent());
  }

  // 修改字幕加载方法，返回 Future 以便等待加载完成
  Future<void> _loadSubtitleIfAvailable(PlaybackContext context) async {
    final subtitleFile = _subtitleLoader.findSubtitleFile(
      context.currentFile,
      context.files
    );
    if (subtitleFile?.mediaDownloadUrl != null) {
      await _subtitleService.loadSubtitle(subtitleFile!.mediaDownloadUrl!);
    } else {
      _subtitleService.clearSubtitle();
      AppLogger.debug('未找到字幕文件，清除现有字幕');
    }
  }

  AudioTrackInfo? get currentTrackInfo => _audioService.currentTrack;
  PlaybackContext? get currentContext => _audioService.currentContext;

  void _recordPlaybackHistory(Duration position) async {
    try {
      final work = _audioService.currentContext?.work;
      if (work == null) return;
      final workId = work.id;
      if (workId == null) return;
      if (workId == _lastRecordedWorkId) return;
      _lastRecordedWorkId = workId;

      final track = _audioService.currentTrack;
      await _historyRepository.record(
        workId: workId,
        title: work.title ?? '',
        sourceId: work.sourceId ?? '',
        coverUrl: track?.coverUrl ?? work.mainCoverUrl ?? '',
        positionMs: position.inMilliseconds,
      );
    } catch (e) {
      debugPrint('$_tag - 再生履歴の記録に失敗: $e');
    }
  }

  Future<void> seekToNextLyric() async {
    final currentSubtitle = _subtitleService.currentSubtitleWithState;
    final subtitleList = _subtitleService.subtitleList;
    
    if (currentSubtitle != null && subtitleList != null) {
      final nextSubtitle = currentSubtitle.subtitle.getNext(subtitleList);
      if (nextSubtitle != null) {
        await seek(nextSubtitle.start);
      }
    }
  }

  Future<void> seekToPreviousLyric() async {
    final currentSubtitle = _subtitleService.currentSubtitleWithState;
    final subtitleList = _subtitleService.subtitleList;
    
    if (currentSubtitle != null && subtitleList != null) {
      final previousSubtitle = currentSubtitle.subtitle.getPrevious(subtitleList);
      if (previousSubtitle != null) {
        await seek(previousSubtitle.start);
      }
    }
  }
}
