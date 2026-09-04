import 'package:flutter/foundation.dart';
import 'package:asmrapp/data/models/works/work.dart';
import 'package:asmrapp/data/models/works/pagination.dart';
import 'package:asmrapp/data/services/api_service.dart';
import 'package:asmrapp/utils/api_error_utils.dart';
import 'package:asmrapp/utils/logger.dart';
import 'package:get_it/get_it.dart';
import 'package:asmrapp/core/filter/blocklist_repository.dart';

class FavoritesViewModel extends ChangeNotifier {
  final ApiService _apiService;
  List<Work> _works = [];
  bool _isLoading = false;
  String? _error;
  Pagination? _pagination;
  int _currentPage = 1;

  FavoritesViewModel() : _apiService = GetIt.I<ApiService>();

  List<Work> get works => _works;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get currentPage => _currentPage;
  int? get totalPages =>
      _pagination?.totalCount != null && _pagination?.pageSize != null
          ? (_pagination!.totalCount! / _pagination!.pageSize!).ceil()
          : null;
  int? get totalCount => _pagination?.totalCount;

  bool get hasMore => totalPages == null || _currentPage < totalPages!;

  bool _isLoadingMore = false;
  bool get isLoadingMore => _isLoadingMore;

  /// 加载指定页面的数据
  Future<void> loadPage(int page) async {
    if (_isLoading) return;
    if (page < 1 || (totalPages != null && page > totalPages!)) return;

    _isLoading = true;
    _isLoadingMore = false;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.getFavorites(page: page);
      _works = await GetIt.I<BlocklistRepository>().filterWorks(response.works);
      _pagination = response.pagination;
      _currentPage = page;
      AppLogger.info('第$page页收藏列表加载成功: ${response.works.length}个作品');
    } catch (e) {
      AppLogger.error('加载收藏列表失败', e);
      _error = userFriendlyApiError(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// 加载收藏列表(用于初始加载和刷新)
  Future<void> loadFavorites({bool refresh = false}) async {
    await loadPage(1);
  }

  /// 次ページを追加読み込み（無限スクロール用）
  Future<void> loadMore() async {
    if (!hasMore || _isLoading || _isLoadingMore) return;

    _isLoadingMore = true;
    notifyListeners();

    try {
      final nextPage = _currentPage + 1;
      final response = await _apiService.getFavorites(page: nextPage);
      final filtered =
          await GetIt.I<BlocklistRepository>().filterWorks(response.works);
      _works = [..._works, ...filtered];
      _pagination = response.pagination;
      _currentPage = nextPage;
      AppLogger.info('追加読み込み成功: ${response.works.length}个作品');
    } catch (e) {
      AppLogger.error('追加読み込み失敗', e);
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }
} 