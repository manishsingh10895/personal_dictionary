import '../domain/dictionary_entry.dart';
import 'dictionary_database.dart';

class DictionaryLocalDataSource {
  DictionaryLocalDataSource(this._database);

  final DictionaryDatabase _database;

  Future<List<DictionaryEntry>> listEntries() async {
    final db = await _database.database;
    final rows = await db.query(
      'dictionary_entries',
      orderBy: 'updated_at DESC',
    );

    return rows.map(DictionaryEntry.fromMap).toList(growable: false);
  }

  Future<List<DictionaryEntry>> listStudyEntries({required int limit}) async {
    final db = await _database.database;
    final rows = await db.query(
      'dictionary_entries',
      orderBy: 'RANDOM()',
      limit: limit,
    );

    return rows.map(DictionaryEntry.fromMap).toList(growable: false);
  }

  Future<DictionaryEntry?> getEntryById(int id) async {
    final db = await _database.database;
    final rows = await db.query(
      'dictionary_entries',
      where: 'id = ?',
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
      'dictionary_entries',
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
    final id = await db.insert('dictionary_entries', entry.toMap());
    return entry.copyWith(id: id);
  }

  Future<DictionaryEntry> updateEntry(DictionaryEntry entry) async {
    final db = await _database.database;
    await db.update(
      'dictionary_entries',
      entry.toMap(),
      where: 'id = ?',
      whereArgs: [entry.id],
    );
    return entry;
  }

  Future<DictionaryEntry> setFavorite(int id, bool isFavorite) async {
    final db = await _database.database;
    await db.update(
      'dictionary_entries',
      {'is_favorite': isFavorite ? 1 : 0},
      where: 'id = ?',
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
    await db.delete('dictionary_entries', where: 'id = ?', whereArgs: [id]);
  }
}
