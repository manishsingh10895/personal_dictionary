import 'package:flutter/foundation.dart';

import '../../data/dictionary_lookup_exception.dart';
import '../../domain/add_dictionary_word_result.dart';
import '../../domain/dictionary_entry.dart';
import '../../domain/dictionary_repository.dart';
import 'submission_state.dart';

class DictionaryHomeController extends ChangeNotifier {
  DictionaryHomeController({required DictionaryRepository repository})
    : _repository = repository;

  final DictionaryRepository _repository;

  List<DictionaryEntry> _entries = const [];
  bool _isLoadingEntries = false;
  SubmissionState _submissionState = const SubmissionState.idle();
  int _submissionToken = 0;

  List<DictionaryEntry> get entries => _entries;
  bool get isLoadingEntries => _isLoadingEntries;
  SubmissionState get submissionState => _submissionState;

  Future<void> loadEntries() async {
    _isLoadingEntries = true;
    notifyListeners();

    try {
      _entries = await _repository.listEntries();
    } finally {
      _isLoadingEntries = false;
      notifyListeners();
    }
  }

  Future<AddDictionaryWordResult?> submitWord(String rawWord) async {
    _setSubmissionState(
      phase: SubmissionPhase.loading,
      title: 'Finding meaning',
      message: 'Looking up "$rawWord" and preparing your entry.',
      submittedWord: rawWord,
    );

    try {
      final result = await _repository.addWord(rawWord);
      _entries = await _repository.listEntries();
      _setSubmissionState(
        phase: SubmissionPhase.success,
        title: result.wasUpdate ? 'Entry refreshed' : 'Saved to Adicty',
        message: result.wasUpdate
            ? '"${result.entry.word}" was updated with the latest meaning.'
            : '"${result.entry.word}" is now stored for offline reading.',
        submittedWord: result.entry.word,
      );
      return result;
    } on DictionaryLookupException catch (error) {
      _setSubmissionState(
        phase: SubmissionPhase.error,
        title: 'Could not save that word',
        message: error.message,
        submittedWord: rawWord,
        showCorrectionPrompt: true,
      );
      return null;
    } catch (_) {
      _setSubmissionState(
        phase: SubmissionPhase.error,
        title: 'Something went wrong',
        message: 'Please check your connection and try again.',
        submittedWord: rawWord,
      );
      return null;
    }
  }

  Future<DictionaryEntry?> setFavorite(
    DictionaryEntry entry,
    bool isFavorite,
  ) async {
    final id = entry.id;
    if (id == null) {
      return null;
    }

    final updatedEntry = await _repository.setFavorite(id, isFavorite);
    _entries = _entries
        .map((item) => item.id == id ? updatedEntry : item)
        .toList(growable: false);
    notifyListeners();
    return updatedEntry;
  }

  Future<void> deleteEntry(int id) async {
    await _repository.deleteEntry(id);
    _entries = await _repository.listEntries();
    _setSubmissionState(
      phase: SubmissionPhase.success,
      title: 'Word removed',
      message: 'The entry was removed from your archive.',
    );
  }

  void dismissStatus() {
    if (!_submissionState.isVisible) {
      return;
    }

    _setSubmissionState(phase: SubmissionPhase.idle);
  }

  void _setSubmissionState({
    required SubmissionPhase phase,
    String? title,
    String? message,
    String? submittedWord,
    bool showCorrectionPrompt = false,
  }) {
    _submissionToken += 1;
    _submissionState = SubmissionState(
      phase: phase,
      token: _submissionToken,
      title: title,
      message: message,
      submittedWord: submittedWord,
      showCorrectionPrompt: showCorrectionPrompt,
    );
    notifyListeners();
  }
}
