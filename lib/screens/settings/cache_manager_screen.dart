import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:asmrapp/presentation/viewmodels/settings/cache_manager_viewmodel.dart';

class CacheManagerScreen extends StatelessWidget {
  const CacheManagerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CacheManagerViewModel()..loadCacheSize(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('キャッシュ管理'),
        ),
        body: Consumer<CacheManagerViewModel>(
          builder: (context, viewModel, _) {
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
                  title: const Text('音声キャッシュ'),
                  subtitle: Text(viewModel.audioCacheSizeFormatted),
                  trailing: TextButton(
                    onPressed: viewModel.isLoading
                      ? null
                      : () => viewModel.clearAudioCache(),
                    child: const Text('削除'),
                  ),
                ),
                const Divider(),

                // 字幕缓存
                ListTile(
                  title: const Text('字幕キャッシュ'),
                  subtitle: Text(viewModel.subtitleCacheSizeFormatted),
                  trailing: TextButton(
                    onPressed: viewModel.isLoading
                      ? null
                      : () => viewModel.clearSubtitleCache(),
                    child: const Text('削除'),
                  ),
                ),
                const Divider(),

                // 总缓存大小
                ListTile(
                  title: const Text('合計キャッシュサイズ'),
                  subtitle: Text(viewModel.totalCacheSizeFormatted),
                  trailing: TextButton(
                    onPressed: viewModel.isLoading
                      ? null
                      : () => viewModel.clearAllCache(),
                    child: const Text('すべて削除'),
                  ),
                ),
                const Divider(),

                // 缓存说明
                const ListTile(
                  title: Text('キャッシュについて'),
                  subtitle: Text(
                    'キャッシュは最近再生した音声ファイルや字幕ファイルを保存し、再再生時の読み込みを高速化するために使用されます。'
                    '期限切れや上限超過のキャッシュは自動的に削除されます。'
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