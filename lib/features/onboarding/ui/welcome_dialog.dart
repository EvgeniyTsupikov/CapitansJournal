// lib/features/onboarding/ui/welcome_dialog.dart
//
// Приветствие при первом запуске: описание, выбор языка и темы.
// Показывается один раз (флаг `welcome_shown`).

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/l10n/app_localizations.dart';

const String welcomeShownKey = 'welcome_shown';

/// Показывает приветствие, если оно ещё не показывалось.
Future<void> showWelcomeOnFirstLaunch(
  BuildContext context, {
  void Function(bool isDark)? onThemeChanged,
  void Function(Locale locale)? onLanguageChanged,
}) async {
  final prefs = await SharedPreferences.getInstance();
  if (prefs.getBool(welcomeShownKey) ?? false) return;
  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    // Тексты берутся из контекста диалога: язык и тема меняются сразу,
    // диалог перестраивается вместе с приложением.
    builder: (context) {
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
                    DropdownMenuItem(value: 'uk', child: Text(l10n.ukrainian)),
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
  );
  await prefs.setBool(welcomeShownKey, true);
}
