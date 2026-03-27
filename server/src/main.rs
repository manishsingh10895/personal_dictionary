use std::io;

use adicty_sync_server::bootstrap;

#[tokio::main]
async fn main() -> io::Result<()> {
    dotenv::dotenv().ok();
    bootstrap::run().await
}
