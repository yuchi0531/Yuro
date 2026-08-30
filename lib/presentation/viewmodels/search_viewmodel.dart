import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:asmrapp/data/models/works/work.dart';
import 'package:asmrapp/data/models/works/pagination.dart';
import 'package:asmrapp/data/services/api_service.dart';
import 'package:asmrapp/utils/api_error_utils.dart';
import 'package:asmrapp/utils/logger.dart';
import 'package:asmrapp/core/history/search_history_repository.dart';
import 'package:asmrapp/core/filter/blocklist_repository.dart';

class SearchViewModel extends ChangeNotifier {
  final _apiService = GetIt.I<ApiService>();
  final _searchHistory = GetIt.I<SearchHistoryRepository>();

  List<Work> _works = [];
  List<Work> get works => _works;

  String _keyword = '';
  String get keyword => _keyword;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  Pagination? _pagination;
  int get totalPages =>
      _pagination?.totalCount != null && _pagination?.pageSize != null
          ? (_pagination!.totalCount! / _pagination!.pageSize!).ceil()
          : 1;
  int _currentPage = 1;
  int get currentPage => _currentPage;

  bool _hasSubtitle = false;
  bool get hasSubtitle => _hasSubtitle;

  String _order = 'create_date'; // 默认按创建时间
  String get order => _order;

  String _sort = 'desc'; // 默认降序
  String get sort => _sort;

  void toggleSubtitle() {
    _hasSubtitle = !_hasSubtitle;
    notifyListeners();
    if (_keyword.isNotEmpty) {
      search(_keyword);
    }
  }

  void setOrder(String order, String sort) {
    _order = order;
    _sort = sort;
    notifyListeners();
    if (_keyword.isNotEmpty) {
      search(_keyword);
    }
  }

  /// 执行搜索
  Future<void> search(String keyword, {int page = 1}) async {
    if (keyword.isEmpty) return;

    _keyword = keyword;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      AppLogger.info('搜索关键词: $keyword, 页码: $page');
      final response = await _apiService.searchWorks(
        keyword: keyword,
        page: page,
        order: _order,
        sort: _sort,
        hasSubtitle: _hasSubtitle, // 添加字幕过滤
      );

      _works = await GetIt.I<BlocklistRepository>().filterWorks(response.works);
      _pagination = response.pagination;
      _currentPage = page;
      AppLogger.info('搜索成功: ${response.works.length}个结果');
      // 検索成功時に履歴へ追加（失敗しても検索結果には影響させない）
      try {
        await _searchHistory.add(keyword);
      } catch (e) {
        AppLogger.error('検索履歴の保存に失敗', e);
      }
    } catch (e) {
      AppLogger.error('搜索失败', e);
      _error = userFriendlyApiError(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// 加载指定页
  Future<void> loadPage(int page) async {
    if (_keyword.isEmpty) return;
    await search(_keyword, page: page);
  }

  /// 清空搜索结果
  void clear() {
    _works = [];
    _keyword = '';
    _error = null;
    _pagination = null;
    _currentPage = 1;
    notifyListeners();
  }
}
