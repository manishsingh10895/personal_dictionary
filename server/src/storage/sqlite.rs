use rusqlite::Connection;

/// Opens a connection to the SQLite database at the connected database URL.
pub fn open_connection(database_url: &str) -> rusqlite::Result<Connection> {
    Connection::open(database_url)
}
