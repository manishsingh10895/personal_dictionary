import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class StudyProgressBar extends StatelessWidget {
  const StudyProgressBar({
    super.key,
    required this.currentStep,
    required this.totalSteps,
  });

  final int currentStep;
  final int totalSteps;

  @override
  Widget build(BuildContext context) {
    final progress = totalSteps == 0 ? 0.0 : currentStep / totalSteps;

    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: LinearProgressIndicator(
        value: progress,
        minHeight: 10,
        backgroundColor: Colors.white.withValues(alpha: 0.45),
        valueColor: const AlwaysStoppedAnimation<Color>(AppColors.terracotta),
      ),
    );
  }
}
