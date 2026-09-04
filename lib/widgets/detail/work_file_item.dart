import 'package:flutter/material.dart';
import 'package:asmrapp/core/audio/cache/audio_cache_manager.dart';
import 'package:asmrapp/data/models/files/child.dart';
import 'package:asmrapp/l10n/app_localizations.dart';
import 'package:asmrapp/utils/logger.dart';
import 'package:asmrapp/utils/file_size_formatter.dart';

class WorkFileItem extends StatelessWidget {
  final Child file;
  final double indentation;
  final Function(Child file)? onFileTap;

  const WorkFileItem({
    super.key,
    required this.file,
    required this.indentation,
    this.onFileTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isAudio = file.type?.toLowerCase() == 'audio';
    final colorScheme = Theme.of(context).colorScheme;
    
    return Padding(
      padding: EdgeInsets.only(left: indentation),
      child: ListTile(
        title: Text(
          file.title ?? '',
          style: TextStyle(
            color: colorScheme.onSurface,
          ),
        ),
        subtitle: Text(
          FileSizeFormatter.format(file.size),
          style: TextStyle(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        leading: Icon(
          isAudio ? Icons.audio_file : Icons.insert_drive_file,
          color: isAudio ? Colors.green : Colors.blue,
        ),
        dense: true,
        trailing: isAudio && file.mediaDownloadUrl != null
            ? _CachedIndicator(url: file.mediaDownloadUrl!)
            : null,
        onTap: isAudio ? () {
          AppLogger.debug('点击音频文件: ${file.title}');
          onFileTap?.call(file);
        } : null,
      ),
    );
  }
}

/// 音声ファイル行用の小さなキャッシュ済みインジケータ。
/// [AudioCacheManager.isUrlCached] による読み取り専用判定のみ行い、
/// キャッシュ済みの場合のみ小さなアイコンを表示する。
/// ダウンロードセクション（Wave3 #5）とは重複しない行レベルの表示に留める。
class _CachedIndicator extends StatefulWidget {
  final String url;

  const _CachedIndicator({required this.url});

  @override
  State<_CachedIndicator> createState() => _CachedIndicatorState();
}

class _CachedIndicatorState extends State<_CachedIndicator> {
  Future<bool>? _future;

  @override
  void initState() {
    super.initState();
    _future = AudioCacheManager.isUrlCached(widget.url);
  }

  @override
  void didUpdateWidget(_CachedIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      _future = AudioCacheManager.isUrlCached(widget.url);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.data != true) return const SizedBox.shrink();
        return Tooltip(
          message: AppLocalizations.of(context).offline_available,
          child: Icon(
            Icons.download_done,
            size: 16,
            color: Theme.of(context).colorScheme.primary,
            semanticLabel:
                AppLocalizations.of(context).offline_available,
          ),
        );
      },
    );
  }
}
