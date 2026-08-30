import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:asmrapp/presentation/viewmodels/settings/cache_manager_viewmodel.dart';
import 'package:asmrapp/l10n/app_localizations.dart';

class CacheManagerScreen extends StatelessWidget {
  const CacheManagerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CacheManagerViewModel()..loadCacheSize(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(AppLocalizations.of(context).cacheManager),
        ),
        body: Consumer<CacheManagerViewModel>(
          builder: (context, viewModel, _) {
            final l10n = AppLocalizations.of(context);
            if (viewModel.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (viewModel.error != null) {
              return Center(
                child: Text(
                  viewModel.error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              );
            }

            return ListView(
              children: [
                // 音频缓存
                ListTile(
                  title: Text(l10n.audioCache),
                  subtitle: Text(viewModel.audioCacheSizeFormatted),
                  trailing: TextButton(
                    onPressed: viewModel.isLoading
                      ? null
                      : () => viewModel.clearAudioCache(),
                    child: Text(l10n.delete),
                  ),
                ),
                const Divider(),

                // 字幕缓存
                ListTile(
                  title: Text(l10n.subtitleCache),
                  subtitle: Text(viewModel.subtitleCacheSizeFormatted),
                  trailing: TextButton(
                    onPressed: viewModel.isLoading
                      ? null
                      : () => viewModel.clearSubtitleCache(),
                    child: Text(l10n.delete),
                  ),
                ),
                const Divider(),

                // 总缓存大小
                ListTile(
                  title: Text(l10n.totalCacheSize),
                  subtitle: Text(viewModel.totalCacheSizeFormatted),
                  trailing: TextButton(
                    onPressed: viewModel.isLoading
                      ? null
                      : () => viewModel.clearAllCache(),
                    child: Text(l10n.deleteAll),
                  ),
                ),
                const Divider(),

                // 缓存说明
                ListTile(
                  title: Text(l10n.aboutCache),
                  subtitle: Text(l10n.cacheDescription),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
} 