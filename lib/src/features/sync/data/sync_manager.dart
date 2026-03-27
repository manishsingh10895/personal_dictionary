import '../../dictionary/data/dictionary_local_data_source.dart';
import '../domain/sync_entry_payload.dart';
import '../domain/sync_result.dart';
import '../domain/sync_settings.dart';
import '../domain/sync_snapshot_request.dart';
import 'sync_api_client.dart';
import 'sync_exception.dart';
import 'sync_settings_store.dart';

class SyncManager {
  SyncManager({
    required DictionaryLocalDataSource localDataSource,
    required SyncApiClient apiClient,
    required SyncSettingsStore settingsStore,
  }) : _localDataSource = localDataSource,
       _apiClient = apiClient,
       _settingsStore = settingsStore;

  final DictionaryLocalDataSource _localDataSource;
  final SyncApiClient _apiClient;
  final SyncSettingsStore _settingsStore;

  Future<SyncSettings> loadSettings() {
    return _settingsStore.load();
  }

  Future<SyncSettings> saveSettings(
    SyncSettings settings, {
    bool resetSyncStatus = false,
  }) async {
    final sanitizedBaseUrl = settings.baseUrl.trim();
    final sanitizedToken = settings.bearerToken.trim();
    final nextSettings = settings.copyWith(
      baseUrl: sanitizedBaseUrl,
      bearerToken: sanitizedToken,
      clearLastSyncAt: resetSyncStatus,
      lastSyncStatus: resetSyncStatus
          ? SyncStatusKind.idle
          : settings.lastSyncStatus,
      clearLastSyncMessage: resetSyncStatus,
    );
    await _settingsStore.save(nextSettings);
    return nextSettings;
  }

  Future<void> testConnection() async {
    final settings = await _settingsStore.load();
    _ensureConfigured(settings);
    await _apiClient.testConnection(settings);
  }

  Future<SyncResult> syncNow() async {
    final settings = await _settingsStore.load();
    _ensureConfigured(settings);
    final localEntries = await _localDataSource.listEntriesForSync();
    final response = await _apiClient.syncSnapshot(
      settings,
      SyncSnapshotRequest(
        deviceId: settings.deviceId,
        clientTimestamp: DateTime.now().toUtc(),
        entries: localEntries
            .map(SyncEntryPayload.fromEntry)
            .toList(growable: false),
      ),
    );

    final syncedEntries = response.entries
        .map(
          (payload) =>
              payload.toEntry().copyWith(syncedAt: response.serverTimestamp),
        )
        .toList(growable: false);
    await _localDataSource.replaceAllEntries(syncedEntries);
    await _settingsStore.save(
      settings.copyWith(
        lastSyncAt: response.serverTimestamp,
        lastSyncStatus: SyncStatusKind.success,
        lastSyncMessage: 'Synced ${syncedEntries.length} entries.',
      ),
    );

    return SyncResult(
      syncedCount: syncedEntries.length,
      serverTimestamp: response.serverTimestamp,
      message: 'Synced ${syncedEntries.length} entries.',
    );
  }

  Future<SyncResult> restoreFromServer() async {
    final settings = await _settingsStore.load();
    _ensureConfigured(settings);
    final response = await _apiClient.restoreSnapshot(settings);
    final restoredEntries = response.entries
        .map(
          (payload) =>
              payload.toEntry().copyWith(syncedAt: response.serverTimestamp),
        )
        .toList(growable: false);
    await _localDataSource.replaceAllEntries(restoredEntries);
    await _settingsStore.save(
      settings.copyWith(
        lastSyncAt: response.serverTimestamp,
        lastSyncStatus: SyncStatusKind.success,
        lastSyncMessage: 'Restored ${restoredEntries.length} entries.',
      ),
    );

    return SyncResult(
      syncedCount: restoredEntries.length,
      serverTimestamp: response.serverTimestamp,
      message: 'Restored ${restoredEntries.length} entries.',
    );
  }

  Future<void> recordFailure(String message) async {
    final settings = await _settingsStore.load();
    await _settingsStore.save(
      settings.copyWith(
        lastSyncAt: DateTime.now().toUtc(),
        lastSyncStatus: SyncStatusKind.failure,
        lastSyncMessage: message,
      ),
    );
  }

  void _ensureConfigured(SyncSettings settings) {
    if (!settings.isConfigured) {
      throw const SyncException('Add your server URL and bearer token first.');
    }
  }
}
