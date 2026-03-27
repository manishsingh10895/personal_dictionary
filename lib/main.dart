import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:workmanager/workmanager.dart';

import 'src/app/adicty_app.dart';
import 'src/features/dictionary/data/dictionary_api_client.dart';
import 'src/features/dictionary/data/dictionary_database.dart';
import 'src/features/dictionary/data/dictionary_local_data_source.dart';
import 'src/features/dictionary/data/dictionary_repository_impl.dart';
import 'src/features/sync/data/sync_api_client.dart';
import 'src/features/sync/data/sync_manager.dart';
import 'src/features/sync/data/sync_settings_store.dart';
import 'src/features/sync/data/workmanager_sync_scheduler.dart';
import 'src/features/sync/presentation/controllers/sync_settings_controller.dart';
import 'src/platform/process_text_service.dart';
import 'src/platform/url_opener.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Workmanager().initialize(syncCallbackDispatcher);

  final database = DictionaryDatabase();
  final localDataSource = DictionaryLocalDataSource(database);
  final apiClient = DictionaryApiClient(client: http.Client());
  final repository = DictionaryRepositoryImpl(
    apiClient: apiClient,
    localDataSource: localDataSource,
  );
  final syncManager = SyncManager(
    localDataSource: localDataSource,
    apiClient: SyncApiClient(client: http.Client()),
    settingsStore: SyncSettingsStore(),
  );
  final syncSettingsController = SyncSettingsController(
    syncManager: syncManager,
    syncScheduler: const WorkmanagerSyncScheduler(),
  );
  final processTextService = ProcessTextService();
  final urlOpener = PlatformUrlOpener();

  runApp(
    AdictyApp(
      processTextService: processTextService,
      repository: repository,
      syncSettingsController: syncSettingsController,
      urlOpener: urlOpener,
    ),
  );
}
