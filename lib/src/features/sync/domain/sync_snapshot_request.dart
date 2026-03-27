import 'sync_entry_payload.dart';

class SyncSnapshotRequest {
  const SyncSnapshotRequest({
    required this.deviceId,
    required this.clientTimestamp,
    required this.entries,
  });

  final String deviceId;
  final DateTime clientTimestamp;
  final List<SyncEntryPayload> entries;

  Map<String, Object?> toJson() {
    return {
      'device_id': deviceId,
      'client_timestamp': clientTimestamp.toUtc().toIso8601String(),
      'entries': entries.map((entry) => entry.toJson()).toList(growable: false),
    };
  }
}
