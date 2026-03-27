use crate::{
    domain::sync_entry::SyncEntry,
    utils::{parse_optional_timestamp, parse_required_timestamp},
};

pub struct SyncRepository;

impl SyncRepository {
    /// Replaces the entire `sync_entries` snapshot in a single transaction.
    ///
    /// This is used by snapshot-based sync after the server has merged the
    /// incoming client entries with the currently stored server entries.
    /// The function should:
    /// - start a transaction
    /// - delete all existing rows from `sync_entries`
    /// - insert every provided `SyncEntry`
    /// - commit only if the full replacement succeeds
    ///
    /// If any delete or insert fails, the transaction should roll back and
    /// leave the previously stored snapshot untouched.
    pub fn replace_all(
        connection: &mut rusqlite::Connection,
        entries: &[SyncEntry],
    ) -> Result<(), rusqlite::Error> {
        let tx = connection.transaction()?;

        tx.execute("DELETE FROM sync_entries", [])?;

        let insert_stmt = r#"
            INSERT INTO sync_entries (
                entry_uuid,
                word,
                normalized_word,
                is_favorite,
                definition,
                example,
                phonetic,
                source,
                raw_payload,
                created_at,
                updated_at,
                deleted_at,
                synced_at
            ) VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8, ?9, ?10, ?11, ?12, ?13)
        "#;

        for entry in entries {
            tx.execute(
                insert_stmt,
                (
                    &entry.entry_uuid,
                    &entry.word,
                    &entry.normalized_word,
                    if entry.is_favorite { 1 } else { 0 },
                    &entry.definition,
                    &entry.example,
                    &entry.phonetic,
                    &entry.source,
                    &entry.raw_payload,
                    entry.created_at.to_rfc3339(),
                    entry.updated_at.to_rfc3339(),
                    entry.deleted_at.map(|dt| dt.to_rfc3339()),
                    entry.synced_at.map(|dt| dt.to_rfc3339()),
                ),
            )?;
        }

        tx.commit()
    }

    pub fn load_all(connection: &rusqlite::Connection) -> Result<Vec<SyncEntry>, rusqlite::Error> {
        let mut stmt = connection.prepare(
            r#"
            SELECT
                entry_uuid,
                word,
                normalized_word,
                is_favorite,
                definition,
                example,
                phonetic,
                source,
                raw_payload,
                created_at,
                updated_at,
                deleted_at,
                synced_at
            FROM sync_entries
            ORDER BY updated_at DESC
            "#,
        )?;

        let rows = stmt.query_map([], |row| {
            Ok(RawSyncEntry {
                entry_uuid: row.get(0)?,
                word: row.get(1)?,
                normalized_word: row.get(2)?,
                is_favorite: row.get::<_, i64>(3)?,
                definition: row.get(4)?,
                example: row.get(5)?,
                phonetic: row.get(6)?,
                source: row.get(7)?,
                raw_payload: row.get(8)?,
                created_at: row.get(9)?,
                updated_at: row.get(10)?,
                deleted_at: row.get(11)?,
                synced_at: row.get(12)?,
            })
        })?;

        let mut sync_entries = Vec::new();
        for row in rows {
            let raw = row?;
            sync_entries.push(SyncEntry {
                entry_uuid: raw.entry_uuid,
                word: raw.word,
                normalized_word: raw.normalized_word,
                is_favorite: raw.is_favorite == 1,
                definition: raw.definition,
                example: raw.example,
                phonetic: raw.phonetic,
                source: raw.source,
                raw_payload: raw.raw_payload,
                created_at: parse_required_timestamp(&raw.created_at)?,
                updated_at: parse_required_timestamp(&raw.updated_at)?,
                deleted_at: parse_optional_timestamp(raw.deleted_at.as_deref())?,
                synced_at: parse_optional_timestamp(raw.synced_at.as_deref())?,
            });
        }

        Ok(sync_entries)
    }
}

struct RawSyncEntry {
    entry_uuid: String,
    word: String,
    normalized_word: String,
    is_favorite: i64,
    definition: String,
    example: Option<String>,
    phonetic: Option<String>,
    source: String,
    raw_payload: String,
    created_at: String,
    updated_at: String,
    deleted_at: Option<String>,
    synced_at: Option<String>,
}
