use chrono::{DateTime, Utc};
use serde::{Deserialize, Serialize};
use utoipa::ToSchema;

use crate::domain::sync_entry::SyncEntry;

#[derive(Debug, Clone, Serialize, Deserialize, ToSchema)]
pub struct SyncEntryDto {
    pub entry_uuid: String,
    pub word: String,
    pub normalized_word: String,
    pub is_favorite: bool,
    pub definition: String,
    pub example: Option<String>,
    pub phonetic: Option<String>,
    pub source: String,
    pub raw_payload: String,
    pub created_at: DateTime<Utc>,
    pub updated_at: DateTime<Utc>,
    pub deleted_at: Option<DateTime<Utc>>,
    pub synced_at: Option<DateTime<Utc>>,
}

impl From<SyncEntryDto> for SyncEntry {
    fn from(value: SyncEntryDto) -> Self {
        SyncEntry {
            entry_uuid: value.entry_uuid,
            word: value.word,
            normalized_word: value.normalized_word,
            is_favorite: value.is_favorite,
            definition: value.definition,
            example: value.example,
            phonetic: value.phonetic,
            source: value.source,
            raw_payload: value.raw_payload,
            created_at: value.created_at,
            updated_at: value.updated_at,
            deleted_at: value.deleted_at,
            synced_at: value.synced_at,
        }
    }
}

impl From<SyncEntry> for SyncEntryDto {
    fn from(value: SyncEntry) -> Self {
        SyncEntryDto {
            entry_uuid: value.entry_uuid,
            word: value.word,
            normalized_word: value.normalized_word,
            is_favorite: value.is_favorite,
            definition: value.definition,
            example: value.example,
            phonetic: value.phonetic,
            source: value.source,
            raw_payload: value.raw_payload,
            created_at: value.created_at,
            updated_at: value.updated_at,
            deleted_at: value.deleted_at,
            synced_at: value.synced_at,
        }
    }
}
