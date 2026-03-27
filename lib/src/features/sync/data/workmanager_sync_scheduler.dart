import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:workmanager/workmanager.dart';

import '../../dictionary/data/dictionary_database.dart';
import '../../dictionary/data/dictionary_local_data_source.dart';
import 'sync_api_client.dart';
import 'sync_manager.dart';
import 'sync_scheduler.dart';
import 'sync_settings_store.dart';

const String dailySyncTaskName = 'adicty.daily_sync';
const String dailySyncUniqueName = 'adicty.daily_sync.unique';

class WorkmanagerSyncScheduler implements SyncScheduler {
  const WorkmanagerSyncScheduler();

  @override
  Future<void> configureDailySync({required bool enabled}) async {
    if (enabled) {
      await Workmanager().registerPeriodicTask(
        dailySyncUniqueName,
        dailySyncTaskName,
        frequency: const Duration(hours: 24),
        existingWorkPolicy: ExistingWorkPolicy.update,
        constraints: Constraints(networkType: NetworkType.connected),
      );
      return;
    }

    await Workmanager().cancelByUniqueName(dailySyncUniqueName);
  }
}

@pragma('vm:entry-point')
void syncCallbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    if (task != dailySyncTaskName) {
      return true;
    }

    try {
      final syncManager = await buildSyncManager();
      final settings = await syncManager.loadSettings();
      if (!settings.syncEnabled || !settings.isConfigured) {
        return true;
      }
      await syncManager.syncNow();
      return true;
    } catch (error, stackTrace) {
      debugPrint('Daily sync failed: $error\n$stackTrace');
      return false;
    }
  });
}

Future<SyncManager> buildSyncManager() async {
  final database = DictionaryDatabase();
  final localDataSource = DictionaryLocalDataSource(database);

  return SyncManager(
    localDataSource: localDataSource,
    apiClient: SyncApiClient(client: http.Client()),
    settingsStore: SyncSettingsStore(),
  );
}
