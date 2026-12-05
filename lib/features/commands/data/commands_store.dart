// lib/features/commands/data/commands_store.dart
//
// Команды вроде #location и их значения. При первом запуске создаётся
// команда location с примерами.

import 'package:flutter/foundation.dart';

import 'package:flutter_test_logger/core/storage/db_list_store.dart';
import 'package:flutter_test_logger/core/storage/json_list_store.dart';
import 'package:flutter_test_logger/features/commands/models/command.dart';

class CommandsStore extends ChangeNotifier {
  CommandsStore({JsonListStore<Command>? storage})
      : _storage = storage ?? defaultStorage;

  static final JsonListStore<Command> defaultStorage = DbListStore(
    key: 'commands_json',
    fromJson: Command.fromJson,
    toJson: (c) => c.toJson(),
  );

  final JsonListStore<Command> _storage;
  List<Command> _commands = [];

  List<Command> get commands => _commands;

  Future<void> load() async {
    final saved = await _storage.load();
    if (saved == null) {
      _commands = defaults();
      _storage.save(_commands);
    } else {
      _commands = saved;
    }
    notifyListeners();
  }

  void replaceAll(List<Command> commands) {
    _commands = commands;
    notifyListeners();
    _storage.save(_commands);
  }

  static List<Command> defaults() => [
        Command(
          name: 'location',
          values: [
            LocationValue(
              name: 'Germany',
              children: [
                LocationValue(
                  name: 'Munich',
                  children: [
                    LocationValue(name: 'City Center'),
                    LocationValue(name: 'Airport'),
                  ],
                ),
              ],
            ),
            LocationValue(
              name: 'Ukraine',
              children: [
                LocationValue(
                  name: 'Kiev',
                  children: [
                    LocationValue(name: 'City Center'),
                  ],
                ),
              ],
            ),
          ],
        ),
      ];
}
