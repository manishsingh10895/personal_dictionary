use chrono::Utc;
use tracing::info;

use crate::{
    app_state::AppState,
    domain::sync_snapshot::{IncomingSyncSnapshot, OutgoingSyncSnapshot},
    error::AppError,
    repositories::sync_repository::SyncRepository,
    services::merge_service::MergeService,
};

pub struct SyncService;

impl SyncService {
    pub fn sync(
        state: &AppState,
        incoming: IncomingSyncSnapshot,
    ) -> Result<OutgoingSyncSnapshot, AppError> {
        let device_id = incoming.device_id.clone();
        let incoming_count = incoming.entries.len();
        let client_timestamp = incoming.client_timestamp;

        info!(
            device_id = %device_id,
            entry_count = incoming_count,
            client_timestamp = %client_timestamp,
            "starting sync request"
        );

        let mut connection = state
            .db
            .lock()
            .map_err(|_| AppError::internal("Failed to acquire database lock"))?;

        let server_entries = SyncRepository::load_all(&connection)
            .map_err(|error| AppError::internal(format!("Failed to load sync entries: {error}")))?;

        let merged_snapshot = MergeService::merge(server_entries, incoming, Utc::now());

        SyncRepository::replace_all(&mut connection, &merged_snapshot.entries).map_err(|error| {
            AppError::internal(format!("Failed to persist merged sync snapshot: {error}"))
        })?;

        info!(
            device_id = %device_id,
            merged_entry_count = merged_snapshot.entries.len(),
            server_timestamp = %merged_snapshot.server_timestamp,
            "sync request completed"
        );

        Ok(merged_snapshot)
    }
}
