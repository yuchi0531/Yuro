import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:asmrapp/core/backup/backup_service.dart';

void main() {
  test('backup export/import round-trip preserves stored formats', () async {
    SharedPreferences.setMockInitialValues({
      'playback_history': jsonEncode([
        {
          'workId': 1,
          'title': 't',
          'sourceId': 's',
          'coverUrl': '',
          'positionMs': 0,
          'playedAt': '2026-01-01T00:00:00.000',
        },
      ]),
      'search_history': ['a', 'b'],
      'blocklist_keywords': ['ng'],
      'work_ratings': jsonEncode({'RJ1': 5}),
      'theme_mode': 'ThemeMode.dark',
      'use_dynamic_color': false,
      'seed_color': 0xFF2196F3,
      'app_locale': 'ja',
      'wakelock_enabled': true,
    });
    final prefs = await SharedPreferences.getInstance();

    final json = BackupService.exportToJson(prefs);
    final map = jsonDecode(json) as Map<String, dynamic>;
    expect(map['version'], BackupService.backupVersion);
    expect((map['search_history'] as List), ['a', 'b']);

    SharedPreferences.setMockInitialValues({});
    final fresh = await SharedPreferences.getInstance();
    await BackupService.importFromJson(fresh, json);

    expect(fresh.getStringList('search_history'), ['a', 'b']);
    expect(fresh.getStringList('blocklist_keywords'), ['ng']);
    expect(fresh.getString('theme_mode'), 'ThemeMode.dark');
    expect(fresh.getBool('use_dynamic_color'), isFalse);
    expect(fresh.getInt('seed_color'), 0xFF2196F3);
    expect(fresh.getString('app_locale'), 'ja');
    expect(fresh.getBool('wakelock_enabled'), isTrue);
    final ratings =
        jsonDecode(fresh.getString('work_ratings')!) as Map<String, dynamic>;
    expect(ratings['RJ1'], 5);
    final history =
        jsonDecode(fresh.getString('playback_history')!) as List<dynamic>;
    expect(history.length, 1);
  });

  test('backup import ignores invalid values', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await BackupService.importFromMap(prefs, {
      'search_history': 'not-a-list',
      'work_ratings': {'RJ1': 99},
      'use_dynamic_color': 'yes',
    });
    expect(prefs.getStringList('search_history'), isNull);
    final raw = prefs.getString('work_ratings');
    expect(raw, isNotNull);
    expect((jsonDecode(raw!) as Map).isEmpty, isTrue);
    expect(prefs.getBool('use_dynamic_color'), isNull);
  });

  test('backup import rejects non-object json', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    expect(
      () => BackupService.importFromJson(prefs, '[]'),
      throwsA(isA<FormatException>()),
    );
  });
}
