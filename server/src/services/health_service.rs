use rusqlite::Connection;
use tracing::debug;

use crate::{error::AppError, http::dto::health_response::HealthResponse};

pub struct HealthService;

impl HealthService {
    pub fn check(connection: &Connection) -> Result<HealthResponse, AppError> {
        connection
            .query_row("SELECT 1", [], |_row| Ok(()))
            .map_err(|error| AppError::internal(format!("Database health check failed: {error}")))?;

        debug!("health check succeeded");

        Ok(HealthResponse {
            status: "ok".to_string(),
            database_status: "connected".to_string(),
        })
    }
}
