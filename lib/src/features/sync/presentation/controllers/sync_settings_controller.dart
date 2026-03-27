import 'package:flutter/foundation.dart';

import '../../data/sync_exception.dart';
import '../../data/sync_manager.dart';
import '../../data/sync_scheduler.dart';
import '../../domain/sync_result.dart';
import '../../domain/sync_settings.dart';

class SyncSettingsController extends ChangeNotifier {
  SyncSettingsController({
    required SyncManager syncManager,
    required SyncScheduler syncScheduler,
  }) : _syncManager = syncManager,
       _syncScheduler = syncScheduler;

  final SyncManager _syncManager;
  final SyncScheduler _syncScheduler;

  SyncSettings? _settings;
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _notice;
  bool _noticeIsError = false;

  SyncSettings? get settings => _settings;
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get notice => _notice;
  bool get noticeIsError => _noticeIsError;

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    try {
      _settings = await _syncManager.loadSettings();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> save({
    required String baseUrl,
    required String bearerToken,
    required bool syncEnabled,
  }) async {
    if (_settings == null) {
      return;
    }

    await _runGuarded(() async {
      final resetSyncStatus =
          baseUrl.trim() != _settings!.baseUrl.trim() ||
          bearerToken.trim() != _settings!.bearerToken.trim();
      final savedSettings = await _syncManager.saveSettings(
        _settings!.copyWith(
          baseUrl: baseUrl,
          bearerToken: bearerToken,
          syncEnabled: syncEnabled,
        ),
        resetSyncStatus: resetSyncStatus,
      );
      await _syncScheduler.configureDailySync(
        enabled: savedSettings.syncEnabled,
      );
      _settings = savedSettings;
      _setNotice('Sync settings saved.', isError: false);
    });
  }

  Future<bool> testConnection() async {
    var success = false;
    await _runGuarded(() async {
      await _syncManager.testConnection();
      _setNotice('Connection successful.', isError: false);
      success = true;
    });
    return success;
  }

  Future<bool> syncNow() async {
    var success = false;
    await _runGuarded(() async {
      final result = await _syncManager.syncNow();
      await _refreshSettingsAfterResult(result);
      _setNotice(result.message, isError: false);
      success = true;
    });
    return success;
  }

  Future<bool> restoreFromServer() async {
    var success = false;
    await _runGuarded(() async {
      final result = await _syncManager.restoreFromServer();
      await _refreshSettingsAfterResult(result);
      _setNotice(result.message, isError: false);
      success = true;
    });
    return success;
  }

  void clearNotice() {
    if (_notice == null) {
      return;
    }
    _notice = null;
    notifyListeners();
  }

  Future<void> _refreshSettingsAfterResult(SyncResult result) async {
    _settings = (await _syncManager.loadSettings()).copyWith(
      lastSyncAt: result.serverTimestamp,
      lastSyncStatus: SyncStatusKind.success,
    );
  }

  Future<void> _runGuarded(Future<void> Function() action) async {
    _isSubmitting = true;
    notifyListeners();
    try {
      await action();
    } on SyncException catch (error) {
      await _syncManager.recordFailure(error.message);
      _settings = await _syncManager.loadSettings();
      _setNotice(error.message, isError: true);
    } catch (error) {
      const message = 'Something went wrong while talking to the sync server.';
      await _syncManager.recordFailure(message);
      _settings = await _syncManager.loadSettings();
      _setNotice(message, isError: true);
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  void _setNotice(String message, {required bool isError}) {
    _notice = message;
    _noticeIsError = isError;
  }
}
