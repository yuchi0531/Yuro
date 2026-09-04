import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import 'package:asmrapp/core/history/playback_history_entry.dart';
import 'package:asmrapp/core/history/playback_history_repository.dart';
import 'package:asmrapp/l10n/app_localizations.dart';
import 'package:asmrapp/utils/date_formatter.dart';

/// 履歴エントリ一覧から算出した再生統計。
@immutable
class StatsSummary {
  const StatsSummary({
    required this.totalPlays,
    required this.uniqueWorks,
    required this.activeDays,
    required this.favoriteHour,
    required this.recentWeekPlays,
    required this.recentEntries,
  });

  /// 保持されている履歴内（最大50件）の件数。生涯累計ではない。
  final int totalPlays;

  /// 再生した作品の種類数（workId の distinct 数）。
  final int uniqueWorks;

  /// 再生記録のある日数。
  final int activeDays;

  /// 最も再生回数の多い時間帯（0-23）。記録がなければ null。
  final int? favoriteHour;

  /// 直近7日間の再生回数。
  final int recentWeekPlays;

  /// 再生日の新しい順に最大5件。
  final List<PlaybackHistoryEntry> recentEntries;
}

/// entry の workId/title/playedAt/positionMs から算出可能な統計を集計する。
/// サークル名は entry に含まれないため対象外。
StatsSummary summarizePlaybackHistory(
  List<PlaybackHistoryEntry> entries, {
  DateTime? now,
}) {
  final current = now ?? DateTime.now();
  final weekAgo = current.subtract(const Duration(days: 7));
  final days = <DateTime>{};
  final workIds = <int>{};
  final hours = List<int>.filled(24, 0);
  var recentWeek = 0;

  final dated = <({PlaybackHistoryEntry entry, DateTime? playedAt})>[];
  for (final entry in entries) {
    workIds.add(entry.workId);
    final parsed = DateTime.tryParse(entry.playedAt);
    final local = parsed == null
        ? null
        : (parsed.isUtc ? parsed.toLocal() : parsed);
    if (local != null) {
      days.add(DateTime(local.year, local.month, local.day));
      hours[local.hour]++;
      if (!local.isBefore(weekAgo) && !local.isAfter(current)) {
        recentWeek++;
      }
    }
    dated.add((entry: entry, playedAt: local));
  }

  int? favoriteHour;
  var maxCount = 0;
  for (var h = 0; h < 24; h++) {
    if (hours[h] > maxCount) {
      maxCount = hours[h];
      favoriteHour = h;
    }
  }

  dated.sort((a, b) {
    final da = a.playedAt;
    final db = b.playedAt;
    if (da == null && db == null) return 0;
    if (da == null) return 1;
    if (db == null) return -1;
    return db.compareTo(da);
  });

  return StatsSummary(
    totalPlays: entries.length,
    uniqueWorks: workIds.length,
    activeDays: days.length,
    favoriteHour: favoriteHour,
    recentWeekPlays: recentWeek,
    recentEntries: dated.take(5).map((e) => e.entry).toList(),
  );
}

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  late final Future<StatsSummary> _future;

  @override
  void initState() {
    super.initState();
    _future = GetIt.I<PlaybackHistoryRepository>()
        .load()
        .then(summarizePlaybackHistory);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.stats_title)),
      body: FutureBuilder<StatsSummary>(
        future: _future,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            if (snapshot.hasError) {
              return Center(
                child: Text(l10n.operationFailed('${snapshot.error}')),
              );
            }
            return const Center(child: CircularProgressIndicator());
          }
          final summary = snapshot.data!;
          if (summary.totalPlays == 0) {
            return Center(child: Text(l10n.stats_noData));
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.4,
                children: [
                  _StatCard(
                    label: l10n.stats_totalPlays,
                    value: '${summary.totalPlays}',
                  ),
                  _StatCard(
                    label: l10n.stats_uniqueWorks,
                    value: '${summary.uniqueWorks}',
                  ),
                  _StatCard(
                    label: l10n.stats_activeDays,
                    value: '${summary.activeDays}',
                  ),
                  _StatCard(
                    label: l10n.stats_favoriteHour,
                    value: summary.favoriteHour == null
                        ? l10n.stats_noFavoriteHour
                        : l10n.stats_hourValue(summary.favoriteHour!),
                  ),
                  _StatCard(
                    label: l10n.stats_recentWeek,
                    value: '${summary.recentWeekPlays}',
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                l10n.stats_recentPlays,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              ...summary.recentEntries.map((entry) {
                final date = DateTime.tryParse(entry.playedAt);
                return ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    entry.title.isEmpty ? l10n.unknownWork : entry.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                    subtitle: date == null
                        ? null
                        : Text(DateFormatter.format(
                            date.isUtc ? date.toLocal() : date, l10n)),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              value,
              style: theme.textTheme.headlineSmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: theme.textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
