import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/surface_card.dart';
import '../controllers/study_answer_record.dart';
import 'meaning_option_tile.dart';

class StudyReviewCard extends StatelessWidget {
  const StudyReviewCard({super.key, required this.record, required this.index});

  final StudyAnswerRecord record;
  final int index;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Word ${index + 1}', style: theme.labelLarge),
          const SizedBox(height: 6),
          Text(record.question.entry.word, style: theme.headlineSmall),
          const SizedBox(height: 4),
          Text(
            record.isCorrect
                ? 'You guessed this correctly.'
                : 'You missed this one.',
            style: theme.bodyMedium?.copyWith(
              color: record.isCorrect ? AppColors.positive : AppColors.negative,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          for (var i = 0; i < record.question.options.length; i++) ...[
            MeaningOptionTile(
              label: _optionLabel(i),
              meaning: record.question.options[i],
              tone: _toneForOption(i),
              badgeLabel: _badgeForOption(i),
            ),
            if (i != record.question.options.length - 1)
              const SizedBox(height: AppSpacing.sm),
          ],
        ],
      ),
    );
  }

  MeaningOptionTone _toneForOption(int optionIndex) {
    if (optionIndex == record.question.correctOptionIndex) {
      return MeaningOptionTone.correct;
    }
    if (optionIndex == record.selectedOptionIndex) {
      return MeaningOptionTone.wrong;
    }
    return MeaningOptionTone.neutral;
  }

  String? _badgeForOption(int optionIndex) {
    if (optionIndex == record.question.correctOptionIndex &&
        optionIndex == record.selectedOptionIndex) {
      return 'Your answer';
    }
    if (optionIndex == record.question.correctOptionIndex) {
      return 'Correct answer';
    }
    if (optionIndex == record.selectedOptionIndex) {
      return 'Your answer';
    }
    return null;
  }

  String _optionLabel(int index) {
    return String.fromCharCode(65 + index);
  }
}
