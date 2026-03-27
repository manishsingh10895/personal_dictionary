use chrono::{DateTime, Utc};
use serde::{Deserialize, Serialize};
use utoipa::ToSchema;

use crate::{
    domain::sync_snapshot::IncomingSyncSnapshot,
    http::dto::sync_entry::SyncEntryDto,
};

#[derive(Debug, Clone, Serialize, Deserialize, ToSchema)]
pub struct SyncRequest {
    pub device_id: String,
    pub client_timestamp: DateTime<Utc>,
    pub entries: Vec<SyncEntryDto>,
}

impl SyncRequest {
    pub fn into_snapshot(self) -> IncomingSyncSnapshot {
        IncomingSyncSnapshot {
            device_id: self.device_id,
            client_timestamp: self.client_timestamp,
            entries: self.entries.into_iter().map(Into::into).collect(),
        }
    }
}
