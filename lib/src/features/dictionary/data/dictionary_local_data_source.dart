import '../domain/dictionary_entry.dart';
import 'dictionary_database.dart';

class DictionaryLocalDataSource {
  DictionaryLocalDataSource(this._database);

  final DictionaryDatabase _database;

  Future<List<DictionaryEntry>> listEntries() async {
    final db = await _database.database;
    final rows = await db.query(
      DictionaryDatabase.tableName,
      where: 'deleted_at IS NULL',
      orderBy: 'updated_at DESC',
    );

    return rows.map(DictionaryEntry.fromMap).toList(growable: false);
  }

  Future<List<DictionaryEntry>> listStudyEntries({required int limit}) async {
    final db = await _database.database;
    final rows = await db.query(
      DictionaryDatabase.tableName,
      where: 'deleted_at IS NULL',
      orderBy: 'RANDOM()',
      limit: limit,
    );

    return rows.map(DictionaryEntry.fromMap).toList(growable: false);
  }

  Future<List<DictionaryEntry>> listEntriesForSync() async {
    final db = await _database.database;
    final rows = await db.query(
      DictionaryDatabase.tableName,
      orderBy: 'updated_at DESC',
    );

    return rows.map(DictionaryEntry.fromMap).toList(growable: false);
  }

  Future<DictionaryEntry?> getEntryById(int id) async {
    final db = await _database.database;
    final rows = await db.query(
      DictionaryDatabase.tableName,
      where: 'id = ? AND deleted_at IS NULL',
      whereArgs: [id],
      limit: 1,
    );

    if (rows.isEmpty) {
      return null;
    }

    return DictionaryEntry.fromMap(rows.first);
  }

  Future<DictionaryEntry?> findByNormalizedWord(String normalizedWord) async {
    final db = await _database.database;
    final rows = await db.query(
      DictionaryDatabase.tableName,
      where: 'normalized_word = ?',
      whereArgs: [normalizedWord],
      limit: 1,
    );

    if (rows.isEmpty) {
      return null;
    }

    return DictionaryEntry.fromMap(rows.first);
  }

  Future<DictionaryEntry> insertEntry(DictionaryEntry entry) async {
    final db = await _database.database;
    final id = await db.insert(DictionaryDatabase.tableName, entry.toMap());
    return entry.copyWith(id: id);
  }

  Future<DictionaryEntry> updateEntry(DictionaryEntry entry) async {
    final db = await _database.database;
    await db.update(
      DictionaryDatabase.tableName,
      entry.toMap(),
      where: 'id = ?',
      whereArgs: [entry.id],
    );
    return entry;
  }

  Future<DictionaryEntry> setFavorite(int id, bool isFavorite) async {
    final db = await _database.database;
    await db.update(
      DictionaryDatabase.tableName,
      {
        'is_favorite': isFavorite ? 1 : 0,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
        'synced_at': null,
      },
      where: 'id = ? AND deleted_at IS NULL',
      whereArgs: [id],
    );

    final updatedEntry = await getEntryById(id);
    if (updatedEntry == null) {
      throw StateError('Entry $id was not found after favorite update.');
    }

    return updatedEntry;
  }

  Future<void> deleteEntry(int id) async {
    final db = await _database.database;
    final now = DateTime.now().toUtc().toIso8601String();
    await db.update(
      DictionaryDatabase.tableName,
      {'deleted_at': now, 'updated_at': now, 'synced_at': null},
      where: 'id = ? AND deleted_at IS NULL',
      whereArgs: [id],
    );
  }

  Future<void> replaceAllEntries(List<DictionaryEntry> entries) async {
    final db = await _database.database;
    await db.transaction((txn) async {
      await txn.delete(DictionaryDatabase.tableName);
      final batch = txn.batch();
      for (final entry in entries) {
        batch.insert(DictionaryDatabase.tableName, entry.toMap());
      }
      await batch.commit(noResult: true);
    });
  }
}
