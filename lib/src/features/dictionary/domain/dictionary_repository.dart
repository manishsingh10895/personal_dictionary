import 'add_dictionary_word_result.dart';
import 'dictionary_entry.dart';

abstract class DictionaryRepository {
  Future<List<DictionaryEntry>> listEntries();
  Future<List<DictionaryEntry>> listStudyEntries({required int limit});
  Future<DictionaryEntry?> getEntryById(int id);
  Future<AddDictionaryWordResult> addWord(String rawWord);
  Future<DictionaryEntry> setFavorite(int id, bool isFavorite);
  Future<void> deleteEntry(int id);
}
