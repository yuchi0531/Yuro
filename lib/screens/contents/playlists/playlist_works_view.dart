import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:asmrapp/data/models/my_lists/my_playlists/playlist.dart';
import 'package:asmrapp/presentation/viewmodels/playlist_works_viewmodel.dart';
import 'package:asmrapp/presentation/viewmodels/playlists_viewmodel.dart';
import 'package:asmrapp/widgets/work_grid/enhanced_work_grid_view.dart';
import 'package:asmrapp/widgets/work_card/work_card.dart';
import 'package:asmrapp/widgets/pagination_controls.dart';
import 'package:asmrapp/presentation/layouts/work_layout_strategy.dart';
import 'package:asmrapp/l10n/app_localizations.dart';

class PlaylistWorksView extends StatelessWidget {
  final Playlist playlist;
  final VoidCallback onBack;
  final WorkLayoutStrategy _layoutStrategy = const WorkLayoutStrategy();

  const PlaylistWorksView({
    super.key,
    required this.playlist,
    required this.onBack,
  });

  Future<void> _confirmAndDelete(
    BuildContext context,
    PlaylistWorksViewModel viewModel,
  ) async {
    final l10n = AppLocalizations.of(context);
    final count = viewModel.selectedCount;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.plbulk_deleteTitle),
        content: Text(l10n.plbulk_deleteConfirm(count)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final ok = await viewModel.removeSelectedWorks();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? l10n.plbulk_deleteSuccess(count)
              : (viewModel.error ?? l10n.plbulk_deleteFailed),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PlaylistWorksViewModel(playlist)..loadWorks(),
      child: Consumer<PlaylistWorksViewModel>(
        builder: (context, viewModel, child) {
          final l10n = AppLocalizations.of(context);
          return Column(
            children: [
              Material(
                elevation: 2,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back),
                        onPressed: viewModel.editMode
                            ? viewModel.exitEditMode
                            : onBack,
                      ),
                      Expanded(
                        child: Text(
                          viewModel.editMode
                              ? l10n.plbulk_selectedCount(
                                  viewModel.selectedCount)
                              : playlistDisplayName(
                                  playlist.name, l10n),
                          style: Theme.of(context).textTheme.titleMedium,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (viewModel.editMode) ...[
                        TextButton(
                          onPressed: viewModel.works.isEmpty
                              ? null
                              : viewModel.selectAll,
                          child: Text(l10n.plbulk_selectAll),
                        ),
                        TextButton(
                          onPressed: viewModel.exitEditMode,
                          child: Text(l10n.plbulk_done),
                        ),
                      ] else
                        TextButton.icon(
                          onPressed: viewModel.works.isEmpty
                              ? null
                              : () => viewModel.enterEditMode(),
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          label: Text(l10n.plbulk_edit),
                        ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: viewModel.editMode
                    ? _SelectableWorksGrid(
                        viewModel: viewModel,
                        layoutStrategy: _layoutStrategy,
                        onConfirmDelete: () =>
                            _confirmAndDelete(context, viewModel),
                      )
                    : EnhancedWorkGridView(
                        works: viewModel.works,
                        isLoading: viewModel.isLoading,
                        error: viewModel.error,
                        onRetry: () => viewModel.refresh(),
                        onRefresh: () => viewModel.refresh(),
                        currentPage: viewModel.currentPage,
                        totalPages: viewModel.totalPages,
                        onPageChanged: (page) =>
                            viewModel.loadWorks(page: page),
                        layoutStrategy: _layoutStrategy,
                        emptyMessage:
                            AppLocalizations.of(context).noWorks,
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SelectableWorksGrid extends StatelessWidget {
  final PlaylistWorksViewModel viewModel;
  final WorkLayoutStrategy layoutStrategy;
  final VoidCallback onConfirmDelete;

  const _SelectableWorksGrid({
    required this.viewModel,
    required this.layoutStrategy,
    required this.onConfirmDelete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final works = viewModel.works;

    Widget content;
    if (viewModel.isLoading && works.isEmpty) {
      content = const Center(child: CircularProgressIndicator());
    } else if (works.isEmpty) {
      content = RefreshIndicator(
        onRefresh: () => viewModel.refresh(),
        child: ListView(
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.4,
              child: Center(child: Text(l10n.noWorks)),
            ),
          ],
        ),
      );
    } else {
      final columns = layoutStrategy.getColumnsCount(context);
      final spacing = layoutStrategy.getColumnSpacing(context);
      content = RefreshIndicator(
        onRefresh: () => viewModel.refresh(),
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: layoutStrategy.getPadding(context),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: spacing,
                  mainAxisSpacing:
                      layoutStrategy.getRowSpacing(context),
                  childAspectRatio: 0.55,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final work = works[index];
                    final selected = viewModel.isSelected(work);
                    return GestureDetector(
                      onTap: () => viewModel.toggleSelection(work),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: WorkCard(work: work),
                          ),
                          Positioned(
                            top: 6,
                            right: 6,
                            child: Checkbox(
                              value: selected,
                              onChanged: (_) =>
                                  viewModel.toggleSelection(work),
                            ),
                          ),
                          if (selected)
                            Positioned.fill(
                              child: IgnorePointer(
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primary,
                                      width: 2,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                  childCount: works.length,
                ),
              ),
            ),
            if (viewModel.totalPages != null)
              SliverToBoxAdapter(
                child: PaginationControls(
                  currentPage: viewModel.currentPage,
                  totalPages: viewModel.totalPages!,
                  isLoading: viewModel.isLoading,
                  onPageChanged: (page) =>
                      viewModel.loadWorks(page: page),
                ),
              ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Expanded(child: content),
        SafeArea(
          top: false,
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              border: Border(
                top: BorderSide(
                  color: Theme.of(context).dividerColor,
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: viewModel.selectedCount == 0 ||
                            viewModel.isDeleting
                        ? null
                        : onConfirmDelete,
                    icon: viewModel.isDeleting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.delete_outline, size: 18),
                    label: Text(
                      l10n.plbulk_deleteWithCount(
                          viewModel.selectedCount),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
