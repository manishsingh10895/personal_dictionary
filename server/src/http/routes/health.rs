use axum::{extract::State, Json};

use crate::{
    app_state::AppState,
    error::AppError,
    http::dto::{error_response::ErrorResponse, health_response::HealthResponse},
    services::health_service::HealthService,
};

#[utoipa::path(
    get,
    path = "/v1/health",
    tag = "health",
    responses(
        (status = 200, description = "Server and database are reachable", body = HealthResponse),
        (status = 500, description = "Server is running but the database check failed", body = ErrorResponse)
    )
)]
pub async fn health(State(state): State<AppState>) -> Result<Json<HealthResponse>, AppError> {
    let connection = state
        .db
        .lock()
        .map_err(|_| AppError::internal("Failed to acquire database lock"))?;

    let response = HealthService::check(&connection)?;
    Ok(Json(response))
}
