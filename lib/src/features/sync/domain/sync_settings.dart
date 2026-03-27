enum SyncStatusKind { idle, success, failure }

class SyncSettings {
  const SyncSettings({
    required this.baseUrl,
    required this.bearerToken,
    required this.syncEnabled,
    required this.deviceId,
    required this.lastSyncAt,
    required this.lastSyncStatus,
    required this.lastSyncMessage,
  });

  const SyncSettings.empty({required String deviceId})
    : this(
        baseUrl: '',
        bearerToken: '',
        syncEnabled: false,
        deviceId: deviceId,
        lastSyncAt: null,
        lastSyncStatus: SyncStatusKind.idle,
        lastSyncMessage: null,
      );

  final String baseUrl;
  final String bearerToken;
  final bool syncEnabled;
  final String deviceId;
  final DateTime? lastSyncAt;
  final SyncStatusKind lastSyncStatus;
  final String? lastSyncMessage;

  bool get isConfigured =>
      baseUrl.trim().isNotEmpty && bearerToken.trim().isNotEmpty;

  SyncSettings copyWith({
    String? baseUrl,
    String? bearerToken,
    bool? syncEnabled,
    String? deviceId,
    DateTime? lastSyncAt,
    bool clearLastSyncAt = false,
    SyncStatusKind? lastSyncStatus,
    String? lastSyncMessage,
    bool clearLastSyncMessage = false,
  }) {
    return SyncSettings(
      baseUrl: baseUrl ?? this.baseUrl,
      bearerToken: bearerToken ?? this.bearerToken,
      syncEnabled: syncEnabled ?? this.syncEnabled,
      deviceId: deviceId ?? this.deviceId,
      lastSyncAt: clearLastSyncAt ? null : lastSyncAt ?? this.lastSyncAt,
      lastSyncStatus: lastSyncStatus ?? this.lastSyncStatus,
      lastSyncMessage: clearLastSyncMessage
          ? null
          : lastSyncMessage ?? this.lastSyncMessage,
    );
  }
}
