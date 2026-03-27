import 'sync_entry_payload.dart';

class SyncSnapshotResponse {
  const SyncSnapshotResponse({
    required this.serverTimestamp,
    required this.entries,
  });

  final DateTime serverTimestamp;
  final List<SyncEntryPayload> entries;

  factory SyncSnapshotResponse.fromJson(Map<String, dynamic> json) {
    final rawEntries = json['entries'] as List<dynamic>? ?? const [];
    return SyncSnapshotResponse(
      serverTimestamp: DateTime.parse(
        json['server_timestamp'] as String,
      ).toUtc(),
      entries: rawEntries
          .map(
            (entry) => SyncEntryPayload.fromJson(entry as Map<String, dynamic>),
          )
          .toList(growable: false),
    );
  }
}
