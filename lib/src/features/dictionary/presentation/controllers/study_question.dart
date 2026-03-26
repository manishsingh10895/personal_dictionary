import '../../domain/dictionary_entry.dart';

class StudyQuestion {
  const StudyQuestion({
    required this.entry,
    required this.options,
    required this.correctOptionIndex,
  });

  final DictionaryEntry entry;
  final List<String> options;
  final int correctOptionIndex;

  String get correctMeaning => options[correctOptionIndex];
}
