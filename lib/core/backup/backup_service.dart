import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 設定・データのバックアップ（エクスポート/インポート）。
///
/// 対象キー（既存の保存形式・キーをそのまま利用し、読み取り互換を維持）:
/// - `playback_history` (String: JSON List)
/// - `search_history` (StringList)
/// - `blocklist_keywords` (StringList)
/// - `work_ratings` (String: JSON Map)
/// - `theme_mode` (String), `use_dynamic_color` (bool), `seed_color` (int)
/// - `app_locale` (String)
/// - `wakelock_enabled` (bool)
class BackupService {
  static const backupFileName = 'yuro_backup.json';
  static const backupVersion = 1;

  static const keyPlaybackHistory = 'playback_history';
  static const keySearchHistory = 'search_history';
  static const keyBlocklist = 'blocklist_keywords';
  static const keyRatings = 'work_ratings';
  static const keyThemeMode = 'theme_mode';
  static const keyUseDynamicColor = 'use_dynamic_color';
  static const keySeedColor = 'seed_color';
  static const keyAppLocale = 'app_locale';
  static const keyWakeLock = 'wakelock_enabled';

  /// SharedPreferences の該当キーを Map にまとめる。
  static Map<String, dynamic> exportToMap(SharedPreferences prefs) {
    dynamic playbackHistory;
    final rawHistory = prefs.getString(keyPlaybackHistory);
    if (rawHistory != null && rawHistory.isNotEmpty) {
      try {
        playbackHistory = jsonDecode(rawHistory);
      } catch (_) {
        playbackHistory = null;
      }
    }
    dynamic ratings;
    final rawRatings = prefs.getString(keyRatings);
    if (rawRatings != null && rawRatings.isNotEmpty) {
      try {
        ratings = jsonDecode(rawRatings);
      } catch (_) {
        ratings = null;
      }
    }
    return {
      'version': backupVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      keyPlaybackHistory: playbackHistory,
      keySearchHistory: prefs.getStringList(keySearchHistory),
      keyBlocklist: prefs.getStringList(keyBlocklist),
      keyRatings: ratings,
      keyThemeMode: prefs.getString(keyThemeMode),
      keyUseDynamicColor: prefs.getBool(keyUseDynamicColor),
      keySeedColor: prefs.getInt(keySeedColor),
      keyAppLocale: prefs.getString(keyAppLocale),
      keyWakeLock: prefs.getBool(keyWakeLock),
    };
  }

  /// エクスポート用 JSON 文字列。
  static String exportToJson(SharedPreferences prefs) =>
      jsonEncode(exportToMap(prefs));

  /// アプリ文書ディレクトリの `yuro_backup.json` に保存する。
  static Future<File> saveToFile(String json) async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$backupFileName');
    return file.writeAsString(json, encoding: utf8);
  }

  /// アプリ文書ディレクトリの `yuro_backup.json` を読み込む。
  /// 存在しない・読み取れない場合は null。
  static Future<String?> loadFromFile() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/$backupFileName');
      if (!await file.exists()) return null;
      return file.readAsString(encoding: utf8);
    } catch (_) {
      return null;
    }
  }

  /// JSON 文字列を検証して復元する。不正な JSON の場合は [FormatException]。
  static Future<void> importFromJson(
    SharedPreferences prefs,
    String json,
  ) async {
    final decoded = jsonDecode(json);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid backup format');
    }
    await importFromMap(prefs, decoded);
  }

  /// Map から各キーを復元する。欠損キー・不正値は無視（部分復元）。
  /// 既存キー・形式の読み取り互換を維持するため、保存形式と同じ形で書き戻す。
  static Future<void> importFromMap(
    SharedPreferences prefs,
    Map<String, dynamic> map,
  ) async {
    final playbackHistory = map[keyPlaybackHistory];
    if (playbackHistory is List) {
      await prefs.setString(keyPlaybackHistory, jsonEncode(playbackHistory));
    }

    final searchHistory = map[keySearchHistory];
    if (searchHistory is List) {
      await prefs.setStringList(
        keySearchHistory,
        searchHistory.whereType<String>().toList(),
      );
    }

    final blocklist = map[keyBlocklist];
    if (blocklist is List) {
      await prefs.setStringList(
        keyBlocklist,
        blocklist.whereType<String>().toList(),
      );
    }

    final ratings = map[keyRatings];
    if (ratings is Map) {
      final filtered = <String, int>{};
      for (final entry in ratings.entries) {
        final value = entry.value is num
            ? (entry.value as num).toInt()
            : int.tryParse('${entry.value}');
        if (value != null && value >= 1 && value <= 5) {
          filtered['${entry.key}'] = value;
        }
      }
      await prefs.setString(keyRatings, jsonEncode(filtered));
    }

    final themeMode = map[keyThemeMode];
    if (themeMode is String && themeMode.isNotEmpty) {
      await prefs.setString(keyThemeMode, themeMode);
    }

    final useDynamicColor = map[keyUseDynamicColor];
    if (useDynamicColor is bool) {
      await prefs.setBool(keyUseDynamicColor, useDynamicColor);
    }

    final seedColor = map[keySeedColor];
    if (seedColor is int) {
      await prefs.setInt(keySeedColor, seedColor);
    }

    final appLocale = map[keyAppLocale];
    if (appLocale is String && appLocale.isNotEmpty) {
      await prefs.setString(keyAppLocale, appLocale);
    }

    final wakeLock = map[keyWakeLock];
    if (wakeLock is bool) {
      await prefs.setBool(keyWakeLock, wakeLock);
    }
  }
}
