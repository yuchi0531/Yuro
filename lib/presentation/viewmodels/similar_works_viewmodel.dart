import 'package:flutter/foundation.dart';
import 'package:asmrapp/data/models/works/work.dart';
import 'package:asmrapp/data/models/works/pagination.dart';
import 'package:asmrapp/data/services/api_service.dart';
import 'package:asmrapp/utils/api_error_utils.dart';
import 'package:asmrapp/utils/logger.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:asmrapp/core/filter/blocklist_repository.dart';

class SimilarWorksViewModel extends ChangeNotifier {
  static const _subtitleFilterKey = 'subtitle_filter'; // 与其他 ViewModel 使用相同的 key
  final ApiService _apiService;
  final Work work;
  List<Work> _works = [];
  bool _isLoading = false;
  String? _error;
  Pagination? _pagination;
  int _currentPage = 1;
  bool _hasSubtitle = false;
  bool _filterPanelExpanded = false;

  SimilarWorksViewModel(this.work) : _apiService = GetIt.I<ApiService>() {
    // 初回ロードはVMが担う（SimilarWorksScreenは初期loadを呼ばず、
    // 従来コンストラクタ経由の_loadFilterState内fetchに依存していたため）。
    // 画面ファイルは本タスク範囲外のためonInitへ一本化。
    // 二重実行は _ensureFilterLoaded（単一flight）と _isLoading で抑止。
    onInit();
  }

  Future<void>? _filterLoadFuture;

  /// 初期化エントリポイント。フィルタ復元後に初回fetchを行う。
  Future<void> onInit() async {
    await _ensureFilterLoaded();
    await loadSimilarWorks();
  }

  // 単一flightでフィルタ状態を復元する（多重・並行呼び出しでも1回のみ実行）。
  Future<void> _ensureFilterLoaded() {
    return _filterLoadFuture ??= _loadFilterState();
  }

  // Getters
  List<Work> get works => _works;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get currentPage => _currentPage;
  bool get hasSubtitle => _hasSubtitle;
  bool get filterPanelExpanded => _filterPanelExpanded;
  int? get totalPages =>
      _pagination?.totalCount != null && _pagination?.pageSize != null
          ? (_pagination!.totalCount! / _pagination!.pageSize!).ceil()
          : null;
  int? get totalCount => _pagination?.totalCount;

  bool get hasMore => totalPages == null || _currentPage < totalPages!;

  bool _isLoadingMore = false;
  bool get isLoadingMore => _isLoadingMore;

  // 加载筛选状态（fetchは行わない。初回fetchはloadPageが担う）
  Future<void> _loadFilterState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _hasSubtitle = prefs.getBool(_subtitleFilterKey) ?? false;
      notifyListeners();
    } catch (e) {
      AppLogger.error('加载筛选状态失败', e);
    }
  }

  // 保存筛选状态
  Future<void> _saveFilterState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_subtitleFilterKey, _hasSubtitle);
    } catch (e) {
      AppLogger.error('保存筛选状态失败', e);
    }
  }

  // 切换字幕筛选
  void toggleSubtitleFilter() {
    _hasSubtitle = !_hasSubtitle;
    _saveFilterState();
    notifyListeners();
    loadSimilarWorks(refresh: true);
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

  /// 加载指定页面的数据
  /// 先 await _ensureFilterLoaded() でフィルタ復元を待つ。
  /// 単一flight＋_isLoadingガードにより初回は正しい条件で1回だけfetchされる。
  Future<void> loadPage(int page) async {
    await _ensureFilterLoaded();
    if (_isLoading) return;
    if (page < 1 || (totalPages != null && page > totalPages!)) return;

    _isLoading = true;
    _isLoadingMore = false;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.getItemNeighbors(
        itemId: work.id.toString(),
        page: page,
        hasSubtitle: _hasSubtitle, // 添加字幕筛选参数
      );
      _works = await GetIt.I<BlocklistRepository>().filterWorks(response.works);
      _pagination = response.pagination;
      _currentPage = page;
      AppLogger.info('第$page页相关推荐加载成功: ${response.works.length}个作品');
    } catch (e) {
      AppLogger.error('加载相关推荐失败', e);
      _error = userFriendlyApiError(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// 加载相关推荐(用于初始加载和刷新)
  Future<void> loadSimilarWorks({bool refresh = false}) async {
    await loadPage(1);
  }

  /// 次ページを追加読み込み（無限スクロール用）
  Future<void> loadMore() async {
    if (!hasMore || _isLoading || _isLoadingMore) return;

    _isLoadingMore = true;
    notifyListeners();

    try {
      final nextPage = _currentPage + 1;
      final response = await _apiService.getItemNeighbors(
        itemId: work.id.toString(),
        page: nextPage,
        hasSubtitle: _hasSubtitle,
      );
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

  @override
  void dispose() {
    _saveFilterState();
    super.dispose();
  }
} 