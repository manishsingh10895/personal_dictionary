use chrono::{DateTime, Utc};

pub fn parse_required_timestamp(value: &str) -> Result<DateTime<Utc>, rusqlite::Error> {
    DateTime::parse_from_rfc3339(value)
        .map(|timestamp| timestamp.with_timezone(&Utc))
        .map_err(|error| {
            rusqlite::Error::FromSqlConversionFailure(
                0,
                rusqlite::types::Type::Text,
                Box::new(error),
            )
        })
}

pub fn parse_optional_timestamp(
    value: Option<&str>,
) -> Result<Option<DateTime<Utc>>, rusqlite::Error> {
    match value {
        Some(raw_value) => parse_required_timestamp(raw_value).map(Some),
        None => Ok(None),
    }
}
