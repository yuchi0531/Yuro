import 'package:flutter/material.dart';
import 'package:asmrapp/l10n/app_localizations.dart';
import 'package:asmrapp/common/constants/strings.dart';
import 'package:asmrapp/presentation/viewmodels/auth_viewmodel.dart';
import 'core/di/service_locator.dart';
import 'package:provider/provider.dart';
import 'screens/main_screen.dart';
import 'package:asmrapp/core/theme/app_theme.dart';
import 'package:asmrapp/core/theme/theme_controller.dart';
import 'package:asmrapp/core/locale/locale_controller.dart';
import 'package:dynamic_color/dynamic_color.dart';
import 'screens/search_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 初始化服务定位器
  await setupServiceLocator();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => getIt<AuthViewModel>(),
        ),
        ChangeNotifierProvider(
          create: (_) => getIt<ThemeController>(),
        ),
        ChangeNotifierProvider(
          create: (_) => getIt<LocaleController>(),
        ),
      ],
      child: Consumer2<ThemeController, LocaleController>(
        builder: (context, themeController, localeController, child) {
          return DynamicColorBuilder(
            builder: (lightDynamic, darkDynamic) {
              final useDynamic = themeController.useDynamicColor;
              ColorScheme lightScheme;
              ColorScheme darkScheme;
              if (useDynamic && lightDynamic != null && darkDynamic != null) {
                // Dynamic Color 利用可能時は壁紙ベースのスキーム
                lightScheme = lightDynamic;
                darkScheme = darkDynamic;
              } else {
                // 固定または手動シードカラー
                lightScheme = ColorScheme.fromSeed(
                  seedColor: themeController.seedColor,
                  brightness: Brightness.light,
                );
                darkScheme = ColorScheme.fromSeed(
                  seedColor: themeController.seedColor,
                  brightness: Brightness.dark,
                );
              }
              return MaterialApp(
                title: Strings.appName,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                locale: localeController.locale,
                theme: AppTheme.light(lightScheme),
                darkTheme: AppTheme.dark(darkScheme),
                themeMode: themeController.themeMode,
                home: const MainScreen(),
                routes: {
                  // '/player': (context) => const PlayerScreen(),
                  '/search': (context) {
                    final keyword =
                        ModalRoute.of(context)?.settings.arguments as String?;
                    return SearchScreen(initialKeyword: keyword);
                  },
                },
              );
            },
          );
        },
      ),
    );
  }
}
