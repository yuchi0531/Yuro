import 'package:asmrapp/widgets/filter/filter_with_keyword.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:asmrapp/data/models/works/work.dart';
import 'package:asmrapp/presentation/viewmodels/similar_works_viewmodel.dart';
import 'package:asmrapp/widgets/work_grid_view.dart';
import 'package:asmrapp/presentation/layouts/work_layout_strategy.dart';
import 'package:asmrapp/l10n/app_localizations.dart';

class SimilarWorksScreen extends StatefulWidget {
  final Work work;

  const SimilarWorksScreen({
    super.key,
    required this.work,
  });

  @override
  State<SimilarWorksScreen> createState() => _SimilarWorksScreenState();
}

class _SimilarWorksScreenState extends State<SimilarWorksScreen> {
  final _layoutStrategy = const WorkLayoutStrategy();
  final _scrollController = ScrollController();
  late SimilarWorksViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = SimilarWorksViewModel(widget.work);
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.pixels !=
        _scrollController.position.minScrollExtent) {
      if (_viewModel.filterPanelExpanded) {
        _viewModel.closeFilterPanel();
      }
    }
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 400) {
      _viewModel.loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: Scaffold(
        appBar: AppBar(
          title: Text(AppLocalizations.of(context).similarWorks),
          actions: [
            Consumer<SimilarWorksViewModel>(
              builder: (context, viewModel, _) => IconButton(
                icon: const Icon(Icons.filter_list),
                onPressed: viewModel.toggleFilterPanel,
              ),
            ),
          ],
        ),
        body: Consumer<SimilarWorksViewModel>(
          builder: (context, viewModel, child) {
            return Stack(
              children: [
                Column(
                  children: [
                    Expanded(
                      child: WorkGridView(
                        works: viewModel.works,
                        isLoading: viewModel.isLoading,
                        error: viewModel.error,
                        onRetry: () => viewModel.loadSimilarWorks(),
                        layoutStrategy: _layoutStrategy,
                        scrollController: _scrollController,
                        bottomWidget: viewModel.works.isNotEmpty
                            ? Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (viewModel.isLoadingMore)
                                      const Padding(
                                        padding: EdgeInsets.only(bottom: 8),
                                        child: CircularProgressIndicator(),
                                      ),
                                    Text(
                                      AppLocalizations.of(context)
                                          .searchResultCount(
                                        viewModel.works.length,
                                        viewModel.totalCount ??
                                            viewModel.works.length,
                                      ),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                  ],
                                ),
                              )
                            : null,
                      ),
                    ),
                  ],
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: AnimatedSlide(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeInOut,
                    offset: Offset(0, viewModel.filterPanelExpanded ? 0 : -1),
                    child: FilterWithKeyword(
                      hasSubtitle: viewModel.hasSubtitle,
                      onSubtitleChanged: (_) => viewModel.toggleSubtitleFilter(),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
} 