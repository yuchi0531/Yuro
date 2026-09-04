import 'dart:async';
import 'package:asmrapp/data/models/playlists_with_exist_statu/pagination.dart';
import 'package:asmrapp/data/models/playlists_with_exist_statu/playlist.dart';
import 'package:get_it/get_it.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:asmrapp/data/models/files/files.dart';
import 'package:asmrapp/data/models/files/child.dart';
import 'package:asmrapp/data/models/works/work.dart';
import 'package:asmrapp/data/services/api_service.dart';
import 'package:asmrapp/utils/api_error_utils.dart';
import 'package:asmrapp/core/audio/i_audio_player_service.dart';
import 'package:asmrapp/utils/logger.dart';
import 'package:asmrapp/core/audio/models/playback_context.dart';
import 'package:asmrapp/widgets/detail/playlist_selection_dialog.dart';
import 'package:asmrapp/data/models/mark_status.dart';
import 'package:asmrapp/widgets/detail/mark_selection_dialog.dart';
import 'package:asmrapp/core/audio/cache/audio_cache_manager.dart';
import 'package:dio/dio.dart';
import 'package:asmrapp/l10n/app_localizations.dart';

/// 保存対象の音声 URL が存在しない場合に投げる例外。
/// UI 側で l10n の dl_noAudio にマッピングして通知する。
class DownloadNoAudioException implements Exception {
  const DownloadNoAudioException();
}

class DetailViewModel extends ChangeNotifier {
  late final ApiService _apiService;
  late final IAudioPlayerService _audioService;
  final Work work;

  Files? _files;
  bool _isLoading = false;
  String? _error;
  bool _disposed = false;
  
  bool _hasRecommendations = false;
  bool _checkingRecommendations = false;

  // 收藏夹相关状态
  // 注意: ローディングフラグは _loadingPlaylists に一本化。
  // 旧 _loadingFavorite との二重管理は廃止し、loadingFavorite は
  // 後方互換のためのエイリアスとして残す。
  bool _loadingPlaylists = false;
  String? _playlistsError;
  List<Playlist>? _playlists;
  Pagination? _playlistsPagination;

  bool get loadingFavorite => _loadingPlaylists;

  MarkStatus? _currentMarkStatus;
  MarkStatus? get currentMarkStatus => _currentMarkStatus;

  bool _loadingMark = false;
  bool get loadingMark => _loadingMark;

  Playlist? _defaultMarkTargetPlaylist;
  Playlist? get defaultMarkTargetPlaylist => _defaultMarkTargetPlaylist;

  // 添加取消标记
  final _cancelToken = CancelToken();

  // ダウンロード関連の状態
  bool _isDownloading = false;
  int _downloadedCount = 0;
  int _totalCount = 0;
  List<String> _failedUrls = [];
  int _lastSucceededCount = 0;
  bool get isDownloading => _isDownloading;
  double get downloadProgress => _totalCount == 0 ? 0 : _downloadedCount / _totalCount;
  int get downloadedCount => _downloadedCount;
  int get totalCount => _totalCount;
  List<String> get failedUrls => List.unmodifiable(_failedUrls);
  int get lastSucceededCount => _lastSucceededCount;
  int get lastFailedCount => _failedUrls.length;
  bool get hasDownloadFailure => _failedUrls.isNotEmpty;

  DetailViewModel({
    required this.work,
  }) {
    _audioService = GetIt.I<IAudioPlayerService>();
    _apiService = GetIt.I<ApiService>();
    _checkRecommendations();
  }

  Files? get files => _files;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasRecommendations => _hasRecommendations;
  bool get checkingRecommendations => _checkingRecommendations;

  // 收藏夹相关 getters
  bool get loadingPlaylists => _loadingPlaylists;
  String? get playlistsError => _playlistsError;
  List<Playlist>? get playlists => _playlists;
  int? get playlistsTotalPages => 
      _playlistsPagination?.totalCount != null && _playlistsPagination?.pageSize != null
          ? (_playlistsPagination!.totalCount! / _playlistsPagination!.pageSize!).ceil()
          : null;

  Future<void> _checkRecommendations() async {
    _checkingRecommendations = true;
    notifyListeners();

    try {
      final response = await _apiService.getItemNeighbors(
        itemId: work.id.toString(),
        page: 1,
      );
      _hasRecommendations = (response.pagination.totalCount ?? 0) > 0;
    } catch (e) {
      AppLogger.error('检查相关推荐失败', e);
      _hasRecommendations = false;
    } finally {
      if (!_disposed) {
        _checkingRecommendations = false;
        notifyListeners();
      }
    }
  }

  Future<void> loadFiles() async {
    if (_isLoading) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      AppLogger.info('开始加载作品文件: ${work.id}');
      _files = await _apiService.getWorkFiles(
        work.id.toString(),
        cancelToken: _cancelToken,
      );
      AppLogger.info('文件加载成功: ${work.id}');
    } catch (e) {
      if (e is DioException && e.type == DioExceptionType.cancel) {
        AppLogger.info('加载文件失败，用户取消请求');
      } else {
        AppLogger.error('加载文件失败', e);
        _error = userFriendlyApiError(e);
      }
    } finally {
      if (!_disposed) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> playFile(Child file, BuildContext context) async {
    if (file.type?.toLowerCase() != 'audio') {
      throw Exception('サポートされていないファイル形式: ${file.type}');
    }

    if (file.mediaDownloadUrl == null) {
      throw Exception('再生できません: ファイルURLが存在しません');
    }

    if (_files == null) {
      throw Exception('ファイル一覧が読み込まれていません');
    }

    try {
      final playbackContext = PlaybackContext(
        work: work,
        files: _files!,
        currentFile: file,
      );

      await _audioService.playWithContext(playbackContext);
    } catch (e) {
      if (!_disposed) {
        AppLogger.error('播放失败', e);
      }
      rethrow;
    }
  }

  /// 作品内の全音声ファイルを事前にダウンロード（キャッシュ）する
  /// URL が 0 件の場合は [DownloadNoAudioException] を投げ、呼び出し側で
  /// UI 通知する。完了時は [PrefetchResult] を返し、成功/失敗件数を伝える。
  Future<PrefetchResult> downloadWorkFiles() async {
    final files = _files;
    if (files == null || files.children == null) {
      throw const DownloadNoAudioException();
    }
    if (_isDownloading) {
      return PrefetchResult(
        succeeded: _lastSucceededCount,
        failedUrls: List.of(_failedUrls),
      );
    }

    final urls = _collectAudioUrls(files.children!);
    if (urls.isEmpty) {
      throw const DownloadNoAudioException();
    }

    _isDownloading = true;
    _downloadedCount = 0;
    _totalCount = urls.length;
    _failedUrls = [];
    _lastSucceededCount = 0;
    notifyListeners();

    try {
      final result = await AudioCacheManager.prefetchFiles(
        urls,
        onProgress: (d, t) {
          _downloadedCount = d;
          _totalCount = t;
          notifyListeners();
        },
      );
      _failedUrls = result.failedUrls;
      _lastSucceededCount = result.succeeded;
      return result;
    } finally {
      if (!_disposed) {
        _isDownloading = false;
        notifyListeners();
      }
    }
  }

  /// 前回失敗した URL のみを再試行する。失敗がなければ何もせず空の成功を返す。
  Future<PrefetchResult> retryFailedDownloads() async {
    if (_isDownloading) {
      return PrefetchResult(
        succeeded: _lastSucceededCount,
        failedUrls: List.of(_failedUrls),
      );
    }
    final targets = List<String>.from(_failedUrls);
    if (targets.isEmpty) {
      return PrefetchResult(succeeded: _lastSucceededCount, failedUrls: const []);
    }

    _isDownloading = true;
    _downloadedCount = 0;
    _totalCount = targets.length;
    notifyListeners();

    try {
      final result = await AudioCacheManager.prefetchFiles(
        targets,
        onProgress: (d, t) {
          _downloadedCount = d;
          _totalCount = t;
          notifyListeners();
        },
      );
      _lastSucceededCount += result.succeeded;
      _failedUrls = result.failedUrls;
      return PrefetchResult(
        succeeded: _lastSucceededCount,
        failedUrls: List.of(_failedUrls),
      );
    } finally {
      if (!_disposed) {
        _isDownloading = false;
        notifyListeners();
      }
    }
  }

  /// ファイルツリーから音声ファイルのダウンロード URL を再帰的に収集する
  static List<String> _collectAudioUrls(List<Child> children) {
    final urls = <String>[];
    for (final child in children) {
      if (child.type == 'folder') {
        if (child.children != null) {
          urls.addAll(_collectAudioUrls(child.children!));
        }
      } else if (child.type?.toLowerCase() == 'audio' &&
          child.mediaDownloadUrl != null) {
        urls.add(child.mediaDownloadUrl!);
      }
    }
    return urls;
  }

  /// 加载收藏夹列表
  Future<void> loadPlaylists({int page = 1}) async {
    if (_loadingPlaylists) return;

    _loadingPlaylists = true;
    _playlistsError = null;
    notifyListeners();

    try {
      final response = await _apiService.getWorkExistStatusInPlaylists(
        workId: work.id.toString(),
        page: page,
      );
      
      _playlists = response.playlists;
      _playlistsPagination = response.pagination;
      AppLogger.info('收藏夹列表加载成功: ${_playlists?.length ?? 0}个收藏夹');
    } catch (e) {
      AppLogger.error('加载收藏夹列表失败', e);
      _playlistsError = userFriendlyApiError(e);
    } finally {
      _loadingPlaylists = false;
      notifyListeners();
    }
  }

  Future<void> showPlaylistsDialog(BuildContext context) async {
    // フラグ一本化: _loadingPlaylists のみを使用。
    // ダイアログ内では Consumer で本 ViewModel を購読するため、
    // loadPlaylists の notifyListeners が表示中にも反映される。
    // 注意: ここで _loadingPlaylists=true を先行セットすると
    // loadPlaylists 先頭のガードに弾かれて取得が走らないため、
    // フラグ操作は loadPlaylists に一任する（エラーだけ事前クリア）。
    _playlistsError = null;
    notifyListeners();

    final dialogContext = context;
    // ダイアログを先に開き、Consumer 経由でスピナー更新を受け取る。
    unawaited(
      showDialog(
        context: dialogContext,
        builder: (dialogContext) => ChangeNotifierProvider.value(
          value: this,
          child: Consumer<DetailViewModel>(
            builder: (context, viewModel, _) => PlaylistSelectionDialog(
              playlists: viewModel.playlists,
              isLoading: viewModel.loadingPlaylists,
              error: viewModel.playlistsError,
              onRetry: () => viewModel.loadPlaylists(),
              onPlaylistTap: (playlist) async {
                try {
                  await viewModel.togglePlaylistWork(playlist);
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          AppLocalizations.of(context).operationFailed(
                            userFriendlyApiError(e),
                          ),
                        ),
                      ),
                    );
                  }
                }
              },
            ),
          ),
        ),
      ).then((_) {
        // ダイアログ破棄時に残留ローディング表示を残さない。
        if (_loadingPlaylists) {
          _loadingPlaylists = false;
          notifyListeners();
        }
      }),
    );

    try {
      await loadPlaylists();
    } catch (e) {
      if (!dialogContext.mounted) {
        _loadingPlaylists = false;
        notifyListeners();
      }
      rethrow;
    }
  }

  Future<void> togglePlaylistWork(Playlist playlist) async {
    try {
      if (playlist.exist ?? false) {
        await _apiService.removeWorkFromPlaylist(
          playlistId: playlist.id!,
          workId: work.id.toString(),
        );
      } else {
        await _apiService.addWorkToPlaylist(
          playlistId: playlist.id!,
          workId: work.id.toString(),
        );
      }
      
      // 更新本地收藏夹状态
      final index = _playlists?.indexWhere((p) => p.id == playlist.id);
      if (index != null && index != -1) {
        _playlists = List<Playlist>.from(_playlists!)
          ..[index] = playlist.copyWith(exist: !(playlist.exist ?? false));
        notifyListeners();
      }
      
      final action = (playlist.exist ?? false) ? '削除' : '追加';
      AppLogger.info('$action收藏成功: ${playlist.name}');
    } catch (e) {
      AppLogger.error('切换收藏状态失败', e);
      rethrow;
    }
  }

  Future<void> updateMarkStatus(MarkStatus status) async {
    _loadingMark = true;
    notifyListeners();

    try {
      await _apiService.updateWorkMarkStatus(
        work.id.toString(),
        _apiService.convertMarkStatusToApi(status),
      );

      _currentMarkStatus = status;
      AppLogger.info('更新标记状态成功: ${status.label}');

      // マーク時にデフォルト保存先プレイリストへ自動追加する。
      // 追加失敗はマーク状態を壊さないようログのみに留める。
      await _addWorkToDefaultMarkTarget();
    } catch (e) {
      AppLogger.error('更新标记状态失败', e);
      rethrow;
    } finally {
      _loadingMark = false;
      notifyListeners();
    }
  }

  /// デフォルトのマーク保存先プレイリストを取得（キャッシュあり）。
  /// 取得失敗時は null を返し、呼び出し側で保存先表示を省略する。
  Future<Playlist?> loadDefaultMarkTargetPlaylist() async {
    if (_defaultMarkTargetPlaylist != null) {
      return _defaultMarkTargetPlaylist;
    }
    try {
      _defaultMarkTargetPlaylist =
          await _apiService.getDefaultMarkTargetPlaylist();
      return _defaultMarkTargetPlaylist;
    } catch (e) {
      AppLogger.error('默认标记目标收藏夹获取失败', e);
      return null;
    }
  }

  Future<void> _addWorkToDefaultMarkTarget() async {
    try {
      final target = await loadDefaultMarkTargetPlaylist();
      final playlistId = target?.id;
      if (playlistId == null || playlistId.isEmpty) return;
      await _apiService.addWorkToPlaylist(
        playlistId: playlistId,
        workId: work.id.toString(),
      );
      AppLogger.info('默认标记目标收藏夹追加成功: $playlistId');
    } catch (e) {
      AppLogger.error('默认标记目标收藏夹追加失败', e);
    }
  }

  Future<void> showMarkDialog(BuildContext context) async {
    final target = await loadDefaultMarkTargetPlaylist();
    if (!context.mounted) return;
    showDialog(
      context: context,
      builder: (dialogContext) => MarkSelectionDialog(
        currentStatus: _currentMarkStatus,
        loading: _loadingMark,
        defaultTargetName: target?.name,
        onMarkSelected: (status) async {
          try {
            await updateMarkStatus(status);
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    AppLocalizations.of(context).marked(
                      markStatusLabel(status, AppLocalizations.of(context)),
                    ),
                  ),
                  duration: const Duration(seconds: 2),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
          } catch (e) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    AppLocalizations.of(context).markFailed(
                      userFriendlyApiError(e),
                    ),
                  ),
                ),
              );
            }
          }
        },
      ),
    );
  }

  @override
  void dispose() {
    // 取消所有正在进行的请求
    _cancelToken.cancel('ViewModel disposed');
    _disposed = true;
    super.dispose();
  }
}
