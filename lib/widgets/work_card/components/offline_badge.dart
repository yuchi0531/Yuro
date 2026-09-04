import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:asmrapp/core/audio/cache/audio_cache_manager.dart';
import 'package:asmrapp/l10n/app_localizations.dart';

/// 作品カード用のオフライン可能バッジ。
/// [audioUrls] が null・空の場合は何も表示せず、キャッシュ判定の I/O も行わない。
/// Future を State で保持するため、スクロール時の再ビルドで再判定しない。
class OfflineBadge extends StatefulWidget {
  final List<String>? audioUrls;
  final bool requireAll;

  const OfflineBadge({
    super.key,
    this.audioUrls,
    this.requireAll = true,
  });

  @override
  State<OfflineBadge> createState() => _OfflineBadgeState();
}

class _OfflineBadgeState extends State<OfflineBadge> {
  Future<bool>? _future;

  @override
  void initState() {
    super.initState();
    _future = _check(widget.audioUrls);
  }

  @override
  void didUpdateWidget(OfflineBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!listEquals(oldWidget.audioUrls, widget.audioUrls) ||
        oldWidget.requireAll != widget.requireAll) {
      _future = _check(widget.audioUrls);
    }
  }

  Future<bool>? _check(List<String>? urls) {
    if (urls == null || urls.isEmpty) return null;
    return AudioCacheManager.isWorkCached(urls, requireAll: widget.requireAll);
  }

  @override
  Widget build(BuildContext context) {
    final future = _future;
    if (future == null) return const SizedBox.shrink();
    return FutureBuilder<bool>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.data != true) return const SizedBox.shrink();
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.download_done,
                size: 12,
                color: Colors.white,
              ),
              const SizedBox(width: 4),
              Text(
                AppLocalizations.of(context).offline_available,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.white,
                      fontSize: 12,
                    ),
              ),
            ],
          ),
        );
      },
    );
  }
}
