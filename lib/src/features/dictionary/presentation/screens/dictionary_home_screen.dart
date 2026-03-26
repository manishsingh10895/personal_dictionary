import 'dart:async';

import 'package:adicty/src/core/theme/app_colors.dart';
import 'package:adicty/src/core/theme/app_spacing.dart';
import 'package:adicty/src/core/widgets/app_backdrop.dart';
import 'package:adicty/src/core/widgets/section_heading.dart';
import 'package:adicty/src/core/widgets/status_banner.dart';
import 'package:flutter/material.dart';
import '../../domain/dictionary_entry.dart';
import '../controllers/dictionary_home_controller.dart';
import '../controllers/submission_state.dart';
import '../widgets/dictionary_entry_card.dart';
import '../widgets/empty_dictionary_state.dart';
import '../widgets/rectify_word_dialog.dart';
import '../widgets/word_input_panel.dart';

class DictionaryHomeScreen extends StatefulWidget {
  const DictionaryHomeScreen({
    super.key,
    required this.controller,
    required this.onSubmitWord,
    required this.onOpenAllWords,
    required this.onOpenStudyMode,
    required this.onOpenEntry,
    this.bottomInset = 0,
  });

  final DictionaryHomeController controller;
  final Future<void> Function(String word) onSubmitWord;
  final Future<void> Function() onOpenAllWords;
  final Future<void> Function() onOpenStudyMode;
  final Future<void> Function(DictionaryEntry entry) onOpenEntry;
  final double bottomInset;

  @override
  State<DictionaryHomeScreen> createState() => _DictionaryHomeScreenState();
}

class _DictionaryHomeScreenState extends State<DictionaryHomeScreen> {
  final TextEditingController _textController = TextEditingController();
  int? _lastCorrectionPromptToken;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    final text = _textController.text;
    if (text.trim().isEmpty) {
      widget.controller.dismissStatus();
      return;
    }

    await widget.onSubmitWord(text);
    if (!mounted) {
      return;
    }

    if (widget.controller.submissionState.phase == SubmissionPhase.success) {
      _textController.clear();
    }
  }

  Future<void> _showCorrectionDialog(SubmissionState state) async {
    final submittedWord = state.submittedWord?.trim();
    if (submittedWord == null || submittedWord.isEmpty) {
      return;
    }

    _textController
      ..text = submittedWord
      ..selection = TextSelection.collapsed(offset: submittedWord.length);

    final correctedWord = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return RectifyWordDialog(
          initialWord: submittedWord,
          message:
              state.message ??
              'Double-check the selected text and correct any mistake.',
        );
      },
    );

    if (!mounted || correctedWord == null) {
      return;
    }

    final cleanedWord = correctedWord.trim();
    if (cleanedWord.isEmpty) {
      return;
    }

    _textController
      ..text = cleanedWord
      ..selection = TextSelection.collapsed(offset: cleanedWord.length);

    await widget.onSubmitWord(cleanedWord);
    if (!mounted) {
      return;
    }

    if (widget.controller.submissionState.phase == SubmissionPhase.success) {
      _textController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final theme = Theme.of(context).textTheme;
        final entries = widget.controller.entries;
        final previewEntries = entries.take(4).toList(growable: false);
        final submissionState = widget.controller.submissionState;

        if (submissionState.phase == SubmissionPhase.error &&
            submissionState.showCorrectionPrompt &&
            submissionState.token != _lastCorrectionPromptToken) {
          _lastCorrectionPromptToken = submissionState.token;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            unawaited(_showCorrectionDialog(submissionState));
          });
        }

        return Scaffold(
          body: AppBackdrop(
            child: SafeArea(
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        AppSpacing.sm,
                        AppSpacing.md,
                        AppSpacing.lg,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Adicty', style: theme.displaySmall),
                          const SizedBox(height: 10),
                          Text(
                            'Your own word archive for quick saves, beautiful recall, and offline reading.',
                            style: theme.bodyLarge?.copyWith(
                              color: AppColors.smoke,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          WordInputPanel(
                            controller: _textController,
                            isLoading:
                                submissionState.phase ==
                                SubmissionPhase.loading,
                            onSubmit: _handleSubmit,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: widget.onOpenStudyMode,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.ink,
                                side: const BorderSide(color: AppColors.border),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(22),
                                ),
                              ),
                              icon: const Icon(Icons.style_rounded),
                              label: const Text('Study Mode'),
                            ),
                          ),
                          if (submissionState.isVisible &&
                              !(submissionState.phase ==
                                      SubmissionPhase.error &&
                                  submissionState.showCorrectionPrompt)) ...[
                            const SizedBox(height: AppSpacing.md),
                            StatusBanner(
                              title: submissionState.title ?? 'Status',
                              message: submissionState.message ?? '',
                              color: switch (submissionState.phase) {
                                SubmissionPhase.success => AppColors.positive,
                                SubmissionPhase.error => AppColors.negative,
                                SubmissionPhase.loading => AppColors.ocean,
                                SubmissionPhase.idle => AppColors.sage,
                              },
                              icon: switch (submissionState.phase) {
                                SubmissionPhase.success =>
                                  Icons.check_circle_rounded,
                                SubmissionPhase.error =>
                                  Icons.warning_amber_rounded,
                                SubmissionPhase.loading =>
                                  Icons.auto_awesome_rounded,
                                SubmissionPhase.idle => Icons.book_rounded,
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      0,
                      AppSpacing.md,
                      AppSpacing.xl,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: SectionHeading(
                              title: 'Recent Words',
                              subtitle: entries.isEmpty
                                  ? 'Words you keep will appear here.'
                                  : 'Quick access to your latest additions and updates.',
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          TextButton(
                            onPressed: entries.isEmpty
                                ? null
                                : widget.onOpenAllWords,
                            child: const Text('View all'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (widget.controller.isLoadingEntries && entries.isEmpty)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (entries.isEmpty)
                    const SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        0,
                        AppSpacing.md,
                        AppSpacing.xl,
                      ),
                      sliver: SliverToBoxAdapter(child: EmptyDictionaryState()),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        0,
                        AppSpacing.md,
                        AppSpacing.xl,
                      ),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate((context, index) {
                          if (index.isOdd) {
                            return const SizedBox(height: AppSpacing.md);
                          }

                          final entry = previewEntries[index ~/ 2];
                          return DictionaryEntryCard(
                            entry: entry,
                            onTap: () => widget.onOpenEntry(entry),
                          );
                        }, childCount: previewEntries.length * 2 - 1),
                      ),
                    ),
                  SliverToBoxAdapter(
                    child: SizedBox(height: widget.bottomInset),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
