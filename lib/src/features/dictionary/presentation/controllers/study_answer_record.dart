import 'study_question.dart';

class StudyAnswerRecord {
  const StudyAnswerRecord({
    required this.question,
    required this.selectedOptionIndex,
  });

  final StudyQuestion question;
  final int selectedOptionIndex;

  bool get isCorrect => selectedOptionIndex == question.correctOptionIndex;
  String get selectedMeaning => question.options[selectedOptionIndex];
}
