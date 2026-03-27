use std::env;

use tracing::info;

#[derive(Debug, Clone)]
pub struct AdictySyncConfig {
    pub port: u16,
    pub database_url: String,
    pub host: String,
    pub bearer_token: String,
}

impl AdictySyncConfig {
    pub fn from_env() -> Self {
        let port = env::var("PORT")
            .unwrap_or_else(|_| "8787".to_string())
            .parse()
            .expect("PORT must be a valid number");
        let host = env::var("HOST").unwrap_or_else(|_| "0.0.0.0".to_string());
        let database_url =
            env::var("DATABASE_URL").unwrap_or_else(|_| "adicty.db".to_string());
        let bearer_token =
            env::var("BEARER_TOKEN").unwrap_or_else(|_| "change-me".to_string());

        info!(port, host, database_url, "Configuration loaded from environment variables");
        info!(bearer_token, "Bearer token");

        AdictySyncConfig {
            port,
            host,
            database_url,
            bearer_token,
        }
    }

    pub fn bind_address(&self) -> String {
        format!("{}:{}", self.host, self.port)
    }
}
