// lib/core/storage/records_database.dart
//
// Общая таблица `records` в базе SQLite: списки объектов по коллекциям,
// каждый объект — отдельная строка с его JSON. Так хранятся корзина,
// журнал действий, квесты, команды и шаблоны. Там же — факты о днях.
//
// Здесь только интерфейс: core не знает, где открыта база. Реализацию
// (JournalDatabase) подключает приложение через [RecordsDatabase.provider].

abstract interface class RecordsDatabase {
  /// Откуда хранилища берут базу. null или результат null — базы нет,
  /// хранилища работают со старым JSON в SharedPreferences.
  static Future<RecordsDatabase?> Function()? provider;

  /// JSON-объекты коллекции в сохранённом порядке.
  Future<List<String>> readCollection(String collection);

  /// Заменяет коллекцию целиком (одной транзакцией).
  Future<void> writeCollection(String collection, List<String> items);

  /// Имена коллекций, которые есть в базе.
  Future<List<String>> collectionNames();

  /// Факты о днях (таблица `day_facts`), от старых к новым. Каждый факт —
  /// словарь с колонками таблицы; `value` и `evidence` уже разобраны из JSON.
  Future<List<Map<String, Object?>>> readDayFacts();

  /// Добавляет факт. Факты не изменяются и не удаляются.
  Future<void> insertDayFact(Map<String, Object?> fact);

  Future<String?> getMetadata(String key);

  Future<void> setMetadata(String key, String value);
}
