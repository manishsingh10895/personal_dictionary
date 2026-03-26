enum SubmissionPhase { idle, loading, success, error }

class SubmissionState {
  const SubmissionState({
    required this.phase,
    required this.token,
    this.title,
    this.message,
    this.submittedWord,
    this.showCorrectionPrompt = false,
  });

  const SubmissionState.idle() : this(phase: SubmissionPhase.idle, token: 0);

  final SubmissionPhase phase;
  final int token;
  final String? title;
  final String? message;
  final String? submittedWord;
  final bool showCorrectionPrompt;

  bool get isVisible => phase != SubmissionPhase.idle;
}
