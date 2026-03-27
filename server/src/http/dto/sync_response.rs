use chrono::{DateTime, Utc};
use serde::{Deserialize, Serialize};
use utoipa::ToSchema;

use crate::{
    domain::sync_snapshot::OutgoingSyncSnapshot,
    http::dto::sync_entry::SyncEntryDto,
};

#[derive(Debug, Clone, Serialize, Deserialize, ToSchema)]
pub struct SyncResponse {
    pub server_timestamp: DateTime<Utc>,
    pub entries: Vec<SyncEntryDto>,
}

impl SyncResponse {
    pub fn from_snapshot(snapshot: OutgoingSyncSnapshot) -> Self {
        SyncResponse {
            server_timestamp: snapshot.server_timestamp,
            entries: snapshot.entries.into_iter().map(Into::into).collect(),
        }
    }
}
