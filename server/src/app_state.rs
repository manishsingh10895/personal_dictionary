use std::sync::{Arc, Mutex};

use rusqlite::Connection;

use crate::config::AdictySyncConfig;

#[derive(Clone)]
pub struct AppState {
    pub config: Arc<AdictySyncConfig>,
    pub db: Arc<Mutex<Connection>>,
}

impl AppState {
    pub fn new(config: AdictySyncConfig, db: Connection) -> Self {
        Self {
            config: Arc::new(config),
            db: Arc::new(Mutex::new(db)),
        }
    }
}
