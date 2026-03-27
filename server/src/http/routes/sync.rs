use axum::{extract::State, Json};

use crate::{
    app_state::AppState,
    error::AppError,
    http::dto::{
        error_response::ErrorResponse, sync_request::SyncRequest, sync_response::SyncResponse,
    },
    services::sync_service::SyncService,
};

#[utoipa::path(
    post,
    path = "/v1/sync",
    tag = "sync",
    request_body = SyncRequest,
    security(
        ("bearer_auth" = [])
    ),
    responses(
        (status = 200, description = "Merged snapshot returned from the server", body = SyncResponse),
        (status = 400, description = "Request payload is invalid", body = ErrorResponse),
        (status = 401, description = "Bearer token is missing or invalid", body = ErrorResponse),
        (status = 500, description = "Sync processing failed", body = ErrorResponse)
    )
)]
pub async fn sync(
    State(state): State<AppState>,
    Json(request): Json<SyncRequest>,
) -> Result<Json<SyncResponse>, AppError> {
    let snapshot = SyncService::sync(&state, request.into_snapshot())?;
    Ok(Json(SyncResponse::from_snapshot(snapshot)))
}
