import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:get_it/get_it.dart';
import 'package:asmrapp/presentation/viewmodels/search_viewmodel.dart';
import 'package:asmrapp/widgets/work_grid_view.dart';
import 'package:asmrapp/presentation/layouts/work_layout_strategy.dart';
import 'package:asmrapp/utils/logger.dart';
import 'package:asmrapp/core/history/search_history_repository.dart';
import 'package:asmrapp/l10n/app_localizations.dart';

class SearchScreen extends StatelessWidget {
  final String? initialKeyword;

  const SearchScreen({
    super.key,
    this.initialKeyword,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SearchViewModel(),
      child: SearchScreenContent(initialKeyword: initialKeyword),
    );
  }
}

class SearchScreenContent extends StatefulWidget {
  final String? initialKeyword;

  const SearchScreenContent({
    super.key,
    this.initialKeyword,
  });

  @override
  State<SearchScreenContent> createState() => _SearchScreenContentState();
}

class _SearchScreenContentState extends State<SearchScreenContent> {
  late final TextEditingController _searchController;
  final _layoutStrategy = const WorkLayoutStrategy();
  final _scrollController = ScrollController();
  final _historyRepository = GetIt.I<SearchHistoryRepository>();
  List<String> _searchHistory = [];

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.initialKeyword);
    _scrollController.addListener(_onScroll);

    // 検索履歴を読み込む
    _loadSearchHistory();

    // 如果有初始关键词，自动执行搜索
    if (widget.initialKeyword?.isNotEmpty == true) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _onSearch();
      });
    }
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 400) {
      context.read<SearchViewModel>().loadMore();
    }
  }

  void _scrollToTop() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _loadSearchHistory() async {
    final history = await _historyRepository.load();
    if (mounted) {
      setState(() => _searchHistory = history);
    }
  }

  void _deleteHistoryItem(String keyword) async {
    await _historyRepository.remove(keyword);
    await _loadSearchHistory();
  }

  void _clearSearchHistory() async {
    await _historyRepository.clear();
    await _loadSearchHistory();
  }

  void _searchFromHistory(String keyword) {
    _searchController.text = keyword;
    // プログラム的なテキスト変更では onChanged が発火しないため、
    // 履歴セクションを即座に非表示にするために再構築する
    setState(() {});
    _onSearch();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onSearch() {
    final keyword = _searchController.text.trim();
    if (keyword.isEmpty) return;

    // M9注: キーワード全文ログは出さない。Debug時のみ長さだけ記録する。
    assert(() {
      AppLogger.debug('执行搜索: length=${keyword.length}');
      return true;
    }());
    context.read<SearchViewModel>().search(keyword);
  }

  void _onSortSelected(String order, String sort) {
    context.read<SearchViewModel>().setOrder(order, sort);
    _scrollToTop();
  }

  String _getOrderText(BuildContext context, String order, String sort) {
    final l10n = AppLocalizations.of(context);
    switch (order) {
      case 'create_date':
        return sort == 'desc' ? l10n.sortNewest : l10n.sortOldest;
      case 'release':
        return sort == 'desc' ? l10n.sortReleaseDesc : l10n.sortReleaseAsc;
      case 'dl_count':
        return sort == 'desc' ? l10n.sortSalesDesc : l10n.sortSalesAsc;
      case 'price':
        return sort == 'desc' ? l10n.sortPriceDesc : l10n.sortPriceAsc;
      case 'rate_average_2dp':
        return sort == 'desc' ? l10n.sortRatingDesc : l10n.sortRatingAsc;
      case 'review_count':
        return sort == 'desc'
            ? l10n.sortReviewCountDesc
            : l10n.sortReviewCountAsc;
      case 'id':
        return sort == 'desc' ? l10n.sortIdDesc : l10n.sortIdAsc;
      case 'random':
        return l10n.sortRandom;
      default:
        return l10n.sort;
    }
  }

  void _showSortBottomSheet(
      BuildContext context, SearchViewModel viewModel) {
    final l10n = AppLocalizations.of(context);
    final currentOrder = viewModel.order;
    final currentSort = viewModel.sort;

    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        void select(String order, String sort) {
          Navigator.of(sheetContext).pop();
          _onSortSelected(order, sort);
        }

        Widget directionChip(String order, String sort, String label) {
          final selected =
              currentOrder == order && currentSort == sort;
          return FilterChip(
            label: Text(label),
            selected: selected,
            onSelected: (_) => select(order, sort),
          );
        }

        Widget sortRow(String title, String order) {
          return ListTile(
            title: Text(title),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                directionChip(order, 'asc', l10n.sortAsc),
                const SizedBox(width: 8),
                directionChip(order, 'desc', l10n.sortDesc),
              ],
            ),
          );
        }

        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  l10n.sort,
                  style: Theme.of(sheetContext).textTheme.titleMedium,
                ),
              ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    sortRow(l10n.orderCreateDate, 'create_date'),
                    sortRow(l10n.orderRelease, 'release'),
                    sortRow(l10n.orderSales, 'dl_count'),
                    sortRow(l10n.orderPrice, 'price'),
                    sortRow(l10n.sortRating, 'rate_average_2dp'),
                    sortRow(l10n.orderReviewCount, 'review_count'),
                    sortRow(l10n.orderId, 'id'),
                    ListTile(
                      title: Text(l10n.sortRandom),
                      trailing: currentOrder == 'random'
                          ? const Icon(Icons.check)
                          : null,
                      onTap: () => select('random', 'desc'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: Column(
        children: [
          Container(
            color: Theme.of(context).scaffoldBackgroundColor,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 8,
              bottom: 8,
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: l10n.searchHint,
                      filled: true,
                      fillColor: Theme.of(context)
                          .colorScheme
                          .surfaceContainerHighest
                          .withValues(alpha: 0.5),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 20),
                              onPressed: () {
                                _searchController.clear();
                                context.read<SearchViewModel>().clear();
                              },
                            )
                          : null,
                      prefixIcon: const Icon(Icons.search, size: 20),
                      isDense: true,
                    ),
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _onSearch(),
                    onChanged: (value) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 8),
                // 検索履歴（TextField が空のときのみ表示）
                if (_searchController.text.isEmpty && _searchHistory.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(l10n.searchHistory),
                            const Spacer(),
                            TextButton(
                              onPressed: _clearSearchHistory,
                              child: Text(l10n.clear),
                            ),
                          ],
                        ),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _searchHistory
                              .map(
                                (keyword) => InputChip(
                                  label: Text(keyword),
                                  onPressed: () =>
                                      _searchFromHistory(keyword),
                                  onDeleted: () =>
                                      _deleteHistoryItem(keyword),
                                ),
                              )
                              .toList(),
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      // 字幕选项
                      Consumer<SearchViewModel>(
                        builder: (context, viewModel, _) => FilterChip(
                          label: Text(l10n.subtitle),
                          selected: viewModel.hasSubtitle,
                          onSelected: (_) => viewModel.toggleSubtitle(),
                          showCheckmark: true,
                        ),
                      ),
                      const SizedBox(width: 8),
                      // 排序选项
                      Consumer<SearchViewModel>(
                        builder: (context, viewModel, _) => GestureDetector(
                          onTap: () =>
                              _showSortBottomSheet(context, viewModel),
                          child: Chip(
                            label: Text(_getOrderText(
                                context, viewModel.order, viewModel.sort)),
                            deleteIcon:
                                const Icon(Icons.arrow_drop_down, size: 18),
                            onDeleted: () =>
                                _showSortBottomSheet(context, viewModel),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Consumer<SearchViewModel>(
              builder: (context, viewModel, child) {
                Widget? emptyWidget;
                if (viewModel.works.isEmpty && viewModel.keyword.isEmpty) {
                  emptyWidget = Center(
                    child: Text(l10n.searchKeywordHint),
                  );
                } else if (viewModel.works.isEmpty) {
                  emptyWidget = Center(
                    child: Text(l10n.noResults),
                  );
                }

                return WorkGridView(
                  works: viewModel.works,
                  isLoading: viewModel.isLoading,
                  error: viewModel.error,
                  onRetry: _onSearch,
                  customEmptyWidget: emptyWidget,
                  layoutStrategy: _layoutStrategy,
                  scrollController: _scrollController,
                  bottomWidget: viewModel.works.isNotEmpty
                      ? Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (viewModel.isLoadingMore)
                                const Padding(
                                  padding: EdgeInsets.only(bottom: 8),
                                  child: CircularProgressIndicator(),
                                ),
                              Text(
                                l10n.searchResultCount(
                                  viewModel.works.length,
                                  viewModel.totalCount ??
                                      viewModel.works.length,
                                ),
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        )
                      : null,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
