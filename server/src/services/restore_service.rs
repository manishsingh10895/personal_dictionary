use chrono::Utc;
use tracing::info;

use crate::{
    app_state::AppState,
    domain::sync_snapshot::OutgoingSyncSnapshot,
    error::AppError,
    repositories::sync_repository::SyncRepository,
};

pub struct RestoreService;

impl RestoreService {
    pub fn restore(state: &AppState) -> Result<OutgoingSyncSnapshot, AppError> {
        info!("starting restore request");

        let connection = state
            .db
            .lock()
            .map_err(|_| AppError::internal("Failed to acquire database lock"))?;

        let entries = SyncRepository::load_all(&connection)
            .map_err(|error| AppError::internal(format!("Failed to load restore snapshot: {error}")))?;

        let snapshot = OutgoingSyncSnapshot {
            server_timestamp: Utc::now(),
            entries,
        };

        info!(
            entry_count = snapshot.entries.len(),
            server_timestamp = %snapshot.server_timestamp,
            "restore request completed"
        );

        Ok(snapshot)
    }
}
