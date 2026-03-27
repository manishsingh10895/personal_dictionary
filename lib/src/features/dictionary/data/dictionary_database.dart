import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

class DictionaryDatabase {
  static const String tableName = 'dictionary_entries';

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
      version: 3,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE dictionary_entries (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            entry_uuid TEXT NOT NULL,
            word TEXT NOT NULL,
            normalized_word TEXT NOT NULL,
            is_favorite INTEGER NOT NULL DEFAULT 0,
            definition TEXT NOT NULL,
            example TEXT,
            phonetic TEXT,
            source TEXT NOT NULL,
            raw_payload TEXT NOT NULL,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL,
            deleted_at TEXT,
            synced_at TEXT
          )
        ''');
        await db.execute('''
          CREATE UNIQUE INDEX idx_dictionary_entries_normalized_word
          ON dictionary_entries (normalized_word)
        ''');
        await db.execute('''
          CREATE UNIQUE INDEX idx_dictionary_entries_entry_uuid
          ON dictionary_entries (entry_uuid)
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''
            ALTER TABLE dictionary_entries
            ADD COLUMN is_favorite INTEGER NOT NULL DEFAULT 0
          ''');
        }
        if (oldVersion < 3) {
          await db.execute('''
            ALTER TABLE dictionary_entries
            ADD COLUMN entry_uuid TEXT
          ''');
          await db.execute('''
            ALTER TABLE dictionary_entries
            ADD COLUMN deleted_at TEXT
          ''');
          await db.execute('''
            ALTER TABLE dictionary_entries
            ADD COLUMN synced_at TEXT
          ''');

          final rows = await db.query(
            tableName,
            columns: ['id'],
            where: 'entry_uuid IS NULL',
          );
          const uuid = Uuid();
          final batch = db.batch();
          for (final row in rows) {
            batch.update(
              tableName,
              {'entry_uuid': uuid.v4()},
              where: 'id = ?',
              whereArgs: [row['id']],
            );
          }
          await batch.commit(noResult: true);
          await db.execute('''
            CREATE UNIQUE INDEX IF NOT EXISTS idx_dictionary_entries_entry_uuid
            ON dictionary_entries (entry_uuid)
          ''');
        }
      },
    );
  }
}
