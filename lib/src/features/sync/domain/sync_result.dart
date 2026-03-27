class SyncResult {
  const SyncResult({
    required this.syncedCount,
    required this.serverTimestamp,
    required this.message,
  });

  final int syncedCount;
  final DateTime serverTimestamp;
  final String message;
}
