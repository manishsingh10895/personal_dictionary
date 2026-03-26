import 'package:adicty/src/features/dictionary/domain/add_dictionary_word_result.dart';
import 'package:adicty/src/features/dictionary/domain/dictionary_entry.dart';
import 'package:adicty/src/features/dictionary/domain/dictionary_repository.dart';

class FakeDictionaryRepository implements DictionaryRepository {
  List<DictionaryEntry> seededEntries = <DictionaryEntry>[];
  AddDictionaryWordResult? nextResult;
  Exception? nextError;

  @override
  Future<AddDictionaryWordResult> addWord(String rawWord) async {
    if (nextError case final error?) {
      throw error;
    }

    final result = nextResult!;
    seededEntries = [
      result.entry,
      ...seededEntries.where((entry) => entry.id != result.entry.id),
    ];
    return result;
  }

  @override
  Future<DictionaryEntry?> getEntryById(int id) async {
    for (final entry in seededEntries) {
      if (entry.id == id) {
        return entry;
      }
    }

    return null;
  }

  @override
  Future<List<DictionaryEntry>> listEntries() async {
    return seededEntries;
  }

  @override
  Future<List<DictionaryEntry>> listStudyEntries({required int limit}) async {
    return seededEntries.take(limit).toList(growable: false);
  }

  @override
  Future<DictionaryEntry> setFavorite(int id, bool isFavorite) async {
    late final DictionaryEntry updatedEntry;
    seededEntries = seededEntries
        .map((entry) {
          if (entry.id != id) {
            return entry;
          }

          updatedEntry = entry.copyWith(isFavorite: isFavorite);
          return updatedEntry;
        })
        .toList(growable: false);
    return updatedEntry;
  }

  @override
  Future<void> deleteEntry(int id) async {
    seededEntries = seededEntries.where((entry) => entry.id != id).toList();
  }
}
