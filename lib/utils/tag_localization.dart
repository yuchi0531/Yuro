import 'package:flutter/widgets.dart';

import '../data/models/works/tag.dart';

/// アプリの表示言語に応じたタグ名を返す。
///
/// API は i18n に en-us / ja-jp / zh-cn を返すが、表示側で固定順に選ぶと
/// アプリの言語設定が反映されないため、選択ロジックをここに一元化する。
extension TagLocalizedName on Tag {
  /// [locale] に対応するタグ名。
  ///
  /// 対象言語の訳が無い場合は、他の訳 → 原名の順にフォールバックする。
  /// 表示できる名前がまったく無い場合は空文字列を返す。
  String localizedName(Locale locale) {
    final preferred = _translationFor(locale.languageCode);
    if (preferred != null && preferred.isNotEmpty) return preferred;

    for (final candidate in [
      i18n?.jaJp?.name,
      i18n?.enUs?.name,
      i18n?.zhCn?.name,
      name,
    ]) {
      if (candidate != null && candidate.isNotEmpty) return candidate;
    }
    return '';
  }

  String? _translationFor(String languageCode) => switch (languageCode) {
        'ja' => i18n?.jaJp?.name,
        'en' => i18n?.enUs?.name,
        'zh' => i18n?.zhCn?.name,
        // 対応していない言語は英語を優先する（無ければ下のフォールバック）。
        _ => i18n?.enUs?.name,
      };
}
