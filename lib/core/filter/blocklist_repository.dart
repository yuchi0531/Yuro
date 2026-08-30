import 'package:shared_preferences/shared_preferences.dart';

import '../../data/models/works/work.dart';

class BlocklistRepository {
  static const _key = 'blocklist_keywords';
  final SharedPreferences _prefs;

  BlocklistRepository(this._prefs);

  Future<List<String>> load() async => _prefs.getStringList(_key) ?? [];

  Future<void> add(String keyword) async {
    final list = await load();
    if (list.contains(keyword)) return;
    list.add(keyword);
    await _prefs.setStringList(_key, list);
  }

  Future<void> remove(String keyword) async {
    final list = await load();
    list.remove(keyword);
    await _prefs.setStringList(_key, list);
  }

  /// ブロックリストのキーワードをサークル名・作品タイトルに含む作品を除外する
  Future<List<Work>> filterWorks(List<Work> works) async {
    final blocklist = await load();
    if (blocklist.isEmpty) return works;
    return works
        .where((w) {
          final maker = w.circle?.name ?? '';
          final title = w.title ?? '';
          return !blocklist.any((kw) => maker.contains(kw) || title.contains(kw));
        })
        .toList();
  }
}
