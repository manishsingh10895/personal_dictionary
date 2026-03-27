import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../domain/sync_settings.dart';

class SyncSettingsStore {
  static const String _baseUrlKey = 'sync.base_url';
  static const String _bearerTokenKey = 'sync.bearer_token';
  static const String _enabledKey = 'sync.enabled';
  static const String _deviceIdKey = 'sync.device_id';
  static const String _lastSyncAtKey = 'sync.last_sync_at';
  static const String _lastSyncStatusKey = 'sync.last_sync_status';
  static const String _lastSyncMessageKey = 'sync.last_sync_message';

  Future<SyncSettings> load() async {
    final preferences = await SharedPreferences.getInstance();
    final deviceId = await _ensureDeviceId(preferences);
    return SyncSettings(
      baseUrl: preferences.getString(_baseUrlKey) ?? '',
      bearerToken: preferences.getString(_bearerTokenKey) ?? '',
      syncEnabled: preferences.getBool(_enabledKey) ?? false,
      deviceId: deviceId,
      lastSyncAt: _parseDateTime(preferences.getString(_lastSyncAtKey)),
      lastSyncStatus: _parseStatus(
        preferences.getString(_lastSyncStatusKey) ?? 'idle',
      ),
      lastSyncMessage: preferences.getString(_lastSyncMessageKey),
    );
  }

  Future<void> save(SyncSettings settings) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_baseUrlKey, settings.baseUrl);
    await preferences.setString(_bearerTokenKey, settings.bearerToken);
    await preferences.setBool(_enabledKey, settings.syncEnabled);
    await preferences.setString(_deviceIdKey, settings.deviceId);
    if (settings.lastSyncAt == null) {
      await preferences.remove(_lastSyncAtKey);
    } else {
      await preferences.setString(
        _lastSyncAtKey,
        settings.lastSyncAt!.toUtc().toIso8601String(),
      );
    }
    await preferences.setString(
      _lastSyncStatusKey,
      settings.lastSyncStatus.name,
    );
    if (settings.lastSyncMessage == null || settings.lastSyncMessage!.isEmpty) {
      await preferences.remove(_lastSyncMessageKey);
    } else {
      await preferences.setString(
        _lastSyncMessageKey,
        settings.lastSyncMessage!,
      );
    }
  }

  Future<String> _ensureDeviceId(SharedPreferences preferences) async {
    final existing = preferences.getString(_deviceIdKey);
    if (existing != null && existing.isNotEmpty) {
      return existing;
    }

    final deviceId = const Uuid().v4();
    await preferences.setString(_deviceIdKey, deviceId);
    return deviceId;
  }

  DateTime? _parseDateTime(String? rawValue) {
    if (rawValue == null || rawValue.isEmpty) {
      return null;
    }
    return DateTime.parse(rawValue).toUtc();
  }

  SyncStatusKind _parseStatus(String rawStatus) {
    return SyncStatusKind.values.firstWhere(
      (status) => status.name == rawStatus,
      orElse: () => SyncStatusKind.idle,
    );
  }
}
