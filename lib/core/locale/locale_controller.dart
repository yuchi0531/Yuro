import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// アプリの言語設定（システム追従 / 日本語 / 英語）。
enum AppLocale { system, ja, en }

/// 言語設定を [SharedPreferences] に永続化するコントローラ。
/// [ThemeController] と同パターン。
class LocaleController extends ChangeNotifier {
  static const String _localeKey = 'app_locale';
  final SharedPreferences _prefs;

  LocaleController(this._prefs) {
    final saved = _prefs.getString(_localeKey);
    if (saved != null) {
      _appLocale = AppLocale.values.firstWhere(
        (mode) => mode.name == saved,
        orElse: () => AppLocale.system,
      );
    }
  }

  AppLocale _appLocale = AppLocale.system;

  AppLocale get appLocale => _appLocale;

  /// system の場合は null（システム追従）を返す。
  Locale? get locale {
    switch (_appLocale) {
      case AppLocale.system:
        return null;
      case AppLocale.ja:
        return const Locale('ja');
      case AppLocale.en:
        return const Locale('en');
    }
  }

  Future<void> setAppLocale(AppLocale mode) async {
    if (_appLocale == mode) return;
    _appLocale = mode;
    notifyListeners();
    await _prefs.setString(_localeKey, mode.name);
  }
}
