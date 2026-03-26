import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

class DictionaryDatabase {
  Future<Database> get database async {
    _database ??= _open();
    return _database!;
  }

  Future<Database>? _database;

  Future<Database> _open() async {
    final directory = await getDatabasesPath();
    final databasePath = path.join(directory, 'adicty.db');

    return openDatabase(
      databasePath,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE dictionary_entries (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            word TEXT NOT NULL,
            normalized_word TEXT NOT NULL,
            is_favorite INTEGER NOT NULL DEFAULT 0,
            definition TEXT NOT NULL,
            example TEXT,
            phonetic TEXT,
            source TEXT NOT NULL,
            raw_payload TEXT NOT NULL,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE UNIQUE INDEX idx_dictionary_entries_normalized_word
          ON dictionary_entries (normalized_word)
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''
            ALTER TABLE dictionary_entries
            ADD COLUMN is_favorite INTEGER NOT NULL DEFAULT 0
          ''');
        }
      },
    );
  }
}
