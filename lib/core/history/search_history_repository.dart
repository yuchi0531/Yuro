import 'package:shared_preferences/shared_preferences.dart';

class SearchHistoryRepository {
  static const _key = 'search_history';
  static const _maxItems = 10;
  final SharedPreferences _prefs;

  SearchHistoryRepository(this._prefs);

  Future<List<String>> load() async => _prefs.getStringList(_key) ?? [];

  Future<void> add(String keyword) async {
    final trimmed = keyword.trim();
    if (trimmed.isEmpty) return;
    final list = await load();
    list.remove(trimmed);
    list.insert(0, trimmed);
    if (list.length > _maxItems) list.removeRange(_maxItems, list.length);
    await _prefs.setStringList(_key, list);
  }

  Future<void> remove(String keyword) async {
    final list = await load();
    list.remove(keyword);
    await _prefs.setStringList(_key, list);
  }

  Future<void> clear() async => _prefs.remove(_key);
}
