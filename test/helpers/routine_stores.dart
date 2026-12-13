// test/helpers/routine_stores.dart
//
// Хранилища рутин и потока на SharedPreferences (в тестах — в памяти).

import 'package:flutter_test_logger/core/storage/json_list_store.dart';
import 'package:flutter_test_logger/features/flow/data/flow_store.dart';
import 'package:flutter_test_logger/features/flow/models/flow_item.dart';
import 'package:flutter_test_logger/features/history/data/action_log_store.dart';
import 'package:flutter_test_logger/features/quests/data/quests_store.dart';
import 'package:flutter_test_logger/features/routines/data/routines_store.dart';
import 'package:flutter_test_logger/features/routines/models/routine.dart';

RoutinesStore prefsRoutinesStore({ActionLogStore? history}) => RoutinesStore(
  history: history,
  folderStorage: JsonListStore<RoutineFolder>(
    key: 'test_routine_folders',
    fromJson: RoutineFolder.fromJson,
    toJson: (f) => f.toJson(),
  ),
  routineStorage: JsonListStore<Routine>(
    key: 'test_routines',
    fromJson: Routine.fromJson,
    toJson: (r) => r.toJson(),
  ),
  complexStorage: JsonListStore<RoutineComplex>(
    key: 'test_routine_complexes',
    fromJson: RoutineComplex.fromJson,
    toJson: (c) => c.toJson(),
  ),
);

FlowStore prefsFlowStore({ActionLogStore? history, QuestsStore? quests}) =>
    FlowStore(
      history: history,
      quests: quests,
      storage: JsonListStore<FlowItem>(
        key: 'test_flow',
        fromJson: FlowItem.fromJson,
        toJson: (i) => i.toJson(),
      ),
    );
