import 'package:cached_network_image/cached_network_image.dart';
import 'package:get_it/get_it.dart';
import 'package:flutter/material.dart';
import 'package:asmrapp/core/audio/i_audio_player_service.dart';
import 'package:asmrapp/core/audio/models/playback_context.dart';
import 'package:asmrapp/core/history/playback_history_entry.dart';
import 'package:asmrapp/core/history/playback_history_repository.dart';
import 'package:asmrapp/data/models/files/child.dart';
import 'package:asmrapp/data/models/works/work.dart';
import 'package:asmrapp/data/services/api_service.dart';
import 'package:asmrapp/l10n/app_localizations.dart';
import 'package:asmrapp/utils/date_formatter.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _repository = GetIt.I<PlaybackHistoryRepository>();
  List<PlaybackHistoryEntry>? _entries;
  final _playingIds = <int>{};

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

  Future<void> _removeEntry(PlaybackHistoryEntry entry) async {
    await _repository.remove(entry.workId);
    if (mounted) {
      setState(() => _entries?.removeWhere((e) => e.workId == entry.workId));
    }
  }

  Future<void> _clearAll() async {
    await _repository.clear();
    if (mounted) {
      setState(() => _entries = []);
    }
  }

  /// 履歴エントリから直接再生する。DetailScreen を経由せず、
  /// workId でファイル一覧を取得して先頭の音声を playWithContext で再生する。
  Future<void> _playEntry(PlaybackHistoryEntry entry) async {
    if (_playingIds.contains(entry.workId)) return;
    setState(() => _playingIds.add(entry.workId));
    try {
      final apiService = GetIt.I<ApiService>();
      final files = await apiService.getWorkFiles(entry.workId.toString());
      final firstAudio = _findFirstAudio(files.children);
      if (!mounted) return;
      if (firstAudio == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).hist_noAudio)),
        );
        return;
      }
      final work = Work(
        id: entry.workId,
        title: entry.title,
        sourceId: entry.sourceId.isEmpty ? null : entry.sourceId,
        mainCoverUrl: entry.coverUrl.isEmpty ? null : entry.coverUrl,
      );
      final playbackContext = PlaybackContext(
        work: work,
        files: files,
        currentFile: firstAudio,
      );
      await GetIt.I<IAudioPlayerService>().playWithContext(playbackContext);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).playFailed('$e')),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _playingIds.remove(entry.workId));
      }
    }
  }

  /// ファイルツリーを深さ優先で走査し、先頭の再生可能な音声ファイルを返す。
  static Child? _findFirstAudio(List<Child>? children) {
    if (children == null) return null;
    for (final child in children) {
      if (child.children != null && child.children!.isNotEmpty) {
        final found = _findFirstAudio(child.children);
        if (found != null) return found;
      }
      final title = child.title?.toLowerCase() ?? '';
      final isAudio = child.type?.toLowerCase() == 'audio' ||
          title.endsWith('.mp3') ||
          title.endsWith('.wav');
      if (isAudio && child.mediaDownloadUrl != null) return child;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final entries = _entries;
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.playbackHistory),
        actions: [
          if (entries != null && entries.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              tooltip: l10n.hist_clearAll,
              onPressed: _clearAll,
            ),
        ],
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
                    final isLoading = _playingIds.contains(entry.workId);
                    return Dismissible(
                      key: ValueKey(entry.workId),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        color: Theme.of(context).colorScheme.error,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 16),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      onDismissed: (_) => _removeEntry(entry),
                      child: ListTile(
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
                          '${date != null ? DateFormatter.format(date, l10n) : ''}'
                          '${entry.positionMs > 0 ? ' ・ ${l10n.positionLabel((entry.positionMs ~/ 60000), ((entry.positionMs % 60000) ~/ 1000))}' : ''}',
                        ),
                        trailing: isLoading
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2),
                              )
                            : IconButton(
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () => _removeEntry(entry),
                              ),
                        onTap: () => _playEntry(entry),
                      ),
                    );
                  },
                ),
    );
  }
}
