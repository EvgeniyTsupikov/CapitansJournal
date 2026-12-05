// lib/core/storage/data_restored.dart
//
// Сигнал «данные восстановлены из копии»: открытые экраны перечитывают
// свои списки, иначе при следующем сохранении они записали бы старый
// список поверх восстановленного.

import 'package:flutter/foundation.dart';

/// Увеличивается после каждого восстановления.
final ValueNotifier<int> dataRestored = ValueNotifier<int>(0);
