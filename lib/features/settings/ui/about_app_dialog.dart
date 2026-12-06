// lib/features/settings/ui/about_app_dialog.dart
//
// Окно «О приложении»: описание, версия, лицензия (open source,
// GNU AGPL-3.0), ссылки на код и автора.

import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

const String _repositoryUrl =
    'https://github.com/EvgeniyTsupikov/CapitansJournal';

/// Текст лицензии GNU AGPL-3.0 на сайте GNU.
const String _licenseUrl = 'https://www.gnu.org/licenses/agpl-3.0.html';

/// Источник словаря городов для вкладки «Локации» (CC BY 4.0).
const String _geoNamesUrl = 'https://www.geonames.org/';

const String _authorName = 'Evgeniy Tsupikov';
const String _authorUrl = 'https://evgeniy-tsupikov.com/';

/// Показывает окно «О приложении». [appVersion] может быть пустой.
void showAboutAppDialog(BuildContext context, {required String appVersion}) {
  final l10n = AppLocalizations.of(context)!;
  showDialog(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.aboutDialogTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "CapitansJournal",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(l10n.aboutDialogContent),
            const SizedBox(height: 12),
            if (appVersion.isNotEmpty) Text('${l10n.version} $appVersion'),
            const SizedBox(height: 4),
            _Link(text: l10n.sourceCode, url: _repositoryUrl),
            _Link(
              key: const Key('about_license'),
              text: l10n.aboutLicense,
              url: _licenseUrl,
            ),
            const Divider(height: 24),
            const Text(
              'Created by $_authorName',
              style: TextStyle(color: Colors.grey),
            ),
            const _Link(text: _authorUrl, url: _authorUrl),
            const SizedBox(height: 12),
            _Link(text: l10n.placesDataCredit, url: _geoNamesUrl),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(l10n.close),
        ),
      ],
    ),
  );
}

/// Подчёркнутая ссылка; открывается во внешнем браузере.
/// Если открыть не удалось — адрес показывается внизу экрана.
class _Link extends StatelessWidget {
  const _Link({super.key, required this.text, required this.url});

  final String text;
  final String url;

  Future<void> _open(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final opened = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!opened) {
      messenger.showSnackBar(SnackBar(content: Text(url)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _open(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Text(
          text,
          style: TextStyle(
            color: Theme.of(context).colorScheme.primary,
            decoration: TextDecoration.underline,
          ),
        ),
      ),
    );
  }
}
