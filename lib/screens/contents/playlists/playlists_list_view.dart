import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:asmrapp/presentation/viewmodels/playlists_viewmodel.dart';
import 'package:asmrapp/presentation/viewmodels/auth_viewmodel.dart';
import 'package:asmrapp/data/models/my_lists/my_playlists/playlist.dart';
import 'package:asmrapp/widgets/pagination_controls.dart';
import 'package:asmrapp/l10n/app_localizations.dart';

class PlaylistsListView extends StatelessWidget {
  final Function(Playlist) onPlaylistSelected;

  const PlaylistsListView({
    super.key,
    required this.onPlaylistSelected,
  });

  /// 成功/失敗を表示する共通 SnackBar
  void _showResultSnackBar(
    BuildContext context, {
    required bool success,
    required String message,
    String? errorMessage,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            success ? message : (errorMessage ?? AppLocalizations.of(context).operationFailedGeneric),
            style: TextStyle(color: colorScheme.onSurface),
          ),
          duration: const Duration(seconds: 2),
          backgroundColor: success
              ? colorScheme.surfaceContainerHighest
              : colorScheme.errorContainer,
          showCloseIcon: true,
          closeIconColor: colorScheme.onSurface,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  /// 新しいプレイリスト作成ダイアログ
  Future<void> _showCreatePlaylistDialog(BuildContext context) async {
    final viewModel = context.read<PlaylistsViewModel>();
    final controller = TextEditingController();
    final l10n = AppLocalizations.of(context);

    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l10n.newPlaylist),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(
              labelText: l10n.name,
              border: const OutlineInputBorder(),
            ),
            textInputAction: TextInputAction.done,
            onSubmitted: (value) => Navigator.of(dialogContext).pop(value.trim()),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(controller.text.trim()),
              child: Text(l10n.ok),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (name == null || name.isEmpty) return;

    final success = await viewModel.createPlaylist(name);
    if (context.mounted) {
      _showResultSnackBar(
        context,
        success: success,
        message: l10n.playlistCreated(name),
        errorMessage: viewModel.error,
      );
    }
  }

  /// 名前変更ダイアログ
  Future<void> _showRenamePlaylistDialog(
    BuildContext context,
    Playlist playlist,
  ) async {
    final viewModel = context.read<PlaylistsViewModel>();
    final controller = TextEditingController(text: playlist.name ?? '');
    final l10n = AppLocalizations.of(context);

    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l10n.rename),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(
              labelText: l10n.name,
              border: const OutlineInputBorder(),
            ),
            textInputAction: TextInputAction.done,
            onSubmitted: (value) => Navigator.of(dialogContext).pop(value.trim()),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(controller.text.trim()),
              child: Text(l10n.ok),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (name == null || name.isEmpty || name == playlist.name) return;

    final success = await viewModel.renamePlaylist(playlist, name);
    if (context.mounted) {
      _showResultSnackBar(
        context,
        success: success,
        message: l10n.playlistRenamed(
          playlistDisplayName(playlist.name, l10n),
          name,
        ),
        errorMessage: viewModel.error,
      );
    }
  }

  /// 削除確認ダイアログ
  Future<void> _showDeletePlaylistDialog(
    BuildContext context,
    Playlist playlist,
  ) async {
    final viewModel = context.read<PlaylistsViewModel>();
    final l10n = AppLocalizations.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final colorScheme = Theme.of(dialogContext).colorScheme;
        return AlertDialog(
          title: Text(l10n.delete),
          content: Text(l10n.deletePlaylistConfirm(playlistDisplayName(playlist.name, l10n))),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: colorScheme.error,
                foregroundColor: colorScheme.onError,
              ),
              child: Text(l10n.delete),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    final success = await viewModel.deletePlaylist(playlist);
    if (context.mounted) {
      _showResultSnackBar(
        context,
        success: success,
        message: l10n.playlistDeleted(playlistDisplayName(playlist.name, l10n)),
        errorMessage: viewModel.error,
      );
    }
  }

  /// プレイリストの操作メニュー（名前変更 / 削除）
  Widget _buildPlaylistMenu(
    BuildContext context,
    Playlist playlist,
    bool isLoggedIn,
  ) {
    if (!isLoggedIn) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);
    return PopupMenuButton<String>(
      onSelected: (value) {
        switch (value) {
          case 'rename':
            _showRenamePlaylistDialog(context, playlist);
          case 'delete':
            _showDeletePlaylistDialog(context, playlist);
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'rename',
          child: Text(l10n.rename),
        ),
        PopupMenuItem(
          value: 'delete',
          child: Text(l10n.delete),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = context.watch<AuthViewModel>().isLoggedIn;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      floatingActionButton: isLoggedIn
          ? FloatingActionButton(
              onPressed: () => _showCreatePlaylistDialog(context),
              tooltip: l10n.newPlaylist,
              child: const Icon(Icons.add),
            )
          : null,
      body: Consumer<PlaylistsViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading && viewModel.playlists.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (viewModel.error != null && viewModel.playlists.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(viewModel.error!),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: viewModel.refresh,
                    child: Text(l10n.retry),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: viewModel.refresh,
            child: Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: viewModel.playlists.length,
                    itemBuilder: (context, index) {
                      final playlist = viewModel.playlists[index];
                      return ListTile(
                        leading: const Icon(Icons.playlist_play),
                        title: Text(playlistDisplayName(playlist.name, l10n)),
                        subtitle: Text(l10n.worksCount(playlist.worksCount ?? 0)),
                        trailing:
                            _buildPlaylistMenu(context, playlist, isLoggedIn),
                        onTap: () => onPlaylistSelected(playlist),
                      );
                    },
                  ),
                ),
                if (viewModel.playlists.isNotEmpty)
                  PaginationControls(
                    currentPage: viewModel.currentPage,
                    totalPages: viewModel.totalPages ?? 1,
                    isLoading: viewModel.isLoading,
                    onPageChanged: (page) => viewModel.loadPlaylists(page: page),
                  ),
                // FAB と重ならないよう余白を確保
                if (isLoggedIn && viewModel.playlists.isNotEmpty)
                  const SizedBox(height: 88),
              ],
            ),
          );
        },
      ),
    );
  }
}
