import 'package:flutter/material.dart';
import 'app_colors.dart';

/// 应用主题配置
class AppTheme {
  // 禁止实例化
  const AppTheme._();

  // 亮色主题（scheme 为 null 时回退到 AppColors 固定颜色）
  static ThemeData light([ColorScheme? scheme]) => _build(
        brightness: Brightness.light,
        colorScheme: scheme ?? AppColors.lightColorScheme,
      );

  // 暗色主题（scheme 为 null 时回退到 AppColors 固定颜色）
  static ThemeData dark([ColorScheme? scheme]) => _build(
        brightness: Brightness.dark,
        colorScheme: scheme ?? AppColors.darkColorScheme,
      );

  static ThemeData _build({
    required Brightness brightness,
    required ColorScheme colorScheme,
  }) {
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,

      // Card主题
      cardTheme: const CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
      ),

      // AppBar主题
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
    );
  }
}
