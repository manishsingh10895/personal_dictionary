use axum::{extract::State, Json};

use crate::{
    app_state::AppState,
    error::AppError,
    http::dto::{error_response::ErrorResponse, sync_response::SyncResponse},
    services::restore_service::RestoreService,
};

#[utoipa::path(
    get,
    path = "/v1/restore",
    tag = "sync",
    security(
        ("bearer_auth" = [])
    ),
    responses(
        (status = 200, description = "Current server snapshot returned for restore", body = SyncResponse),
        (status = 401, description = "Bearer token is missing or invalid", body = ErrorResponse),
        (status = 500, description = "Restore snapshot could not be loaded", body = ErrorResponse)
    )
)]
pub async fn restore(State(state): State<AppState>) -> Result<Json<SyncResponse>, AppError> {
    let snapshot = RestoreService::restore(&state)?;
    Ok(Json(SyncResponse::from_snapshot(snapshot)))
}
