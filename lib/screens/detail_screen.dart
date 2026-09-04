import 'package:asmrapp/widgets/mini_player/mini_player.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:asmrapp/data/models/works/work.dart';
import 'package:asmrapp/widgets/detail/work_cover.dart';
import 'package:asmrapp/widgets/detail/work_info.dart';
import 'package:asmrapp/widgets/detail/work_files_list.dart';
import 'package:asmrapp/widgets/detail/work_files_skeleton.dart';
import 'package:asmrapp/presentation/viewmodels/detail_viewmodel.dart';
import 'package:asmrapp/widgets/detail/work_action_buttons.dart';
import 'package:asmrapp/screens/similar_works_screen.dart';
import 'package:asmrapp/l10n/app_localizations.dart';

class DetailScreen extends StatelessWidget {
  final Work work;
  final bool fromPlayer;

  const DetailScreen({
    super.key,
    required this.work,
    this.fromPlayer = false,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => DetailViewModel(
        work: work,
      )..loadFiles(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(work.sourceId ?? ''),
        ),
        body: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 720;
            return SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: MiniPlayer.height),
              child: isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 320,
                          child: _buildLeftPane(context),
                        ),
                        Expanded(
                          child: _buildFilesPane(context),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLeftPane(context),
                        _buildFilesPane(context),
                      ],
                    ),
            );
          },
        ),
        bottomSheet: const MiniPlayer(),
      ),
    );
  }

  /// 左ペイン（狭い場合は上部）: 作品情報ヘッダー・詳細・アクションボタン
  Widget _buildLeftPane(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        WorkCover(
          imageUrl: work.mainCoverUrl ?? '',
          workId: work.id ?? 0,
          sourceId: work.sourceId ?? '',
          releaseDate: work.release,
          heroTag: 'work-cover-${work.id}',
        ),
        WorkInfo(work: work),
        Consumer<DetailViewModel>(
          builder: (context, viewModel, _) => WorkActionButtons(
            hasRecommendations: viewModel.hasRecommendations,
            checkingRecommendations: viewModel.checkingRecommendations,
            onRecommendationsTap: () {
              Navigator.of(context).push(
                PageRouteBuilder(
                  pageBuilder: (context, animation, secondaryAnimation) =>
                      SimilarWorksScreen(work: work),
                  transitionsBuilder: (context, animation, secondaryAnimation, child) {
                    const begin = Offset(1.0, 0.0);
                    const end = Offset.zero;
                    const curve = Curves.easeInOut;
                    var tween = Tween(begin: begin, end: end).chain(
                      CurveTween(curve: curve),
                    );
                    return SlideTransition(
                      position: animation.drive(tween),
                      child: child,
                    );
                  },
                ),
              );
            },
            onFavoriteTap: () => viewModel.showPlaylistsDialog(context),
            loadingFavorite: viewModel.loadingFavorite,
            onMarkTap: () => viewModel.showMarkDialog(context),
            currentMarkStatus: viewModel.currentMarkStatus,
            loadingMark: viewModel.loadingMark,
          ),
        ),
      ],
    );
  }

  /// 右ペイン（狭い場合は下部）: ファイル一覧（ダウンロードセクション含む）
  Widget _buildFilesPane(BuildContext context) {
    return Consumer<DetailViewModel>(
      builder: (context, viewModel, _) {
        if (viewModel.isLoading) {
          return const WorkFilesSkeleton();
        }

        if (viewModel.error != null) {
          return Center(
            child: Text(
              viewModel.error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          );
        }

        if (viewModel.files != null) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _DownloadSection(viewModel: viewModel),
              WorkFilesList(
                files: viewModel.files!,
                onFileTap: (file) async {
                  try {
                    await viewModel.playFile(file, context);
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            AppLocalizations.of(context).playFailed('$e'),
                          ),
                        ),
                      );
                    }
                  }
                },
              ),
            ],
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}

/// M13注: l10n の dl_partial 生成署名は (failed, success) 順だが、
/// 文面は {success}…{failed} 順のため位置引数のままでは順序ミスが起きやすい。
/// 必ずこの名前付きラッパー経由で呼ぶこと（呼び出し側と文面の整合性を保つ）。
String _dlPartialMessage(
  AppLocalizations l10n, {
  required int success,
  required int failed,
}) {
  return l10n.dl_partial(failed, success);
}

/// 「全ファイルを保存」ボタンとダウンロード進捗表示
class _DownloadSection extends StatelessWidget {
  final DetailViewModel viewModel;

  const _DownloadSection({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (viewModel.isDownloading) ...[
            LinearProgressIndicator(
              value: viewModel.downloadProgress,
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.saving(viewModel.downloadedCount, viewModel.totalCount),
              style: theme.textTheme.bodySmall,
            ),
          ] else ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () => _download(context, retryOnly: false),
                  icon: const Icon(Icons.download),
                  label: Text(l10n.downloadAll),
                ),
                if (viewModel.hasDownloadFailure)
                  OutlinedButton.icon(
                    onPressed: () => _download(context, retryOnly: true),
                    icon: const Icon(Icons.refresh),
                    label: Text(
                      '${l10n.dl_retry} (${viewModel.lastFailedCount})',
                    ),
                  ),
              ],
            ),
            if (viewModel.hasDownloadFailure)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  _dlPartialMessage(
                    l10n,
                    success: viewModel.lastSucceededCount,
                    failed: viewModel.lastFailedCount,
                  ),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Future<void> _download(BuildContext context, {required bool retryOnly}) async {
    final l10n = AppLocalizations.of(context);
    try {
      final result = retryOnly
          ? await viewModel.retryFailedDownloads()
          : await viewModel.downloadWorkFiles();
      if (!context.mounted) return;
      final String message;
      if (result.isAllSuccess) {
        message = l10n.saveComplete;
      } else if (result.succeeded == 0) {
        message = l10n.dl_allFailed(result.failed);
      } else {
        message = _dlPartialMessage(
          l10n,
          success: result.succeeded,
          failed: result.failed,
        );
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } on DownloadNoAudioException {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.dl_noAudio),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.saveFailed('$e'))),
        );
      }
    }
  }
}
