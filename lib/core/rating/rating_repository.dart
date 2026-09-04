import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// 作品ごとのローカル評価（1〜5）を SharedPreferences に保存するリポジトリ。
///
/// サーバ API 仕様が不明のためローカル保存を優先し、
/// キー [storageKey] に workId → 1〜5 の Map を JSON で保持する。
class RatingRepository {
  static const storageKey = 'work_ratings';

  static const minRating = 1;
  static const maxRating = 5;

  final SharedPreferences _prefs;

  RatingRepository(this._prefs);

  Map<String, int> _loadAll() {
    final raw = _prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final ratings = {
        for (final entry in decoded.entries)
          entry.key: (entry.value as num).toInt(),
      };
      ratings.removeWhere((_, v) => v < minRating || v > maxRating);
      return ratings;
    } catch (_) {
      return {};
    }
  }

  /// 全評価を取得する。
  Future<Map<String, int>> loadAll() async => _loadAll();

  /// [workId] の評価（1〜5）を返す。未評価なら null。
  int? getRating(String workId) => _loadAll()[workId];

  /// [workId] に [rating]（1〜5）を保存する。範囲外は無視する。
  Future<void> setRating(String workId, int rating) async {
    if (rating < minRating || rating > maxRating) return;
    final ratings = _loadAll();
    ratings[workId] = rating;
    await _prefs.setString(storageKey, jsonEncode(ratings));
  }

  /// [workId] の評価を削除する。
  Future<void> removeRating(String workId) async {
    final ratings = _loadAll();
    if (ratings.remove(workId) == null) return;
    await _prefs.setString(storageKey, jsonEncode(ratings));
  }
}
