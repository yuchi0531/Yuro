import 'package:asmrapp/l10n/app_localizations.dart';

/// 履歴・統計画面で共有する日付整形。
/// 当日は「今日 HH:mm」、前日は「昨日」、それ以外は「yyyy/M/d」。
class DateFormatter {
  static String format(DateTime date, AppLocalizations l10n) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final diff = today.difference(target).inDays;
    final time =
        '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    if (diff == 0) return l10n.todayAt(time);
    if (diff == 1) return l10n.yesterday;
    return '${date.year}/${date.month}/${date.day}';
  }
}
