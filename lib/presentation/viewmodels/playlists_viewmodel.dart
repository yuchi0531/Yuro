import 'package:asmrapp/data/models/works/work.dart';
import 'package:flutter/foundation.dart';
import 'package:asmrapp/data/models/my_lists/my_playlists/playlist.dart';
import 'package:asmrapp/data/models/my_lists/my_playlists/pagination.dart';
import 'package:asmrapp/data/services/api_service.dart';
import 'package:asmrapp/utils/api_error_utils.dart';
import 'package:asmrapp/utils/logger.dart';
import 'package:get_it/get_it.dart';
import 'package:asmrapp/core/filter/blocklist_repository.dart';
import 'package:asmrapp/l10n/app_localizations.dart';

/// プレイリストの表示名（システムプレイリストはロケール依存）
String playlistDisplayName(String? name, AppLocalizations l10n) {
  switch (name) {
    case '__SYS_PLAYLIST_MARKED':
      return l10n.markedWorks;
    case '__SYS_PLAYLIST_LIKED':
      return l10n.likedWorks;
    default:
      return name ?? '';
  }
}

class PlaylistsViewModel extends ChangeNotifier {
  final ApiService _apiService = GetIt.I<ApiService>();
  
  List<Playlist>? _playlists;
  bool _isLoading = false;
  String? _error;
  Pagination? _pagination;
  int _currentPage = 1;

  // 添加视图切换相关状态
  Playlist? _selectedPlaylist;
  List<Work> _playlistWorks = [];
  bool _loadingWorks = false;
  String? _worksError;
  Pagination? _worksPagination;
  int _worksCurrentPage = 1;

  // Getters
  List<Playlist> get playlists => _playlists ?? [];
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get currentPage => _currentPage;
  int? get totalPages => _pagination?.totalCount != null && _pagination?.pageSize != null
      ? (_pagination!.totalCount! / _pagination!.pageSize!).ceil()
      : null;
  Playlist? get selectedPlaylist => _selectedPlaylist;
  List<Work> get playlistWorks => _playlistWorks;
  bool get loadingWorks => _loadingWorks;
  String? get worksError => _worksError;
  int get worksCurrentPage => _worksCurrentPage;
  int? get worksTotalPages => _worksPagination?.totalCount != null && _worksPagination?.pageSize != null
      ? (_worksPagination!.totalCount! / _worksPagination!.pageSize!).ceil()
      : null;

  PlaylistsViewModel() {
    loadPlaylists();
  }

  /// 加载播放列表
  Future<void> loadPlaylists({int page = 1}) async {
    if (_isLoading) return;
    if (page < 1 || (totalPages != null && page > totalPages!)) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.getMyPlaylists(page: page);
      _playlists = response.playlists;
      _pagination = response.pagination;
      _currentPage = page;
      AppLogger.info('第$page页播放列表加载成功: ${_playlists?.length ?? 0}个播放列表');
    } catch (e) {
      AppLogger.error('加载播放列表失败', e);
      _error = userFriendlyApiError(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// 刷新播放列表
  Future<void> refresh() async {
    await loadPlaylists(page: 1);
  }

  /// 选择播放列表并加载作品
  Future<void> selectPlaylist(Playlist playlist) async {
    _selectedPlaylist = playlist;
    _playlistWorks = [];
    _worksError = null;
    _worksPagination = null;
    _worksCurrentPage = 1;
    notifyListeners();
    
    await loadPlaylistWorks();
  }

  /// 清除选中的播放列表
  void clearSelectedPlaylist() {
    _selectedPlaylist = null;
    _playlistWorks = [];
    _worksError = null;
    _worksPagination = null;
    _worksCurrentPage = 1;
    notifyListeners();
  }

  /// 加载播放列表作品
  Future<void> loadPlaylistWorks({int page = 1}) async {
    if (_loadingWorks || _selectedPlaylist == null) return;
    if (page < 1 || (worksTotalPages != null && page > worksTotalPages!)) return;

    _loadingWorks = true;
    _worksError = null;
    notifyListeners();

    try {
      final response = await _apiService.getPlaylistWorks(
        playlistId: _selectedPlaylist!.id!,
        page: page,
      );
      
      _playlistWorks = await GetIt.I<BlocklistRepository>().filterWorks(response.works);
      _worksPagination = response.pagination as Pagination?;
      _worksCurrentPage = page;
      AppLogger.info('第$page页播放列表作品加载成功: ${response.works.length}个作品');
    } catch (e) {
      AppLogger.error('加载播放列表作品失败', e);
      _worksError = userFriendlyApiError(e);
    } finally {
      _loadingWorks = false;
      notifyListeners();
    }
  }

  /// 刷新播放列表作品
  Future<void> refreshWorks() => loadPlaylistWorks(page: 1);

  /// 创建播放列表
  /// 成功时返回 true，失败时返回 false（错误信息存入 [error]）
  Future<bool> createPlaylist(String name) async {
    try {
      await _apiService.createPlaylist(name);
      AppLogger.info('创建播放列表成功: $name');
      await loadPlaylists(page: 1);
      return true;
    } catch (e) {
      AppLogger.error('创建播放列表失败', e);
      _error = userFriendlyApiError(e);
      notifyListeners();
      return false;
    }
  }

  /// 删除播放列表
  /// 成功时返回 true，失败时返回 false（错误信息存入 [error]）
  Future<bool> deletePlaylist(Playlist playlist) async {
    try {
      await _apiService.deletePlaylist(playlist.id!);
      AppLogger.info('删除播放列表成功: ${playlist.name}');
      if (_selectedPlaylist?.id == playlist.id) {
        clearSelectedPlaylist();
      }
      await loadPlaylists(page: 1);
      return true;
    } catch (e) {
      AppLogger.error('删除播放列表失败', e);
      _error = userFriendlyApiError(e);
      notifyListeners();
      return false;
    }
  }

  /// 重命名播放列表
  /// 成功时返回 true，失败时返回 false（错误信息存入 [error]）
  Future<bool> renamePlaylist(Playlist playlist, String newName) async {
    try {
      await _apiService.editPlaylistMetadata(
        playlist.id!,
        name: newName,
        description: playlist.description ?? '',
        privacy: playlist.privacy ?? 0,
      );
      AppLogger.info('重命名播放列表成功: ${playlist.name} → $newName');
      if (_selectedPlaylist?.id == playlist.id) {
        _selectedPlaylist = playlist.copyWith(name: newName);
      }
      await loadPlaylists(page: 1);
      return true;
    } catch (e) {
      AppLogger.error('重命名播放列表失败', e);
      _error = userFriendlyApiError(e);
      notifyListeners();
      return false;
    }
  }

  @override
  void dispose() {
    AppLogger.info('销毁 PlaylistsViewModel');
    super.dispose();
  }
} 