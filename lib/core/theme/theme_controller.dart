import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeController extends ChangeNotifier {
  static const String _themeKey = 'theme_mode';
  static const String _useDynamicColorKey = 'use_dynamic_color';
  static const String _seedColorKey = 'seed_color';
  final SharedPreferences _prefs;

  ThemeController(this._prefs) {
    // 从持久化存储加载主题模式
    final savedThemeMode = _prefs.getString(_themeKey);
    if (savedThemeMode != null) {
      _themeMode = ThemeMode.values.firstWhere(
        (mode) => mode.toString() == savedThemeMode,
        orElse: () => ThemeMode.system,
      );
    }

    _useDynamicColor = _prefs.getBool(_useDynamicColorKey) ?? true;

    final savedSeedColor = _prefs.getInt(_seedColorKey);
    if (savedSeedColor != null) {
      _seedColor = Color(savedSeedColor);
    }
  }

  ThemeMode _themeMode = ThemeMode.system;
  bool _useDynamicColor = true;
  Color _seedColor = const Color(0xFF6750A4); // 既定値

  ThemeMode get themeMode => _themeMode;
  bool get useDynamicColor => _useDynamicColor;
  Color get seedColor => _seedColor;

  Future<void> setUseDynamicColor(bool value) async {
    _useDynamicColor = value;
    notifyListeners();
    await _prefs.setBool(_useDynamicColorKey, value);
  }

  Future<void> setSeedColor(Color color) async {
    _seedColor = color;
    notifyListeners();
    await _prefs.setInt(_seedColorKey, color.toARGB32());
  }

  // 切换主题模式
  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    
    _themeMode = mode;
    notifyListeners();
    
    // 保存到持久化存储
    await _prefs.setString(_themeKey, mode.toString());
  }

  // 切换到下一个主题模式
  Future<void> toggleThemeMode() async {
    const modes = ThemeMode.values;
    final currentIndex = modes.indexOf(_themeMode);
    final nextIndex = (currentIndex + 1) % modes.length;
    await setThemeMode(modes[nextIndex]);
  }
} 