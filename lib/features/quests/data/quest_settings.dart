// lib/features/quests/data/quest_settings.dart
//
// Настройки вкладки «Квесты» (кнопка внизу слева): показывать ли
// выполненные и ставить ли их в конец, порядок квестов, показывать ли
// номер «Q-12» и теги, приоритет нового квеста. Хранятся в
// SharedPreferences одной JSON-строкой (`quest_settings`) и входят
// в полную копию как настройки.

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/quests/models/quest.dart';

/// Порядок квестов в папке.
enum QuestOrder {
  /// Как добавляли: старые сверху.
  added,

  /// Сначала новые.
  newest,

  /// Сначала высокий приоритет, внутри — как добавляли.
  priority,

  /// Ближайший срок сверху, квесты без срока — после.
  due,
}

class QuestSettings extends ChangeNotifier {
  QuestSettings();

  static const String prefsKey = 'quest_settings';

  bool showCompleted = true;
  bool completedLast = false;
  QuestOrder order = QuestOrder.added;
  bool showNumber = true;
  bool showTags = true;

  /// Шифровать новые фото ключом из Keystore. Уже сохранённые не меняются.
  bool encryptPhotos = true;
  QuestPriority defaultPriority = QuestPriority.medium;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(prefsKey);
    if (raw != null) {
      try {
        applyJson(jsonDecode(raw) as Map<String, dynamic>);
      } on Object {
        // Испорченная строка — остаются настройки по умолчанию.
      }
    }
    notifyListeners();
  }

  /// Применяет настройки из JSON (то, что лежит в `quest_settings`).
  void applyJson(Map<String, dynamic> json) {
    showCompleted = json['showCompleted'] as bool? ?? showCompleted;
    completedLast = json['completedLast'] as bool? ?? completedLast;
    order = QuestOrder.values.asNameMap()[json['order']] ?? order;
    showNumber = json['showNumber'] as bool? ?? showNumber;
    showTags = json['showTags'] as bool? ?? showTags;
    encryptPhotos = json['encryptPhotos'] as bool? ?? encryptPhotos;
    defaultPriority =
        QuestPriority.values.asNameMap()[json['defaultPriority']] ??
            defaultPriority;
  }

  Map<String, Object> toJson() => {
        'showCompleted': showCompleted,
        'completedLast': completedLast,
        'order': order.name,
        'showNumber': showNumber,
        'showTags': showTags,
        'encryptPhotos': encryptPhotos,
        'defaultPriority': defaultPriority.name,
      };

  /// Меняет настройки и сохраняет.
  Future<void> update(void Function(QuestSettings s) change) async {
    change(this);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(prefsKey, jsonEncode(toJson()));
  }

  /// Квесты папки так, как их показывать: без выполненных (если они
  /// скрыты), в выбранном порядке, выполненные — в конце (если выбрано).
  List<Quest> arrange(List<Quest> quests) {
    final indexed = [
      for (var i = 0; i < quests.length; i++)
        if (showCompleted || !quests[i].isCompleted) (i, quests[i]),
    ];
    int rank(QuestPriority p) => switch (p) {
          QuestPriority.high => 0,
          QuestPriority.medium => 1,
          QuestPriority.low => 2,
        };
    indexed.sort((a, b) {
      if (completedLast && a.$2.isCompleted != b.$2.isCompleted) {
        return a.$2.isCompleted ? 1 : -1;
      }
      final byOrder = switch (order) {
        QuestOrder.added => 0,
        QuestOrder.newest => b.$1.compareTo(a.$1),
        QuestOrder.priority =>
          rank(a.$2.priority).compareTo(rank(b.$2.priority)),
        QuestOrder.due => _compareDue(a.$2.dueDate, b.$2.dueDate),
      };
      return byOrder != 0 ? byOrder : a.$1.compareTo(b.$1);
    });
    return [for (final (_, q) in indexed) q];
  }

  static int _compareDue(DateTime? a, DateTime? b) {
    if (a == null || b == null) {
      return a == b ? 0 : (a == null ? 1 : -1);
    }
    return a.compareTo(b);
  }
}
