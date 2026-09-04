import 'package:asmrapp/presentation/viewmodels/base/paginated_works_viewmodel.dart';
import 'package:asmrapp/data/services/api_service.dart';
import 'package:asmrapp/utils/logger.dart';
import 'package:asmrapp/widgets/filter/work_sort.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PopularViewModel extends PaginatedWorksViewModel {
  static const _subtitleFilterKey = 'subtitle_filter';
  bool _hasSubtitle = false;
  bool _filterPanelExpanded = false;
  String _order = WorkSort.defaultOrder;
  String _sort = 'desc';

  PopularViewModel() : super(GetIt.I<ApiService>());

  @override
  Future<void> onInit() async {
    await _loadFilterState();
  }

  Future<void> _loadFilterState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _hasSubtitle = prefs.getBool(_subtitleFilterKey) ?? false;
      notifyListeners();
    } catch (e) {
      AppLogger.error('加载筛选状态失败', e);
    }
  }

  Future<void> _saveFilterState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_subtitleFilterKey, _hasSubtitle);
    } catch (e) {
      AppLogger.error('保存筛选状态失败', e);
    }
  }

  bool get hasSubtitle => _hasSubtitle;
  bool get filterPanelExpanded => _filterPanelExpanded;
  String get order => _order;
  String get sort => _sort;

  void toggleSubtitleFilter() {
    _hasSubtitle = !_hasSubtitle;
    _saveFilterState();
    notifyListeners();
    refresh(); // 刷新列表
  }

  /// 排序变更（SearchViewModel.setOrderと同 signature）。
  /// recommender系APIはorder/sort未対応のため、再取得後にクライアント側で整列する。
  void setOrder(String order, String sort) {
    if (_order == order && _sort == sort) return;
    _order = order;
    _sort = sort;
    notifyListeners();
    refresh();
  }

  void toggleFilterPanel() {
    _filterPanelExpanded = !_filterPanelExpanded;
    notifyListeners();
  }

  void closeFilterPanel() {
    if (_filterPanelExpanded) {
      _filterPanelExpanded = false;
      notifyListeners();
    }
  }

  @override
  String get pageName => '人気リスト';

  @override
  Future<WorksResponse> fetchPage(int page) async {
    final response = await apiService.getPopular(
      page: page,
      hasSubtitle: _hasSubtitle,
    );
    return WorksResponse(
      works: WorkSort.apply(response.works, _order, _sort),
      pagination: response.pagination,
    );
  }

  // 保持原有的便捷方法
  Future<void> loadPopular({bool refresh = false}) => 
    refresh ? this.refresh() : loadPage(1);

  @override
  void dispose() {
    _saveFilterState();
    super.dispose();
  }
} 