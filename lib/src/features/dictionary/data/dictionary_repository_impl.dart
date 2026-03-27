import '../../../core/utils/word_normalizer.dart';
import '../domain/add_dictionary_word_result.dart';
import '../domain/dictionary_entry.dart';
import '../domain/dictionary_repository.dart';
import 'dictionary_api_client.dart';
import 'dictionary_local_data_source.dart';
import 'dictionary_lookup_exception.dart';
import 'dictionary_lookup_payload.dart';
import 'package:uuid/uuid.dart';

class DictionaryRepositoryImpl implements DictionaryRepository {
  DictionaryRepositoryImpl({
    required DictionaryApiClient apiClient,
    required DictionaryLocalDataSource localDataSource,
  }) : _apiClient = apiClient,
       _localDataSource = localDataSource;

  final DictionaryApiClient _apiClient;
  final DictionaryLocalDataSource _localDataSource;
  final Uuid _uuid = const Uuid();

  @override
  Future<List<DictionaryEntry>> listEntries() {
    return _localDataSource.listEntries();
  }

  @override
  Future<List<DictionaryEntry>> listStudyEntries({required int limit}) {
    return _localDataSource.listStudyEntries(limit: limit);
  }

  @override
  Future<DictionaryEntry?> getEntryById(int id) {
    return _localDataSource.getEntryById(id);
  }

  @override
  Future<DictionaryEntry> setFavorite(int id, bool isFavorite) {
    return _localDataSource.setFavorite(id, isFavorite);
  }

  @override
  Future<void> deleteEntry(int id) {
    return _localDataSource.deleteEntry(id);
  }

  @override
  Future<AddDictionaryWordResult> addWord(String rawWord) async {
    final displayWord = WordNormalizer.display(rawWord);
    final normalizedWord = WordNormalizer.normalize(rawWord);

    if (normalizedWord.isEmpty) {
      throw const DictionaryLookupException('Add a word before searching.');
    }

    final existingEntry = await _localDataSource.findByNormalizedWord(
      normalizedWord,
    );
    final payload = await _apiClient.lookupWord(normalizedWord);
    final now = DateTime.now();

    final nextEntry = _buildEntry(
      existingEntry: existingEntry,
      displayWord: displayWord,
      normalizedWord: normalizedWord,
      payload: payload,
      now: now,
    );

    if (existingEntry == null) {
      final saved = await _localDataSource.insertEntry(nextEntry);
      return AddDictionaryWordResult(entry: saved, wasUpdate: false);
    }

    final updated = await _localDataSource.updateEntry(nextEntry);
    return AddDictionaryWordResult(entry: updated, wasUpdate: true);
  }

  DictionaryEntry _buildEntry({
    required DictionaryEntry? existingEntry,
    required String displayWord,
    required String normalizedWord,
    required DictionaryLookupPayload payload,
    required DateTime now,
  }) {
    if (existingEntry == null) {
      return DictionaryEntry(
        id: null,
        entryUuid: _uuid.v4(),
        word: displayWord,
        normalizedWord: normalizedWord,
        isFavorite: false,
        definition: payload.definition,
        example: payload.example,
        phonetic: payload.phonetic,
        source: payload.source,
        rawPayload: payload.rawPayload,
        createdAt: now.toUtc(),
        updatedAt: now.toUtc(),
        deletedAt: null,
        syncedAt: null,
      );
    }

    return existingEntry.copyWith(
      word: displayWord,
      definition: payload.definition,
      example: payload.example,
      phonetic: payload.phonetic,
      source: payload.source,
      rawPayload: payload.rawPayload,
      updatedAt: now.toUtc(),
      clearDeletedAt: true,
      clearSyncedAt: true,
    );
  }
}
