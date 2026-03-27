use std::collections::HashMap;

use chrono::{DateTime, Utc};

use crate::domain::{
    sync_entry::SyncEntry,
    sync_snapshot::{IncomingSyncSnapshot, OutgoingSyncSnapshot},
};

pub struct MergeService;

impl MergeService {
    pub fn merge(
        server_entries: Vec<SyncEntry>,
        incoming: IncomingSyncSnapshot,
        server_timestamp: DateTime<Utc>,
    ) -> OutgoingSyncSnapshot {
        let mut merged_entries: HashMap<String, SyncEntry> = server_entries
            .into_iter()
            .map(|entry| (entry.entry_uuid.clone(), entry))
            .collect();

        for incoming_entry in incoming.entries {
            match merged_entries.get(&incoming_entry.entry_uuid) {
                Some(existing_entry) => {
                    if is_incoming_newer(existing_entry, &incoming_entry) {
                        merged_entries.insert(incoming_entry.entry_uuid.clone(), incoming_entry);
                    }
                }
                None => {
                    merged_entries.insert(incoming_entry.entry_uuid.clone(), incoming_entry);
                }
            }
        }

        let mut entries: Vec<SyncEntry> = merged_entries
            .into_values()
            .map(|mut entry| {
                entry.synced_at = Some(server_timestamp);
                entry
            })
            .collect();
        entries.sort_by(|left, right| right.updated_at.cmp(&left.updated_at));

        OutgoingSyncSnapshot {
            server_timestamp,
            entries,
        }
    }
}

/// Determines if the incoming `SyncEntry` is newer than the existing one based on their effective timestamps.
/// The effective timestamp is the later of `updated_at` and `deleted_at`, ensuring that
/// 
/// ### Args: 
/// 
///    existing_entry: The existing `SyncEntry` from the server.
///   incoming_entry: The incoming `SyncEntry` from the client.
/// 
/// ### Returns:
/// 
///    `true` if the incoming entry is newer or equal to the existing entry, `false` otherwise.
fn is_incoming_newer(existing_entry: &SyncEntry, incoming_entry: &SyncEntry) -> bool {
    effective_timestamp(incoming_entry) >= effective_timestamp(existing_entry)
}

/// Determines the effective timestamp of a `SyncEntry`, which is the later of `updated_at` and `deleted_at`.
/// This is used to compare entries for merging, ensuring that deletions are properly accounted for.
/// 
/// Args:
///     entry: The `SyncEntry` for which to determine the effective timestamp.
/// 
/// Returns:
///     The effective timestamp of the entry.
fn effective_timestamp(entry: &SyncEntry) -> DateTime<Utc> {
    match entry.deleted_at {
        Some(deleted_at) if deleted_at > entry.updated_at => deleted_at,
        _ => entry.updated_at,
    }
}
