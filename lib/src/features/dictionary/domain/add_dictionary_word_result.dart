import 'dictionary_entry.dart';

class AddDictionaryWordResult {
  const AddDictionaryWordResult({required this.entry, required this.wasUpdate});

  final DictionaryEntry entry;
  final bool wasUpdate;
}
