// lib/features/quests/ui/quests_page.dart
//
// Вкладка «Квесты»: первый экран — папки верхнего уровня и квесты без
// папки (см. QuestFolderPage). Здесь — загрузка хранилища и перезагрузка
// после восстановления копии.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test_logger/features/history/data/action_log_store.dart';
import 'package:flutter_test_logger/core/storage/data_restored.dart';
import 'package:flutter_test_logger/features/quests/data/quest_settings.dart';
import 'package:flutter_test_logger/features/quests/data/quests_store.dart';
import 'package:flutter_test_logger/features/quests/ui/quest_folder_page.dart';

class QuestsPage extends StatefulWidget {
  /// Хранилище квестов; по умолчанию экран создаёт своё.
  final QuestsStore? store;

  /// Журнал действий для своего хранилища (когда [store] не передан).
  final ActionLogStore? history;

  const QuestsPage({super.key, this.store, this.history});

  @override
  State<QuestsPage> createState() => _QuestsPageState();
}

class _QuestsPageState extends State<QuestsPage> {
  late final QuestsStore _store =
      widget.store ?? QuestsStore(history: widget.history);
  final QuestSettings _settings = QuestSettings();

  @override
  void initState() {
    super.initState();
    // Общее хранилище приложения уже загружено на главном экране.
    if (!_store.isLoaded) _store.load();
    _settings.load();
    dataRestored.addListener(_reload);
  }

  void _reload() {
    _store.load();
    _settings.load();
  }

  @override
  void dispose() {
    dataRestored.removeListener(_reload);
    _settings.dispose();
    super.dispose();
  }

  // Без своей шапки: вкладка показывается под общей шапкой приложения.
  @override
  Widget build(BuildContext context) =>
      QuestFolderPage(store: _store, settings: _settings);
}
