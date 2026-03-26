import 'study_answer_record.dart';
import 'study_question.dart';

class StudySessionState {
  const StudySessionState({
    required this.questions,
    required this.currentIndex,
    required this.answerRecords,
  });

  factory StudySessionState.start(List<StudyQuestion> questions) {
    return StudySessionState(
      questions: questions,
      currentIndex: 0,
      answerRecords: const [],
    );
  }

  final List<StudyQuestion> questions;
  final int currentIndex;
  final List<StudyAnswerRecord> answerRecords;

  bool get isComplete => currentIndex >= questions.length;
  int get totalCount => questions.length;
  int get correctCount =>
      answerRecords.where((record) => record.isCorrect).length;
  int get wrongCount => answerRecords.length - correctCount;
  int get remainingCount => questions.length - answerRecords.length;
  StudyQuestion? get currentQuestion =>
      isComplete ? null : questions[currentIndex];

  StudySessionState answer(int selectedOptionIndex) {
    if (isComplete) {
      return this;
    }

    return StudySessionState(
      questions: questions,
      currentIndex: currentIndex + 1,
      answerRecords: [
        ...answerRecords,
        StudyAnswerRecord(
          question: currentQuestion!,
          selectedOptionIndex: selectedOptionIndex,
        ),
      ],
    );
  }
}
