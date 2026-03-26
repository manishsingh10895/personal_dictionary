import 'dart:math';

import '../../domain/dictionary_entry.dart';
import 'study_question.dart';
import 'study_session_state.dart';

class StudySessionBuilder {
  const StudySessionBuilder._();

  static StudySessionState? build({
    required List<DictionaryEntry> deckEntries,
    required List<DictionaryEntry> allEntries,
    Random? random,
  }) {
    if (deckEntries.length < 3 || _uniqueDefinitionCount(allEntries) < 3) {
      return null;
    }

    final generator = random ?? Random();
    final questions = <StudyQuestion>[];

    for (final entry in deckEntries) {
      final correctMeaning = _cleanDefinition(entry.definition);
      final distractors = _pickDistractors(
        currentEntry: entry,
        allEntries: allEntries,
        generator: generator,
        correctMeaning: correctMeaning,
      );

      if (distractors.length < 2) {
        return null;
      }

      final options = <String>[correctMeaning, ...distractors]
        ..shuffle(generator);
      questions.add(
        StudyQuestion(
          entry: entry,
          options: options,
          correctOptionIndex: options.indexOf(correctMeaning),
        ),
      );
    }

    return StudySessionState.start(questions);
  }

  static List<String> _pickDistractors({
    required DictionaryEntry currentEntry,
    required List<DictionaryEntry> allEntries,
    required Random generator,
    required String correctMeaning,
  }) {
    final candidates = List<DictionaryEntry>.of(allEntries)..shuffle(generator);
    final picked = <String>[];
    final seen = <String>{correctMeaning};

    for (final candidate in candidates) {
      if (candidate.id == currentEntry.id) {
        continue;
      }

      final meaning = _cleanDefinition(candidate.definition);
      if (meaning.isEmpty || !seen.add(meaning)) {
        continue;
      }

      picked.add(meaning);
      if (picked.length == 2) {
        break;
      }
    }

    return picked;
  }

  static int _uniqueDefinitionCount(List<DictionaryEntry> entries) {
    return entries
        .map((entry) => _cleanDefinition(entry.definition))
        .where((definition) => definition.isNotEmpty)
        .toSet()
        .length;
  }

  static String _cleanDefinition(String definition) {
    return definition.trim();
  }
}
