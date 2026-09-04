import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:asmrapp/core/theme/theme_controller.dart';
import 'package:asmrapp/core/locale/locale_controller.dart';
import 'package:asmrapp/core/platform/wakelock_controller.dart';
import 'package:asmrapp/core/filter/blocklist_repository.dart';
import 'package:asmrapp/core/backup/backup_service.dart';
import 'package:asmrapp/screens/settings/cache_manager_screen.dart';
import 'package:asmrapp/screens/stats_screen.dart';
import 'package:asmrapp/l10n/app_localizations.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _keywordController;
  List<String> _blocklist = [];
  bool _backupBusy = false;

  /// プリセットのテーマカラー（色 → 表示名キー）
  static const List<(Color, String)> _presetColors = [
    (Color(0xFF6750A4), 'colorPurple'),
    (Color(0xFF2196F3), 'colorBlue'),
    (Color(0xFF009688), 'colorTeal'),
    (Color(0xFF4CAF50), 'colorGreen'),
    (Color(0xFFFF9800), 'colorOrange'),
    (Color(0xFFF44336), 'colorRed'),
    (Color(0xFFE91E63), 'colorPink'),
    (Color(0xFF212121), 'colorBlack'),
  ];

  @override
  void initState() {
    super.initState();
    _keywordController = TextEditingController();
    _loadBlocklist();
  }

  Future<void> _loadBlocklist() async {
    final blocklist = await GetIt.I<BlocklistRepository>().load();
    if (mounted) {
      setState(() => _blocklist = blocklist);
    }
  }

  Future<void> _addKeyword() async {
    final keyword = _keywordController.text.trim();
    if (keyword.isEmpty) return;
    await GetIt.I<BlocklistRepository>().add(keyword);
    _keywordController.clear();
    await _loadBlocklist();
  }

  Future<void> _removeKeyword(String keyword) async {
    await GetIt.I<BlocklistRepository>().remove(keyword);
    await _loadBlocklist();
  }

  @override
  void dispose() {
    _keywordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settings),
      ),
      body: ListView(
        children: [
          Consumer<ThemeController>(
            builder: (context, themeController, _) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ListTile(
                    leading: const Icon(Icons.palette),
                    title: Text(l10n.theme),
                    subtitle: Text(_getThemeText(themeController.themeMode, l10n)),
                    onTap: () => themeController.toggleThemeMode(),
                  ),
                  SwitchListTile(
                    secondary: const Icon(Icons.auto_awesome),
                    title: Text(l10n.dynamicColor),
                    subtitle: Text(l10n.matchWallpaper),
                    value: themeController.useDynamicColor,
                    onChanged: (value) =>
                        themeController.setUseDynamicColor(value),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                    child: Text(
                      l10n.themeColor,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        for (final entry in _presetColors)
                          _ColorSwatchButton(
                            color: entry.$1,
                            label: entry.$2,
                            selected:
                                !themeController.useDynamicColor &&
                                themeController.seedColor == entry.$1,
                            onTap: () async {
                              // 手動シード指定時はダイナミックカラーを
                              // 無効化して選択色を反映する
                              await themeController.setSeedColor(entry.$1);
                              await themeController
                                  .setUseDynamicColor(false);
                            },
                          ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
          const Divider(),
          Consumer<LocaleController>(
            builder: (context, localeController, _) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ListTile(
                    leading: const Icon(Icons.language),
                    title: Text(l10n.locale_language),
                    subtitle: Text(
                      _getLocaleText(localeController.appLocale, l10n),
                    ),
                  ),
                  RadioGroup<AppLocale>(
                    groupValue: localeController.appLocale,
                    onChanged: (value) {
                      if (value != null) {
                        localeController.setAppLocale(value);
                      }
                    },
                    child: Column(
                      children: [
                        RadioListTile<AppLocale>(
                          title: Text(l10n.locale_system),
                          value: AppLocale.system,
                        ),
                        RadioListTile<AppLocale>(
                          title: Text(l10n.locale_japanese),
                          value: AppLocale.ja,
                        ),
                        RadioListTile<AppLocale>(
                          title: Text(l10n.locale_english),
                          value: AppLocale.en,
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
          const Divider(),
          ListenableBuilder(
            listenable: GetIt.I<WakeLockController>(),
            builder: (context, _) {
              final controller = GetIt.I<WakeLockController>();
              return SwitchListTile(
                secondary: const Icon(Icons.brightness_medium),
                title: Text(l10n.screenAlwaysOn),
                value: controller.enabled,
                onChanged: (_) => controller.toggle(),
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.storage),
            title: Text(l10n.cacheManager),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CacheManagerScreen(),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.bar_chart),
            title: Text(l10n.stats_title),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const StatsScreen(),
                ),
              );
            },
          ),
          const Divider(),
          _buildBlocklistSection(),
          const Divider(),
          _buildBackupSection(),
        ],
      ),
    );
  }

  Widget _buildBlocklistSection() {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.block),
              const SizedBox(width: 8),
              Text(
                l10n.ngFilter,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            l10n.ngFilterDescription,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _keywordController,
                  decoration: InputDecoration(
                    hintText: l10n.enterKeyword,
                    isDense: true,
                    border: const OutlineInputBorder(),
                  ),
                  onSubmitted: (_) => _addKeyword(),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: _addKeyword,
                child: Text(l10n.add),
              ),
            ],
          ),
          if (_blocklist.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(l10n.noBlocklistKeywords),
            )
          else
            ..._blocklist.map((keyword) {
              return ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(keyword),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _removeKeyword(keyword),
                ),
              );
            }),
        ],
      ),
    );
  }

  Future<void> _exportBackup() async {
    if (_backupBusy) return;
    setState(() => _backupBusy = true);
    try {
      final prefs = GetIt.I<SharedPreferences>();
      final json = BackupService.exportToJson(prefs);
      await BackupService.saveToFile(json);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).backupExportDone,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).backupExportFailed('$e'),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _backupBusy = false);
    }
  }

  Future<void> _importFromFile() async {
    if (_backupBusy) return;
    setState(() => _backupBusy = true);
    try {
      final json = await BackupService.loadFromFile();
      if (!mounted) return;
      if (json == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).backupFileNotFound),
          ),
        );
        return;
      }
      await _restoreBackupJson(json);
    } finally {
      if (mounted) setState(() => _backupBusy = false);
    }
  }

  Future<void> _importFromClipboard() async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController();
    final pasted = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.backupClipboardTitle),
        content: TextField(
          controller: controller,
          maxLines: 8,
          decoration: InputDecoration(hintText: l10n.backupClipboardHint),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: Text(l10n.confirm),
          ),
        ],
      ),
    );
    controller.dispose();
    if (pasted == null || pasted.isEmpty) return;
    if (_backupBusy) return;
    setState(() => _backupBusy = true);
    try {
      await _restoreBackupJson(pasted);
    } finally {
      if (mounted) setState(() => _backupBusy = false);
    }
  }

  /// JSON を各 repository のキーに復元し、再起動不要で反映する。
  Future<void> _restoreBackupJson(String json) async {
    try {
      final prefs = GetIt.I<SharedPreferences>();
      await BackupService.importFromJson(prefs, json);
      await _applyBackupToControllers();
      await _loadBlocklist();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).backupImportDone),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).backupImportFailed('$e'),
          ),
        ),
      );
    }
  }

  /// 復元した SharedPreferences 値をコントローラに反映する（再起動不要）。
  Future<void> _applyBackupToControllers() async {
    final prefs = GetIt.I<SharedPreferences>();

    final themeController = GetIt.I<ThemeController>();
    final rawMode = prefs.getString(BackupService.keyThemeMode);
    if (rawMode != null) {
      for (final mode in ThemeMode.values) {
        if (mode.toString() == rawMode) {
          await themeController.setThemeMode(mode);
          break;
        }
      }
    }
    final useDynamicColor = prefs.getBool(BackupService.keyUseDynamicColor);
    if (useDynamicColor != null) {
      await themeController.setUseDynamicColor(useDynamicColor);
    }
    final seedColor = prefs.getInt(BackupService.keySeedColor);
    if (seedColor != null) {
      await themeController.setSeedColor(Color(seedColor));
    }

    final localeController = GetIt.I<LocaleController>();
    final rawLocale = prefs.getString(BackupService.keyAppLocale);
    if (rawLocale != null) {
      for (final locale in AppLocale.values) {
        if (locale.name == rawLocale) {
          await localeController.setAppLocale(locale);
          break;
        }
      }
    }

    final wakeLockController = GetIt.I<WakeLockController>();
    final wakeLock = prefs.getBool(BackupService.keyWakeLock);
    if (wakeLock != null && wakeLockController.enabled != wakeLock) {
      await wakeLockController.toggle();
    }
  }

  Widget _buildBackupSection() {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.backup_outlined),
              const SizedBox(width: 8),
              Text(
                l10n.backupTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            l10n.backupDescription,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          if (_backupBusy)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: CircularProgressIndicator(),
              ),
            )
          else ...[
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.upload_outlined),
              title: Text(l10n.backupExport),
              onTap: _exportBackup,
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.download_outlined),
              title: Text(l10n.backupImportFile),
              onTap: _importFromFile,
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.content_paste_outlined),
              title: Text(l10n.backupImportClipboard),
              onTap: _importFromClipboard,
            ),
          ],
        ],
      ),
    );
  }

  String _getThemeText(ThemeMode mode, AppLocalizations l10n) {
    switch (mode) {
      case ThemeMode.system:
        return l10n.themeSystem;
      case ThemeMode.light:
        return l10n.themeLight;
      case ThemeMode.dark:
        return l10n.themeDark;
    }
  }

  String _getLocaleText(AppLocale mode, AppLocalizations l10n) {
    switch (mode) {
      case AppLocale.system:
        return l10n.locale_system;
      case AppLocale.ja:
        return l10n.locale_japanese;
      case AppLocale.en:
        return l10n.locale_english;
    }
  }
}

/// 円形スイッチで表示するテーマカラー選択ボタン
class _ColorSwatchButton extends StatelessWidget {
  const _ColorSwatchButton({
    required this.color,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  String _resolveLabel(AppLocalizations l10n) {
    switch (label) {
      case 'colorPurple':
        return l10n.colorPurple;
      case 'colorBlue':
        return l10n.colorBlue;
      case 'colorTeal':
        return l10n.colorTeal;
      case 'colorGreen':
        return l10n.colorGreen;
      case 'colorOrange':
        return l10n.colorOrange;
      case 'colorRed':
        return l10n.colorRed;
      case 'colorPink':
        return l10n.colorPink;
      case 'colorBlack':
        return l10n.colorBlack;
      default:
        return label;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final resolvedLabel = _resolveLabel(l10n);
    return Tooltip(
      message: resolvedLabel,
      child: Semantics(
        button: true,
        label: l10n.themeColorSemantics(resolvedLabel),
        selected: selected,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(
                color: selected
                    ? Theme.of(context).colorScheme.onSurface
                    : Theme.of(context).colorScheme.outlineVariant,
                width: selected ? 3 : 1,
              ),
            ),
            child: selected
                ? Icon(
                    Icons.check,
                    color: ThemeData.estimateBrightnessForColor(color) ==
                            Brightness.dark
                        ? Colors.white
                        : Colors.black,
                  )
                : null,
          ),
        ),
      ),
    );
  }
}
