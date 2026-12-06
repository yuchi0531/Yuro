import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:asmrapp/data/models/works/en_us.dart';
import 'package:asmrapp/data/models/works/i18n.dart';
import 'package:asmrapp/data/models/works/ja_jp.dart';
import 'package:asmrapp/data/models/works/tag.dart';
import 'package:asmrapp/data/models/works/zh_cn.dart';
import 'package:asmrapp/utils/tag_localization.dart';

void main() {
  final tag = Tag(
    id: 1,
    name: 'original',
    i18n: I18n(
      enUs: EnUs(name: 'English tag'),
      jaJp: JaJp(name: '日本語タグ'),
      zhCn: ZhCn(name: '中文标签'),
    ),
  );

  test('ja locale returns ja-jp name', () {
    expect(tag.localizedName(const Locale('ja')), '日本語タグ');
  });

  test('en locale returns en-us name (previously never used)', () {
    expect(tag.localizedName(const Locale('en')), 'English tag');
  });

  test('zh locale returns zh-cn name', () {
    expect(tag.localizedName(const Locale('zh')), '中文标签');
  });

  test('missing translation falls back to another translation', () {
    final jaOnly = Tag(
      id: 2,
      name: 'original2',
      i18n: I18n(jaJp: JaJp(name: '日本語のみ')),
    );
    expect(jaOnly.localizedName(const Locale('en')), '日本語のみ');
  });

  test('no i18n falls back to original name', () {
    final plain = Tag(id: 3, name: 'plain name');
    expect(plain.localizedName(const Locale('ja')), 'plain name');
    expect(plain.localizedName(const Locale('en')), 'plain name');
  });

  test('empty translation is skipped in favor of another translation', () {
    final emptyEn = Tag(
      id: 4,
      name: 'original4',
      i18n: I18n(
        enUs: EnUs(name: ''),
        jaJp: JaJp(name: '日本語のみ'),
      ),
    );
    expect(emptyEn.localizedName(const Locale('en')), '日本語のみ');
  });

  test('empty translations fall back to original name', () {
    final emptyAll = Tag(
      id: 5,
      name: 'original5',
      i18n: I18n(
        enUs: EnUs(name: ''),
        jaJp: JaJp(name: ''),
      ),
    );
    expect(emptyAll.localizedName(const Locale('ja')), 'original5');
  });

  test('unsupported locale prefers English translation', () {
    expect(tag.localizedName(const Locale('ko')), 'English tag');
  });

  test('tag without any name returns an empty string', () {
    expect(Tag(id: 6).localizedName(const Locale('ja')), '');
  });
}
