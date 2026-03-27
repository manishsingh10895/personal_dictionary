import 'dart:math';

import 'package:adicty/src/core/theme/app_theme.dart';
import 'package:adicty/src/features/dictionary/data/dictionary_lookup_exception.dart';
import 'package:adicty/src/features/dictionary/domain/add_dictionary_word_result.dart';
import 'package:adicty/src/features/dictionary/domain/dictionary_entry.dart';
import 'package:adicty/src/features/dictionary/presentation/controllers/dictionary_home_controller.dart';
import 'package:adicty/src/features/dictionary/presentation/screens/all_words_screen.dart';
import 'package:adicty/src/features/dictionary/presentation/screens/dictionary_detail_screen.dart';
import 'package:adicty/src/features/dictionary/presentation/screens/dictionary_home_screen.dart';
import 'package:adicty/src/features/dictionary/presentation/screens/study_mode_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'src/fake_dictionary_repository.dart';
import 'src/fake_url_opener.dart';

void main() {
  DictionaryEntry buildEntry({
    required int id,
    required String word,
    required String definition,
  }) {
    final now = DateTime(2026, 3, 26);
    return DictionaryEntry(
      id: id,
      entryUuid: 'entry-$id',
      word: word,
      normalizedWord: word.toLowerCase(),
      isFavorite: false,
      definition: definition,
      example: 'Example for $word',
      phonetic: '/$word/',
      source: 'https://dictionaryapi.dev/',
      rawPayload: '{}',
      createdAt: now,
      updatedAt: now,
      deletedAt: null,
      syncedAt: null,
    );
  }

  testWidgets('shows empty state when no entries are saved', (tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final repository = FakeDictionaryRepository();
    final controller = DictionaryHomeController(repository: repository);
    await controller.loadEntries();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.themeData,
        home: DictionaryHomeScreen(
          controller: controller,
          onSubmitWord: (_) async {},
          onOpenAllWords: () async {},
          onOpenStudyMode: () async {},
          onOpenEntry: (_) async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Your dictionary is empty'), findsOneWidget);
    expect(find.text('Recent Words'), findsOneWidget);
    expect(find.text('Study Mode'), findsOneWidget);
  });

  testWidgets('manual add updates the saved list and status banner', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(430, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final repository = FakeDictionaryRepository();
    final entry = buildEntry(
      id: 1,
      word: 'serendipity',
      definition: 'The occurrence of fortunate discoveries by chance.',
    );

    repository.nextResult = AddDictionaryWordResult(
      entry: entry,
      wasUpdate: false,
    );

    final controller = DictionaryHomeController(repository: repository);
    await controller.loadEntries();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.themeData,
        home: DictionaryHomeScreen(
          controller: controller,
          onSubmitWord: (word) async {
            await controller.submitWord(word);
          },
          onOpenAllWords: () async {},
          onOpenStudyMode: () async {},
          onOpenEntry: (_) async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'serendipity');
    await tester.tap(find.text('Save to Adicty'));
    await tester.pumpAndSettle();

    expect(find.text('Saved to Adicty'), findsOneWidget);
    expect(find.text('serendipity'), findsWidgets);
    expect(
      find.text('The occurrence of fortunate discoveries by chance.'),
      findsOneWidget,
    );
  });

  testWidgets('failed lookup opens correction dialog and retries the word', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(430, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final repository = FakeDictionaryRepository();
    repository.nextError = const DictionaryLookupException(
      'No definition was returned for that word.',
    );

    final correctedEntry = buildEntry(
      id: 2,
      word: 'serendipity',
      definition: 'The occurrence of fortunate discoveries by chance.',
    );

    final controller = DictionaryHomeController(repository: repository);
    await controller.loadEntries();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.themeData,
        home: DictionaryHomeScreen(
          controller: controller,
          onSubmitWord: (word) async {
            await controller.submitWord(word);
          },
          onOpenAllWords: () async {},
          onOpenStudyMode: () async {},
          onOpenEntry: (_) async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'serendipty');
    await tester.tap(find.text('Save to Adicty'));
    await tester.pumpAndSettle();

    expect(find.text('Check the selected word'), findsOneWidget);
    expect(
      find.text('No definition was returned for that word.'),
      findsOneWidget,
    );

    repository
      ..nextError = null
      ..nextResult = AddDictionaryWordResult(
        entry: correctedEntry,
        wasUpdate: false,
      );

    await tester.enterText(find.byType(TextField).last, 'serendipity');
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('Check the selected word'), findsNothing);
    expect(find.text('Saved to Adicty'), findsOneWidget);
    expect(find.text('serendipity'), findsWidgets);
  });

  testWidgets('saved word can be removed from the detail screen', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(430, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final repository = FakeDictionaryRepository();
    final entry = buildEntry(
      id: 3,
      word: 'sonder',
      definition:
          'The realization that each passerby has a life as vivid and complex as your own.',
    );
    repository.seededEntries = [entry];

    final controller = DictionaryHomeController(repository: repository);
    final urlOpener = FakeUrlOpener();
    await controller.loadEntries();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.themeData,
        home: DictionaryHomeScreen(
          controller: controller,
          onSubmitWord: (word) async {
            await controller.submitWord(word);
          },
          onOpenAllWords: () async {},
          onOpenStudyMode: () async {},
          onOpenEntry: (selectedEntry) async {
            await Navigator.of(
              tester.element(find.byType(DictionaryHomeScreen)),
            ).push(
              MaterialPageRoute<void>(
                builder: (_) => DictionaryDetailScreen(
                  entry: selectedEntry,
                  onDelete: (entryToDelete) async {
                    final id = entryToDelete.id;
                    if (id != null) {
                      await controller.deleteEntry(id);
                    }
                  },
                  onSetFavorite: (entryToFavorite, isFavorite) {
                    return controller.setFavorite(entryToFavorite, isFavorite);
                  },
                  urlOpener: urlOpener,
                ),
              ),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('sonder').first);
    await tester.pumpAndSettle();

    expect(find.text('Remove saved word'), findsOneWidget);

    await tester.tap(find.text('Remove saved word'));
    await tester.pumpAndSettle();

    expect(find.text('Remove saved word?'), findsOneWidget);

    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();

    expect(find.text('sonder'), findsNothing);
    expect(find.text('Word removed'), findsOneWidget);
    expect(find.text('Your dictionary is empty'), findsOneWidget);
  });

  testWidgets('source link opens in the default browser action', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(430, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final entry = buildEntry(
      id: 4,
      word: 'sonder',
      definition:
          'The realization that each passerby has a life as vivid and complex as your own.',
    );
    final urlOpener = FakeUrlOpener();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.themeData,
        home: DictionaryDetailScreen(
          entry: entry,
          onDelete: (_) async {},
          onSetFavorite: (currentEntry, isFavorite) async => currentEntry,
          urlOpener: urlOpener,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open source'));
    await tester.pumpAndSettle();

    expect(urlOpener.lastOpenedUrl, entry.source);
  });

  testWidgets('all words screen sorts entries by name and created date', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(430, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final repository = FakeDictionaryRepository();
    repository.seededEntries = [
      DictionaryEntry(
        id: 10,
        entryUuid: 'entry-10',
        word: 'beta',
        normalizedWord: 'beta',
        isFavorite: true,
        definition: 'Second letter.',
        example: null,
        phonetic: null,
        source: 'https://dictionaryapi.dev/',
        rawPayload: '{}',
        createdAt: DateTime(2026, 3, 20),
        updatedAt: DateTime(2026, 3, 20),
        deletedAt: null,
        syncedAt: null,
      ),
      DictionaryEntry(
        id: 11,
        entryUuid: 'entry-11',
        word: 'alpha',
        normalizedWord: 'alpha',
        isFavorite: false,
        definition: 'First letter.',
        example: null,
        phonetic: null,
        source: 'https://dictionaryapi.dev/',
        rawPayload: '{}',
        createdAt: DateTime(2026, 3, 10),
        updatedAt: DateTime(2026, 3, 10),
        deletedAt: null,
        syncedAt: null,
      ),
    ];

    final controller = DictionaryHomeController(repository: repository);
    await controller.loadEntries();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.themeData,
        home: AllWordsScreen(
          controller: controller,
          onOpenStudyMode: () async {},
          onOpenEntry: (_) async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('All Words'), findsOneWidget);
    expect(find.text('Sort'), findsOneWidget);

    final beforeSort = tester.widgetList<Text>(find.byType(Text)).toList();
    final betaIndex = beforeSort.indexWhere((widget) => widget.data == 'beta');
    final alphaIndex = beforeSort.indexWhere(
      (widget) => widget.data == 'alpha',
    );
    expect(betaIndex, lessThan(alphaIndex));

    await tester.tap(find.text('Sort'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sort by name').last);
    await tester.pumpAndSettle();

    final afterSort = tester.widgetList<Text>(find.byType(Text)).toList();
    final sortedBetaIndex = afterSort.indexWhere(
      (widget) => widget.data == 'beta',
    );
    final sortedAlphaIndex = afterSort.indexWhere(
      (widget) => widget.data == 'alpha',
    );
    expect(sortedAlphaIndex, lessThan(sortedBetaIndex));
  });

  testWidgets('detail screen toggles favorite state', (tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final repository = FakeDictionaryRepository();
    final entry = buildEntry(
      id: 20,
      word: 'sonder',
      definition: 'The realization that every person has a vivid inner life.',
    );
    repository.seededEntries = [entry];
    final controller = DictionaryHomeController(repository: repository);
    final urlOpener = FakeUrlOpener();
    await controller.loadEntries();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.themeData,
        home: DictionaryDetailScreen(
          entry: entry,
          onDelete: (_) async {},
          onSetFavorite: (entryToFavorite, isFavorite) {
            return controller.setFavorite(entryToFavorite, isFavorite);
          },
          urlOpener: urlOpener,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.star_border_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.star_border_rounded));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.star_rounded), findsWidgets);
    expect(repository.seededEntries.first.isFavorite, isTrue);
  });

  testWidgets('all words screen filters favorites only', (tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final repository = FakeDictionaryRepository();
    repository.seededEntries = [
      buildEntry(
        id: 30,
        word: 'sonder',
        definition: 'A favorite word.',
      ).copyWith(isFavorite: true),
      buildEntry(
        id: 31,
        word: 'serendipity',
        definition: 'A non favorite word.',
      ),
    ];

    final controller = DictionaryHomeController(repository: repository);
    await controller.loadEntries();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.themeData,
        home: AllWordsScreen(
          controller: controller,
          onOpenStudyMode: () async {},
          onOpenEntry: (_) async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('sonder'), findsOneWidget);
    expect(find.text('serendipity'), findsOneWidget);

    await tester.tap(find.text('Favorites only'));
    await tester.pumpAndSettle();

    expect(find.text('sonder'), findsOneWidget);
    expect(find.text('serendipity'), findsNothing);
  });

  testWidgets('study mode runs a multiple-choice session and shows a report', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(430, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final repository = FakeDictionaryRepository();
    repository.seededEntries = [
      buildEntry(
        id: 40,
        word: 'sonder',
        definition: 'The realization that every person has a vivid inner life.',
      ),
      buildEntry(
        id: 41,
        word: 'serendipity',
        definition: 'A lucky discovery made by accident.',
      ),
      buildEntry(
        id: 42,
        word: 'ephemeral',
        definition: 'Lasting for a very short time.',
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.themeData,
        home: StudyModeScreen(repository: repository, random: Random(1)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Study Mode'), findsOneWidget);
    expect(find.text('sonder'), findsOneWidget);
    expect(find.text('Choose the right meaning'), findsOneWidget);

    await tester.tap(find.text('A lucky discovery made by accident.'));
    await tester.pumpAndSettle();

    expect(find.text('serendipity'), findsOneWidget);
    await tester.tap(find.text('A lucky discovery made by accident.'));
    await tester.pumpAndSettle();

    expect(find.text('ephemeral'), findsOneWidget);
    await tester.tap(find.text('Lasting for a very short time.'));
    await tester.pumpAndSettle();

    expect(find.text('Round complete'), findsOneWidget);
    expect(find.text('2 / 3 correct'), findsOneWidget);
    expect(find.text('Review each answer'), findsOneWidget);
    expect(find.text('You missed this one.'), findsOneWidget);
    expect(find.text('You guessed this correctly.'), findsNWidgets(2));
    expect(
      find.text('The realization that every person has a vivid inner life.'),
      findsWidgets,
    );
  });

  testWidgets('study mode shows empty state when there are too few words', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(430, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final repository = FakeDictionaryRepository();
    repository.seededEntries = [
      buildEntry(
        id: 50,
        word: 'sonder',
        definition: 'The realization that every person has a vivid inner life.',
      ),
      buildEntry(
        id: 51,
        word: 'serendipity',
        definition: 'A lucky discovery made by accident.',
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.themeData,
        home: StudyModeScreen(repository: repository),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Nothing to study yet'), findsOneWidget);
    expect(
      find.textContaining('Save at least 3 words with different meanings'),
      findsOneWidget,
    );
  });
}
