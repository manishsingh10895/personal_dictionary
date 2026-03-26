import 'dart:math';

import 'package:adicty/src/core/theme/app_colors.dart';
import 'package:adicty/src/core/theme/app_spacing.dart';
import 'package:adicty/src/core/widgets/app_backdrop.dart';
import 'package:adicty/src/core/widgets/surface_card.dart';
import 'package:flutter/material.dart';

import '../../domain/dictionary_repository.dart';
import '../controllers/study_session_builder.dart';
import '../controllers/study_session_state.dart';
import '../widgets/meaning_option_tile.dart';
import '../widgets/study_progress_bar.dart';
import '../widgets/study_review_card.dart';
import '../widgets/study_stat_chip.dart';

class StudyModeScreen extends StatefulWidget {
  const StudyModeScreen({
    super.key,
    required this.repository,
    this.showBackButton = true,
    this.bottomInset = 0,
    this.random,
  });

  final DictionaryRepository repository;
  final bool showBackButton;
  final double bottomInset;
  final Random? random;

  @override
  State<StudyModeScreen> createState() => _StudyModeScreenState();
}

class _StudyModeScreenState extends State<StudyModeScreen> {
  static const int _sessionLimit = 5;

  StudySessionState? _session;
  bool _isLoading = true;
  String? _errorMessage;
  String? _emptyMessage;

  @override
  void initState() {
    super.initState();
    _loadSession();
  }

  Future<void> _loadSession() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _emptyMessage = null;
    });

    try {
      final allEntries = await widget.repository.listEntries();
      final deckEntries = await widget.repository.listStudyEntries(
        limit: _sessionLimit,
      );
      final session = StudySessionBuilder.build(
        deckEntries: deckEntries,
        allEntries: allEntries,
        random: widget.random,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _session = session;
        _isLoading = false;
        if (session == null) {
          _emptyMessage =
              'Save at least 3 words with different meanings to start a study round.';
        }
      });
    } catch (_) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isLoading = false;
        _errorMessage = 'Could not load a study session right now.';
      });
    }
  }

  void _answerQuestion(int optionIndex) {
    final session = _session;
    if (session == null || session.isComplete) {
      return;
    }

    setState(() {
      _session = session.answer(optionIndex);
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = _session;
    final theme = Theme.of(context).textTheme;

    return Scaffold(
      body: AppBackdrop(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.xl,
            ),
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.showBackButton) ...[
                  IconButton.filledTonal(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
                Text('Study Mode', style: theme.displaySmall),
                const SizedBox(height: 10),
                Text(
                  'Pick the right meaning for each word. Adicty builds every round from your saved words.',
                  style: theme.bodyLarge?.copyWith(color: AppColors.smoke),
                ),
                const SizedBox(height: AppSpacing.lg),
                if (_isLoading)
                  const _StudyLoadingState()
                else if (_errorMessage case final message?)
                  _StudyMessageState(
                    title: 'Something went wrong',
                    message: message,
                    primaryLabel: 'Try again',
                    onPrimaryTap: _loadSession,
                  )
                else if (_emptyMessage case final message?)
                  _StudyMessageState(
                    title: 'Nothing to study yet',
                    message: message,
                    primaryLabel: 'Reload study set',
                    onPrimaryTap: _loadSession,
                  )
                else if (session case final currentSession?)
                  currentSession.isComplete
                      ? _StudyReportView(
                          session: currentSession,
                          onRestart: _loadSession,
                          canClose: widget.showBackButton,
                        )
                      : _StudyQuizView(
                          session: currentSession,
                          onAnswer: _answerQuestion,
                        ),
                SizedBox(height: widget.bottomInset),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StudyQuizView extends StatelessWidget {
  const _StudyQuizView({required this.session, required this.onAnswer});

  final StudySessionState session;
  final ValueChanged<int> onAnswer;

  @override
  Widget build(BuildContext context) {
    final question = session.currentQuestion!;
    final theme = Theme.of(context).textTheme;
    final currentStep = session.currentIndex + 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              '$currentStep / ${session.totalCount}',
              style: theme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const Spacer(),
            Text(
              '${session.remainingCount} remaining',
              style: theme.bodyMedium?.copyWith(color: AppColors.smoke),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        StudyProgressBar(
          currentStep: currentStep,
          totalSteps: session.totalCount,
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            StudyStatChip(
              label: 'Correct',
              value: session.correctCount.toString(),
              color: AppColors.positive,
            ),
            const SizedBox(width: AppSpacing.sm),
            StudyStatChip(
              label: 'Wrong',
              value: session.wrongCount.toString(),
              color: AppColors.negative,
            ),
            const SizedBox(width: AppSpacing.sm),
            StudyStatChip(
              label: 'Remaining',
              value: session.remainingCount.toString(),
              color: AppColors.ocean,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Choose the right meaning', style: theme.titleMedium),
              const SizedBox(height: AppSpacing.md),
              Text(question.entry.word, style: theme.displaySmall),
              if (question.entry.phonetic case final phonetic?) ...[
                const SizedBox(height: 8),
                Chip(label: Text(phonetic)),
              ],
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Tap the meaning that best matches this word.',
                style: theme.bodyMedium?.copyWith(color: AppColors.smoke),
              ),
              const SizedBox(height: AppSpacing.xl),
              for (var i = 0; i < question.options.length; i++) ...[
                MeaningOptionTile(
                  label: _optionLabel(i),
                  meaning: question.options[i],
                  onTap: () => onAnswer(i),
                ),
                if (i != question.options.length - 1)
                  const SizedBox(height: AppSpacing.sm),
              ],
            ],
          ),
        ),
      ],
    );
  }

  String _optionLabel(int index) {
    return String.fromCharCode(65 + index);
  }
}

class _StudyReportView extends StatelessWidget {
  const _StudyReportView({
    required this.session,
    required this.onRestart,
    required this.canClose,
  });

  final StudySessionState session;
  final Future<void> Function() onRestart;
  final bool canClose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final score = session.correctCount / session.totalCount;
    final scorePercent = (score * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Round complete', style: theme.headlineSmall),
              const SizedBox(height: 8),
              Text(
                '${session.correctCount} / ${session.totalCount} correct',
                style: theme.displaySmall?.copyWith(
                  color: AppColors.terracottaDeep,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '$scorePercent% accuracy  •  ${session.wrongCount} wrong guesses',
                style: theme.bodyLarge,
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: onRestart,
                      child: const Text('Restart session'),
                    ),
                  ),
                  if (canClose) ...[
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.ink,
                          side: const BorderSide(color: AppColors.border),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(22),
                          ),
                        ),
                        child: const Text('Back to dictionary'),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text('Review each answer', style: theme.titleLarge),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Green marks the correct meaning. Red shows the wrong meaning you selected.',
          style: theme.bodyMedium?.copyWith(color: AppColors.smoke),
        ),
        const SizedBox(height: AppSpacing.lg),
        for (var i = 0; i < session.answerRecords.length; i++) ...[
          StudyReviewCard(record: session.answerRecords[i], index: i),
          if (i != session.answerRecords.length - 1)
            const SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }
}

class _StudyLoadingState extends StatelessWidget {
  const _StudyLoadingState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;

    return Center(
      child: SurfaceCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: AppSpacing.md),
            Text('Building your next round', style: theme.titleLarge),
          ],
        ),
      ),
    );
  }
}

class _StudyMessageState extends StatelessWidget {
  const _StudyMessageState({
    required this.title,
    required this.message,
    required this.primaryLabel,
    required this.onPrimaryTap,
  });

  final String title;
  final String message;
  final String primaryLabel;
  final Future<void> Function() onPrimaryTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;

    return Center(
      child: SurfaceCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.titleLarge),
            const SizedBox(height: 8),
            Text(message, style: theme.bodyLarge),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onPrimaryTap,
                child: Text(primaryLabel),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
