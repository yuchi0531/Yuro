import 'package:asmrapp/utils/logger.dart';
import 'package:just_audio/just_audio.dart';
import '../models/play_mode.dart';
import '../models/playback_context.dart';
import '../state/playback_state_manager.dart';
import '../utils/playlist_builder.dart';
import '../utils/audio_error_handler.dart';
import 'package:asmrapp/data/models/files/child.dart';
import 'package:asmrapp/data/models/works/work.dart';


class PlaybackController {
  final AudioPlayer _player;
  final PlaybackStateManager _stateManager;
  final ConcatenatingAudioSource _playlist;

  PlaybackController({
    required AudioPlayer player,
    required PlaybackStateManager stateManager,
    required ConcatenatingAudioSource playlist,
  }) : _player = player,
       _stateManager = stateManager,
       _playlist = playlist;

  // 基础播放控制
  Future<void> play() => _player.play();
  Future<void> pause() => _player.pause();
  Future<void> stop() => _player.stop();
  Future<void> seek(Duration position, {int? index}) => _player.seek(position, index: index);

  // 播放速度
  Future<void> setSpeed(double speed) async {
    await _player.setSpeed(speed);
  }

  // 再生モード切替: context を更新し、just_audio の LoopMode に反映。
  // 永続化は既存の PlaybackState 経路 (saveState -> SharedPreferences) に乗せる。
  Future<void> setPlayMode(PlayMode mode) async {
    final context = _stateManager.currentContext;
    if (context == null || context.playMode == mode) return;
    _stateManager.updateContext(context.copyWithMode(mode));
    await _applyLoopMode(mode);
    await _stateManager.saveState();
  }
  
  // 播放列表控制
  Future<void> next() async {
    try {
      AppLogger.debug('尝试切换下一曲');
      if (_stateManager.currentContext == null) {
        AppLogger.debug('当前上下文为空，无法切换下一曲');
        return;
      }

      if (_player.hasNext) {
        AppLogger.debug('执行切换到下一曲');
        await _player.seekToNext();
      } else {
        AppLogger.debug('没有下一曲可切换');
      }
    } catch (e, stack) {
      AppLogger.error('切换下一曲失败', e, stack);
      AudioErrorHandler.handleError(
        AudioErrorType.playback,
        '次の曲へ切り替え',
        e,
        stack,
      );
    }
  }

  Future<void> previous() async {
    try {
      AppLogger.debug('尝试切换上一曲');
      if (_stateManager.currentContext == null) {
        AppLogger.debug('当前上下文为空，无法切换上一曲');
        return;
      }

      if (_player.hasPrevious) {
        final previousFile = _stateManager.currentContext!.getPreviousFile();
        AppLogger.debug('获取到上一个文件: ${previousFile?.title}');
        if (previousFile != null) {
          _updateTrackAndContext(
            previousFile,
            _stateManager.currentContext!.work
          );
          AppLogger.debug('执行切换到上一曲');
          await _player.seekToPrevious();
        }
      } else {
        AppLogger.debug('没有上一曲可切换');
      }
    } catch (e, stack) {
      AppLogger.error('切换上一曲失败', e, stack);
      AudioErrorHandler.handleError(
        AudioErrorType.playback,
        '前の曲へ切り替え',
        e,
        stack,
      );
    }
  }

  // 播放上下文设置
  Future<void> setPlaybackContext(PlaybackContext context, {Duration? initialPosition}) async {
    try {
      AppLogger.debug('准备设置播放上下文: workId=${context.work.id}, file=${context.currentFile.title}');
      AppLogger.debug('播放列表状态: 长度=${context.playlist.length}, 当前索引=${context.currentIndex}');
      
      // 验证上下文
      try {
        context.validate();
      } catch (e) {
        AppLogger.error('播放上下文验证失败', e);
        rethrow;
      }
      
      // 1. 先停止当前播放
      AppLogger.debug('停止当前播放');
      await _player.stop();
      
      // 2. 等待播放器就绪
      AppLogger.debug('暂停播放器');
      await _player.pause();
      
      // 3. 更新上下文
      AppLogger.debug('更新播放上下文');
      _stateManager.updateContext(context);
      await _applyLoopMode(context.playMode);
      
      // 4. 设置新的播放源
      AppLogger.debug('设置播放源: 初始位置=${initialPosition?.inMilliseconds}ms');
      try {
        await PlaylistBuilder.setPlaylistSource(
          player: _player,
          playlist: _playlist,
          files: context.playlist,
          initialIndex: context.currentIndex,
          initialPosition: initialPosition ?? Duration.zero,
        );
      } catch (e, stack) {
        AppLogger.error('设置播放源失败', e, stack);
        rethrow;
      }

      // 5. 等待播放器准备完成
      // 删掉，会导致播放器索引回到0
      // AppLogger.debug('等待播放器加载');
      // await _player.load();
      
      // 6. 更新轨道信息
      AppLogger.debug('更新轨道信息');
      _updateTrackAndContext(context.currentFile, context.work);
      
      AppLogger.debug('播放上下文设置完成');
    } catch (e, stack) {
      AppLogger.error('设置播放上下文失败', e, stack);
      AudioErrorHandler.handleError(
        AudioErrorType.context,
        '再生コンテキストの設定',
        e,
        stack,
      );
      rethrow;
    }
  }

  // 私有辅助方法
  void _updateTrackAndContext(Child file, Work work) {
    AppLogger.debug('更新轨道和上下文: file=${file.title}');
    _stateManager.updateTrackAndContext(file, work);
  }

  Future<void> _applyLoopMode(PlayMode mode) async {
    switch (mode) {
      case PlayMode.single:
        await _player.setLoopMode(LoopMode.one);
      case PlayMode.loop:
        await _player.setLoopMode(LoopMode.all);
      case PlayMode.sequence:
        await _player.setLoopMode(LoopMode.off);
    }
  }
} 
