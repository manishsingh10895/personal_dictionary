#[derive(Debug, Clone)]
pub struct SyncEntry {
    pub entry_uuid: String,
    pub word: String,
    pub normalized_word: String,
    pub is_favorite: bool,
    pub definition: String,
    pub example: Option<String>,
    pub phonetic: Option<String>,
    pub source: String,
    pub raw_payload: String,
    pub created_at: chrono::DateTime<chrono::Utc>,
    pub updated_at: chrono::DateTime<chrono::Utc>,
    pub deleted_at: Option<chrono::DateTime<chrono::Utc>>,
    pub synced_at: Option<chrono::DateTime<chrono::Utc>>,
}
