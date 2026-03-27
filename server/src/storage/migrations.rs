use rusqlite::Connection;

/// Initializes the database schema by creating necessary tables and
/// indexes if they do not already exist.
pub fn run(connection: &Connection) -> rusqlite::Result<()> {
    connection.execute_batch(
        r#"
        CREATE TABLE IF NOT EXISTS sync_entries (
            entry_uuid TEXT PRIMARY KEY,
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
        );

        CREATE INDEX IF NOT EXISTS idx_sync_entries_normalized_word
        ON sync_entries (normalized_word);

        CREATE INDEX IF NOT EXISTS idx_sync_entries_updated_at
        ON sync_entries (updated_at);
        "#,
    )?;

    Ok(())
}
