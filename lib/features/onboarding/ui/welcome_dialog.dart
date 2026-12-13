// lib/features/onboarding/ui/welcome_dialog.dart
//
// Приветствие при первом запуске: описание, выбор языка, темы и показа
// версии в заголовке.
// Показывается один раз (флаг `welcome_shown`).

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/settings/data/ui_preferences.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

const String welcomeShownKey = 'welcome_shown';

/// Показывает приветствие, если оно ещё не показывалось. true — показано
/// сейчас (это первый запуск).
Future<bool> showWelcomeOnFirstLaunch(
  BuildContext context, {
  void Function(bool isDark)? onThemeChanged,
  void Function(Locale locale)? onLanguageChanged,
  void Function(bool show)? onShowVersionChanged,
}) async {
  final prefs = await SharedPreferences.getInstance();
  if (prefs.getBool(welcomeShownKey) ?? false) return false;
  var showVersion = await loadShowVersionInTitle();
  if (!context.mounted) return false;
  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    // Тексты берутся из контекста диалога: язык и тема меняются сразу,
    // диалог перестраивается вместе с приложением.
    builder: (context) => StatefulBuilder(
      builder: (context, setDialogState) {
        final l10n = AppLocalizations.of(context)!;
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final languageCode = Localizations.localeOf(context).languageCode;
        return AlertDialog(
          title: Text(l10n.welcomeTitle),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.aboutDialogContent),
                const SizedBox(height: 16),
                Text(l10n.welcomeThemeHint),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.language),
                  title: Text(l10n.language),
                  trailing: DropdownButton<String>(
                    key: const Key('welcome_language'),
                    value: languageCode,
                    underline: const SizedBox.shrink(),
                    items: [
                      DropdownMenuItem(value: 'ru', child: Text(l10n.russian)),
                      DropdownMenuItem(value: 'en', child: Text(l10n.english)),
                      DropdownMenuItem(
                        value: 'uk',
                        child: Text(l10n.ukrainian),
                      ),
                      DropdownMenuItem(value: 'de', child: Text(l10n.german)),
                    ],
                    onChanged: (code) {
                      if (code != null) onLanguageChanged?.call(Locale(code));
                    },
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.darkTheme),
                  secondary: Icon(isDark ? Icons.dark_mode : Icons.light_mode),
                  value: isDark,
                  onChanged: (value) => onThemeChanged?.call(value),
                ),
                SwitchListTile(
                  key: const Key('welcome_show_version'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.showVersionInTitle),
                  secondary: const Icon(Icons.new_releases_outlined),
                  value: showVersion,
                  onChanged: (value) {
                    setDialogState(() => showVersion = value);
                    saveShowVersionInTitle(value);
                    onShowVersionChanged?.call(value);
                  },
                ),
              ],
            ),
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.ok),
            ),
          ],
        );
      },
    ),
  );
  await prefs.setBool(welcomeShownKey, true);
  return true;
}
