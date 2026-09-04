import 'package:asmrapp/data/models/my_lists/my_playlists/playlist.dart';
import 'package:flutter/foundation.dart';
import 'package:asmrapp/data/models/works/work.dart';
import 'package:asmrapp/data/models/works/pagination.dart';
import 'package:asmrapp/data/services/api_service.dart';
import 'package:asmrapp/utils/api_error_utils.dart';
import 'package:asmrapp/utils/logger.dart';
import 'package:get_it/get_it.dart';
import 'package:asmrapp/core/filter/blocklist_repository.dart';

class PlaylistWorksViewModel extends ChangeNotifier {
  final ApiService _apiService = GetIt.I<ApiService>();
  final Playlist playlist;
  
  List<Work> _works = [];
  bool _isLoading = false;
  String? _error;
  Pagination? _pagination;
  int _currentPage = 1;

  PlaylistWorksViewModel(this.playlist);

  List<Work> get works => _works;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get currentPage => _currentPage;
  int? get totalPages => _pagination?.totalCount != null && _pagination?.pageSize != null
      ? (_pagination!.totalCount! / _pagination!.pageSize!).ceil()
      : null;

  Future<void> loadWorks({int page = 1}) async {
    if (_isLoading) return;
    if (page < 1 || (totalPages != null && page > totalPages!)) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.getPlaylistWorks(
        playlistId: playlist.id!,
        page: page,
      );
      
      _works = await GetIt.I<BlocklistRepository>().filterWorks(response.works);
      _pagination = response.pagination;
      _currentPage = page;
      AppLogger.info('第$page页播放列表作品加载成功: ${response.works.length}个作品');
    } catch (e) {
      AppLogger.error('加载播放列表作品失败', e);
      _error = userFriendlyApiError(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() => loadWorks(page: 1);

  // ---- 一括操作（複数選択削除）用状態 ----
  bool _editMode = false;
  final Set<int> _selectedIds = {};
  bool _isDeleting = false;

  bool get editMode => _editMode;
  Set<int> get selectedIds => Set.unmodifiable(_selectedIds);
  int get selectedCount => _selectedIds.length;
  bool get isDeleting => _isDeleting;

  bool isSelected(Work work) =>
      work.id != null && _selectedIds.contains(work.id);

  void enterEditMode({Work? initial}) {
    _editMode = true;
    _selectedIds.clear();
    if (initial?.id != null) _selectedIds.add(initial!.id!);
    notifyListeners();
  }

  void exitEditMode() {
    _editMode = false;
    _selectedIds.clear();
    notifyListeners();
  }

  void toggleSelection(Work work) {
    final id = work.id;
    if (id == null) return;
    if (!_editMode) {
      _editMode = true;
      _selectedIds.clear();
    }
    if (_selectedIds.contains(id)) {
      _selectedIds.remove(id);
    } else {
      _selectedIds.add(id);
    }
    notifyListeners();
  }

  void selectAll() {
    for (final w in _works) {
      if (w.id != null) _selectedIds.add(w.id!);
    }
    notifyListeners();
  }

  void clearSelection() {
    _selectedIds.clear();
    notifyListeners();
  }

  /// 選択中の作品をプレイリストから削除する。
  /// 成功した分はローカルリストから除去する（NGフィルタ済みリストを維持）。
  /// すべて成功したら true、一部/全部失敗したら false を返す。
  Future<bool> removeSelectedWorks() async {
    if (_isDeleting || _selectedIds.isEmpty || playlist.id == null) {
      return false;
    }
    _isDeleting = true;
    _error = null;
    notifyListeners();

    final ids = _selectedIds.toList();
    final succeeded = <int>[];
    Object? lastError;
    for (final id in ids) {
      try {
        await _apiService.removeWorkFromPlaylist(
          playlistId: playlist.id!,
          workId: id.toString(),
        );
        succeeded.add(id);
      } catch (e) {
        AppLogger.error('プレイリストからの削除に失敗: workId=$id', e);
        lastError = e;
      }
    }

    if (succeeded.isNotEmpty) {
      _works = _works.where((w) => !succeeded.contains(w.id)).toList();
      _selectedIds.removeAll(succeeded);
    }
    if (succeeded.length < ids.length) {
      _error = lastError != null ? userFriendlyApiError(lastError) : '削除に失敗しました';
    }
    _isDeleting = false;
    if (_selectedIds.isEmpty) _editMode = false;
    notifyListeners();
    return succeeded.length == ids.length;
  }
}
