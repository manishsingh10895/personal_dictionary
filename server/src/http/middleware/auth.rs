use axum::{
    extract::State,
    http::{HeaderMap, Request},
    middleware::Next,
    response::Response,
};
use tracing::warn;

use crate::{app_state::AppState, error::AppError};

pub async fn auth_middleware(
    State(state): State<AppState>,
    req: Request<axum::body::Body>,
    next: Next,
) -> Result<Response, AppError> {
    let method = req.method().clone();
    let path = req.uri().path().to_string();
    let headers = req.headers();
    let token = extract_bearer_token(headers)?;

    if token != state.config.bearer_token {
        warn!(%method, %path, "authentication failed due to invalid bearer token");
        return Err(AppError::unauthorized("Invalid bearer token"));
    }

    Ok(next.run(req).await)
}

fn extract_bearer_token(headers: &HeaderMap) -> Result<&str, AppError> {
    if let Some(auth_header) = headers.get("Authorization") {
        if let Ok(auth_str) = auth_header.to_str() {
            if let Some(token) = auth_str.strip_prefix("Bearer ") {
                let token = token.trim();
                if !token.is_empty() {
                    return Ok(token);
                }
            }
        }
    }

    Err(AppError::unauthorized(
        "Missing or invalid Authorization header",
    ))
}
