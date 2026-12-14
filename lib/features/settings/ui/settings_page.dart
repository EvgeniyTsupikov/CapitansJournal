// lib/features/settings/ui/settings_page.dart
//
// Экран настроек: тема, язык, вкладки, клавиатура и виджет, анимации,
// статистика, безопасность (ПИН-код), экспорт, «О приложении», раздел
// «Для разработчиков».

import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/developers/ui/debug_log_page.dart';
import 'package:flutter_test_logger/features/archive/data/archive_counters.dart';
import 'package:flutter_test_logger/features/export/ui/export_page.dart';
import 'package:flutter_test_logger/features/home_widget/data/home_widget_launch.dart';
import 'package:flutter_test_logger/features/notes/data/notes_controller.dart';
import 'package:flutter_test_logger/features/notes/ui/launch_keyboard.dart';
import 'package:flutter_test_logger/features/places/data/place_route.dart';
import 'package:flutter_test_logger/features/places/data/places_repository.dart';
import 'package:flutter_test_logger/features/security/ui/security_settings_page.dart';
import 'package:flutter_test_logger/features/settings/data/notes_statistics.dart';
import 'package:flutter_test_logger/features/settings/data/ui_preferences.dart';
import 'package:flutter_test_logger/features/settings/ui/about_app_dialog.dart';
import 'package:flutter_test_logger/features/settings/ui/archive_counters_page.dart';
import 'package:flutter_test_logger/features/onboarding/ui/guide_page.dart';
import 'package:flutter_test_logger/features/settings/ui/tab_order_page.dart';
import 'package:flutter_test_logger/features/system_log/ui/system_log_page.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

class SettingsPage extends StatefulWidget {
  final bool isDarkTheme;
  final void Function(bool isDark) onThemeChanged;
  final void Function(Locale locale)? onLanguageChanged;
  final Locale? currentLocale;

  /// Записи — для «Импорта текстом» в «Импорт и экспорт».
  final NotesController? notes;

  const SettingsPage({
    super.key,
    required this.isDarkTheme,
    required this.onThemeChanged,
    this.onLanguageChanged,
    this.currentLocale,
    this.notes,
  });

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late bool _isDarkTheme;
  String _appVersion = '';
  int _totalNotes = 0;
  int _totalDays = 0;
  bool _animationsEnabled = true;
  bool _keyboardOnLaunch = false;
  bool _rememberPosition = false;
  bool _showVersionInTitle = true;
  ArchiveCounterSettings _archiveCounters = ArchiveCounterSettings();
  RouteFormat _routeFormat = RouteFormat.byCountry;

  @override
  void initState() {
    super.initState();
    _isDarkTheme = widget.isDarkTheme;
    _loadStatistics();
    _loadAnimationsSetting();
    _loadKeyboardOnLaunch();
    _loadRememberPosition();
    _loadShowVersionInTitle();
    _loadArchiveCounters();
    _loadRouteFormat();
    _loadAppVersion();
  }

  Future<void> _loadAppVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (!mounted) return;
      setState(() => _appVersion = info.version);
    } catch (_) {
      // Version is informational only; keep the label without a number.
    }
  }

  Future<void> _loadAnimationsSetting() async {
    final enabled = await loadAnimationsEnabled();
    setState(() => _animationsEnabled = enabled);
  }

  /// Системное окно «Добавить виджет?»; если не поддерживается —
  /// подсказка, как добавить виджет вручную.
  Future<void> _addHomeWidget(AppLocalizations l10n) async {
    final messenger = ScaffoldMessenger.of(context);
    if (await requestPinNoteWidget()) return;
    messenger.showSnackBar(SnackBar(content: Text(l10n.addWidgetManual)));
  }

  Future<void> _loadKeyboardOnLaunch() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _keyboardOnLaunch = prefs.getBool(keyboardOnLaunchKey) ?? false;
    });
  }

  Future<void> _saveKeyboardOnLaunch(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(keyboardOnLaunchKey, value);
  }

  Future<void> _loadRememberPosition() async {
    final value = await loadRememberPosition();
    if (!mounted) return;
    setState(() => _rememberPosition = value);
  }

  Future<void> _loadShowVersionInTitle() async {
    final value = await loadShowVersionInTitle();
    if (!mounted) return;
    setState(() => _showVersionInTitle = value);
  }

  Future<void> _loadArchiveCounters() async {
    final value = await ArchiveCounterSettings.load();
    if (!mounted) return;
    setState(() => _archiveCounters = value);
  }

  Future<void> _loadRouteFormat() async {
    final format = await loadRouteFormat();
    if (!mounted) return;
    setState(() => _routeFormat = format);
  }

  String _routeFormatExample(AppLocalizations l10n, RouteFormat format) =>
      switch (format) {
        RouteFormat.byCountry => l10n.routeFormatByCountry,
        RouteFormat.withCountry => l10n.routeFormatWithCountry,
        RouteFormat.citiesOnly => l10n.routeFormatCitiesOnly,
      };

  /// Выбор формата поездки: пример каждого формата, текущий отмечен.
  Future<void> _pickRouteFormat(AppLocalizations l10n) async {
    final selected = await showDialog<RouteFormat>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text(l10n.routeFormat),
        children: [
          for (final format in RouteFormat.values)
            ListTile(
              key: ValueKey('route_format_${format.name}'),
              leading: Icon(
                format == _routeFormat
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
              ),
              title: Text(_routeFormatExample(l10n, format)),
              onTap: () => Navigator.pop(dialogContext, format),
            ),
        ],
      ),
    );
    if (selected == null || !mounted) return;
    setState(() => _routeFormat = selected);
    await saveRouteFormat(selected);
  }

  Future<void> _loadStatistics() async {
    final stats = await NotesStatistics.load();
    if (!mounted) return;
    setState(() {
      _totalNotes = stats.notes;
      _totalDays = stats.days;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currentLang = widget.currentLocale?.languageCode ?? 'ru';

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settings),
      ),
      body: ListView(
        children: [
          // ─────────────────────────────────────────────
          // Внешний вид
          // ─────────────────────────────────────────────
          _SectionHeader(l10n.appearance),
          SwitchListTile(
            title: Text(l10n.darkTheme),
            subtitle: Text(l10n.darkThemeSubtitle),
            value: _isDarkTheme,
            onChanged: (value) {
              setState(() {
                _isDarkTheme = value;
              });
              widget.onThemeChanged(value);
            },
            secondary: Icon(
              _isDarkTheme ? Icons.dark_mode : Icons.light_mode,
            ),
          ),
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(l10n.language),
            subtitle: Text(l10n.languageSubtitle),
            trailing: DropdownButton<String>(
              value: currentLang,
              items: [
                DropdownMenuItem(value: 'ru', child: Text(l10n.russian)),
                DropdownMenuItem(value: 'en', child: Text(l10n.english)),
                DropdownMenuItem(value: 'uk', child: Text(l10n.ukrainian)),
                DropdownMenuItem(value: 'de', child: Text(l10n.german)),
              ],
              onChanged: (String? newLang) {
                if (newLang != null && widget.onLanguageChanged != null) {
                  widget.onLanguageChanged!(Locale(newLang));
                  setState(() {
                    _loadStatistics();
                  });
                }
              },
            ),
          ),

          const Divider(),

          // ─────────────────────────────────────────────
          // UI
          // ─────────────────────────────────────────────
          _SectionHeader(l10n.ui),
          SwitchListTile(
            key: const Key('show_version_switch'),
            title: Text(l10n.showVersionInTitle),
            subtitle: Text(l10n.showVersionInTitleSubtitle),
            value: _showVersionInTitle,
            onChanged: (value) {
              setState(() => _showVersionInTitle = value);
              saveShowVersionInTitle(value);
            },
            secondary: const Icon(Icons.new_releases_outlined),
          ),
          SwitchListTile(
            key: const Key('animations_switch'),
            title: Text(l10n.enableAnimations),
            subtitle: Text(l10n.animationsSubtitle),
            value: _animationsEnabled,
            onChanged: (value) {
              setState(() {
                _animationsEnabled = value;
              });
              saveAnimationsEnabled(value);
            },
            secondary: Icon(
              _animationsEnabled ? Icons.animation : Icons.animation_outlined,
            ),
          ),
          ListTile(
            leading: const Icon(Icons.tab),
            title: Text(l10n.tabOrder),
            subtitle: Text(l10n.tabOrderSubtitle),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const TabOrderSettingsPage(),
                ),
              );
            },
          ),
          ListTile(
            key: const Key('archive_counters_tile'),
            leading: const Icon(Icons.format_list_numbered),
            title: Text(l10n.archiveCounters),
            subtitle: Text(archiveCountersSummary(l10n, _archiveCounters)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ArchiveCountersPage(),
                ),
              );
              _loadArchiveCounters();
            },
          ),
          ListTile(
            key: const Key('guide_tile'),
            leading: const Icon(Icons.help_outline),
            title: Text(l10n.guideTitle),
            subtitle: Text(l10n.guideSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const GuidePage()),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(
              l10n.onLaunch,
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
          SwitchListTile(
            title: Text(l10n.keyboardOnLaunch),
            subtitle: Text(l10n.keyboardOnLaunchSubtitle),
            value: _keyboardOnLaunch,
            onChanged: (value) {
              setState(() => _keyboardOnLaunch = value);
              _saveKeyboardOnLaunch(value);
            },
            secondary: const Icon(Icons.keyboard),
          ),
          SwitchListTile(
            title: Text(l10n.rememberPosition),
            subtitle: Text(l10n.rememberPositionSubtitle),
            value: _rememberPosition,
            onChanged: (value) {
              setState(() => _rememberPosition = value);
              saveRememberPosition(value);
            },
            secondary: const Icon(Icons.bookmark_border),
          ),
          if (Platform.isAndroid)
            ListTile(
              leading: const Icon(Icons.widgets_outlined),
              title: Text(l10n.addWidget),
              subtitle: Text(l10n.addWidgetSubtitle),
              onTap: () => _addHomeWidget(l10n),
            ),

          const Divider(),

          // ─────────────────────────────────────────────
          // Локации
          // ─────────────────────────────────────────────
          _SectionHeader(l10n.placesSettings),
          ListTile(
            leading: const Icon(Icons.route),
            title: Text(l10n.routeFormat),
            subtitle: Text(
              '${l10n.routeFormatSubtitle}\n'
              '${_routeFormatExample(l10n, _routeFormat)}',
            ),
            isThreeLine: true,
            onTap: () => _pickRouteFormat(l10n),
          ),

          const Divider(),

          // ─────────────────────────────────────────────
          // Статистика
          // ─────────────────────────────────────────────
          _SectionHeader(l10n.statistics),
          ListTile(
            leading: const Icon(Icons.note),
            title: Text(l10n.totalNotes),
            trailing: Text(
              '$_totalNotes',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.calendar_today),
            title: Text(l10n.daysWithNotes),
            trailing: Text(
              '$_totalDays',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const Divider(),

          // ─────────────────────────────────────────────
          // Безопасность
          // ─────────────────────────────────────────────
          _SectionHeader(l10n.security),
          ListTile(
            key: const Key('security_tile'),
            leading: const Icon(Icons.lock_outline),
            title: Text(l10n.appLock),
            subtitle: Text(l10n.securitySubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const SecuritySettingsPage(),
              ),
            ),
          ),

          const Divider(),

          // ─────────────────────────────────────────────
          // Данные
          // ─────────────────────────────────────────────
          _SectionHeader(l10n.data),
          ListTile(
            leading: const Icon(Icons.import_export),
            title: Text(l10n.exportMenu),
            subtitle: Text(l10n.exportMenuSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ExportPage(notes: widget.notes),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(l10n.aboutApp),
            subtitle: Text(
              _appVersion.isEmpty
                  ? l10n.version
                  : '${l10n.version} $_appVersion',
            ),
            onTap: () => showAboutAppDialog(context, appVersion: _appVersion),
          ),
          const Divider(),

          // ─────────────────────────────────────────────
          // Для разработчиков (раскрывается по нажатию)
          // ─────────────────────────────────────────────
          ExpansionTile(
            key: const Key('developers_section'),
            leading: const Icon(Icons.developer_mode),
            title: Text(l10n.developers),
            subtitle: Text(l10n.developersSubtitle),
            shape: const Border(),
            collapsedShape: const Border(),
            children: [
              ListTile(
                contentPadding: const EdgeInsets.only(left: 32, right: 16),
                leading: const Icon(Icons.bug_report_outlined),
                title: Text(l10n.debugLog),
                subtitle: Text(l10n.debugLogSubtitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const DebugLogPage()),
                ),
              ),
              ListTile(
                key: const Key('system_log_tile'),
                contentPadding: const EdgeInsets.only(left: 32, right: 16),
                leading: const Icon(Icons.receipt_long_outlined),
                title: Text(l10n.systemLog),
                subtitle: Text(l10n.systemLogSubtitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SystemLogPage()),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Серый заголовок раздела настроек.
class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.grey,
        ),
      ),
    );
  }
}
