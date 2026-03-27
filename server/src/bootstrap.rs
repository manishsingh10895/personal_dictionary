use std::{io, net::SocketAddr, str::FromStr};

use tokio::net::TcpListener;
use tracing::info;
use tracing_subscriber::EnvFilter;

use crate::{app_state::AppState, config::AdictySyncConfig, router, storage::sqlite};

pub async fn run() -> io::Result<()> {
    init_tracing();

    let config = AdictySyncConfig::from_env();
    let address = SocketAddr::from_str(&config.bind_address()).unwrap();
    let db =
        sqlite::open_connection(&config.database_url).expect("Failed to connect to the database");

    crate::storage::migrations::run(&db).expect("Failed to run database migrations");

    let state = AppState::new(config, db);
    let app = router::build(state);
    let listener = TcpListener::bind(address).await?;
    info!(
        address = %address,
        swagger_ui = %format!("http://{address}/swagger-ui"),
        openapi = %format!("http://{address}/api-docs/openapi.json"),
        "adicty sync server started"
    );

    axum::serve(listener, app).await
}

fn init_tracing() {
    let env_filter = EnvFilter::try_from_default_env()
        .unwrap_or_else(|_| EnvFilter::new("adicty_sync_server=info,tower_http=info"));

    let _ = tracing_subscriber::fmt()
        .with_env_filter(env_filter)
        .with_target(false)
        .compact()
        .try_init();
}
