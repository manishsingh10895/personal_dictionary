use utoipa::{
    openapi::security::{HttpAuthScheme, HttpBuilder, SecurityScheme},
    Modify, OpenApi,
};

use crate::http::dto::{
    error_response::ErrorResponse, health_response::HealthResponse, sync_entry::SyncEntryDto,
    sync_request::SyncRequest, sync_response::SyncResponse,
};

#[derive(OpenApi)]
#[openapi(
    paths(
        crate::http::routes::health::health,
        crate::http::routes::sync::sync,
        crate::http::routes::restore::restore
    ),
    components(
        schemas(
            ErrorResponse,
            HealthResponse,
            SyncEntryDto,
            SyncRequest,
            SyncResponse
        )
    ),
    modifiers(&SecurityAddon),
    tags(
        (name = "health", description = "Service health endpoints"),
        (name = "sync", description = "Snapshot sync and restore endpoints")
    )
)]
pub struct ApiDoc;

struct SecurityAddon;

impl Modify for SecurityAddon {
    fn modify(&self, openapi: &mut utoipa::openapi::OpenApi) {
        if let Some(components) = openapi.components.as_mut() {
            components.add_security_scheme(
                "bearer_auth",
                SecurityScheme::Http(
                    HttpBuilder::new()
                        .scheme(HttpAuthScheme::Bearer)
                        .bearer_format("Bearer")
                        .build(),
                ),
            );
        }
    }
}
