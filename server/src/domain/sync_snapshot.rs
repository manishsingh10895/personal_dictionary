use chrono::{DateTime, Utc};

use crate::domain::sync_entry::SyncEntry;

#[derive(Debug, Clone)]
pub struct IncomingSyncSnapshot {
    pub device_id: String,
    pub client_timestamp: DateTime<Utc>,
    pub entries: Vec<SyncEntry>,
}

#[derive(Debug, Clone)]
pub struct OutgoingSyncSnapshot {
    pub server_timestamp: DateTime<Utc>,
    pub entries: Vec<SyncEntry>,
}
