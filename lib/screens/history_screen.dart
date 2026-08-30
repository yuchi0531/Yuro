import 'package:cached_network_image/cached_network_image.dart';
import 'package:get_it/get_it.dart';
import 'package:flutter/material.dart';
import 'package:asmrapp/core/history/playback_history_entry.dart';
import 'package:asmrapp/core/history/playback_history_repository.dart';
import 'package:asmrapp/data/models/works/work.dart';
import 'package:asmrapp/screens/detail_screen.dart';
import 'package:asmrapp/l10n/app_localizations.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _repository = GetIt.I<PlaybackHistoryRepository>();
  List<PlaybackHistoryEntry>? _entries;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final entries = await _repository.load();
    if (mounted) {
      setState(() => _entries = entries);
    }
  }

  String _formatDate(DateTime date, AppLocalizations l10n) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final diff = today.difference(target).inDays;
    final time = '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    if (diff == 0) return l10n.todayAt(time);
    if (diff == 1) return l10n.yesterday;
    return '${date.year}/${date.month}/${date.day}';
  }

  void _openDetail(PlaybackHistoryEntry entry) {
    // 履歴エントリから Work を再構築して DetailScreen へ遷移
    final work = Work(
      id: entry.workId,
      title: entry.title,
      sourceId: entry.sourceId.isEmpty ? null : entry.sourceId,
      mainCoverUrl: entry.coverUrl.isEmpty ? null : entry.coverUrl,
    );
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailScreen(work: work),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final entries = _entries;
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.playbackHistory),
      ),
      body: entries == null
          ? const Center(child: CircularProgressIndicator())
          : entries.isEmpty
              ? Center(child: Text(l10n.noHistory))
              : ListView.separated(
                  itemCount: entries.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final entry = entries[index];
                    final date = DateTime.tryParse(entry.playedAt);
                    return ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox(
                          width: 48,
                          height: 48,
                          child: entry.coverUrl.isEmpty
                              ? Container(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .surfaceContainerHighest,
                                  child: const Icon(Icons.music_note),
                                )
                              : CachedNetworkImage(
                                  imageUrl: entry.coverUrl,
                                  fit: BoxFit.cover,
                                  errorWidget: (context, error, stackTrace) =>
                                      Container(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .surfaceContainerHighest,
                                    child: const Icon(Icons.music_note),
                                  ),
                                ),
                        ),
                      ),
                      title: Text(
                        entry.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        '${date != null ? _formatDate(date, l10n) : ''}'
                        '${entry.positionMs > 0 ? ' ・ ${l10n.positionLabel((entry.positionMs ~/ 60000), ((entry.positionMs % 60000) ~/ 1000))}' : ''}',
                      ),
                      onTap: () => _openDetail(entry),
                    );
                  },
                ),
    );
  }
}
