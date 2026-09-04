import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'playback_history_entry.dart';

class PlaybackHistoryRepository {
  static const _key = 'playback_history';
  static const _maxItems = 50;
  final SharedPreferences _prefs;

  PlaybackHistoryRepository(this._prefs);

  Future<List<PlaybackHistoryEntry>> load() async {
    final raw = _prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = (jsonDecode(raw) as List)
          .map((e) => PlaybackHistoryEntry.fromJson(e as Map<String, dynamic>))
          .toList();
      return list;
    } catch (_) {
      return [];
    }
  }

  Future<void> record({
    required int workId,
    required String title,
    String sourceId = '',
    String coverUrl = '',
    int positionMs = 0,
  }) async {
    final list = await load();
    list.removeWhere((e) => e.workId == workId);
    list.insert(
      0,
      PlaybackHistoryEntry(
        workId: workId,
        title: title,
        sourceId: sourceId,
        coverUrl: coverUrl,
        positionMs: positionMs,
        playedAt: DateTime.now().toIso8601String(),
      ),
    );
    if (list.length > _maxItems) list.removeRange(_maxItems, list.length);
    await _save(list);
  }

  Future<void> remove(int workId) async {
    final list = await load();
    list.removeWhere((e) => e.workId == workId);
    await _save(list);
  }

  Future<void> clear() async {
    await _prefs.remove(_key);
  }

  Future<void> _save(List<PlaybackHistoryEntry> list) async {
    await _prefs.setString(
      _key,
      jsonEncode(list.map((e) => e.toJson()).toList()),
    );
  }
}
