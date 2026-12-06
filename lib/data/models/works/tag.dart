import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:flutter/widgets.dart';

import 'i18n.dart';

part 'tag.freezed.dart';
part 'tag.g.dart';

@freezed
class Tag with _$Tag {
  factory Tag({
    int? id,
    I18n? i18n,
    String? name,
  }) = _Tag;

  factory Tag.fromJson(Map<String, dynamic> json) => _$TagFromJson(json);
}

/// 言語設定に応じたタグ名を返す。
///
/// API は i18n に en-us / ja-jp / zh-cn を返すが、従来の表示コードは
/// zh-cn → ja-jp の固定順だったため、アプリの言語設定が反映されなかった。
extension TagLocalizedName on Tag {
  String localizedName(Locale locale) {
    final String? preferred = switch (locale.languageCode) {
      'ja' => i18n?.jaJp?.name,
      'en' => i18n?.enUs?.name,
      'zh' => i18n?.zhCn?.name,
      _ => i18n?.enUs?.name,
    };
    if (preferred != null && preferred.isNotEmpty) return preferred;
    // 設定言語の訳が無いタグは、他の訳 → 原名の順でフォールバックする。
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
}
