import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;

import 'src/app/adicty_app.dart';
import 'src/features/dictionary/data/dictionary_api_client.dart';
import 'src/features/dictionary/data/dictionary_database.dart';
import 'src/features/dictionary/data/dictionary_local_data_source.dart';
import 'src/features/dictionary/data/dictionary_repository_impl.dart';
import 'src/platform/process_text_service.dart';
import 'src/platform/url_opener.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final database = DictionaryDatabase();
  final localDataSource = DictionaryLocalDataSource(database);
  final apiClient = DictionaryApiClient(client: http.Client());
  final repository = DictionaryRepositoryImpl(
    apiClient: apiClient,
    localDataSource: localDataSource,
  );
  final processTextService = ProcessTextService();
  final urlOpener = PlatformUrlOpener();

  runApp(
    AdictyApp(
      processTextService: processTextService,
      repository: repository,
      urlOpener: urlOpener,
    ),
  );
}
