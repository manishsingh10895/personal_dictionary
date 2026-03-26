import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';

enum MeaningOptionTone { neutral, correct, wrong }

class MeaningOptionTile extends StatelessWidget {
  const MeaningOptionTile({
    super.key,
    required this.label,
    required this.meaning,
    this.onTap,
    this.tone = MeaningOptionTone.neutral,
    this.badgeLabel,
  });

  final String label;
  final String meaning;
  final VoidCallback? onTap;
  final MeaningOptionTone tone;
  final String? badgeLabel;

  @override
  Widget build(BuildContext context) {
    final colors = _colorsForTone(tone);
    final theme = Theme.of(context).textTheme;

    return Material(
      color: colors.background,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Ink(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: colors.border),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.pillBackground,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  label,
                  style: theme.titleSmall?.copyWith(color: colors.foreground),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (badgeLabel case final value?) ...[
                      Text(
                        value,
                        style: theme.labelMedium?.copyWith(
                          color: colors.foreground,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                    ],
                    Text(
                      meaning,
                      style: theme.bodyLarge?.copyWith(
                        color: AppColors.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              if (tone == MeaningOptionTone.correct)
                Icon(Icons.check_circle_rounded, color: colors.foreground)
              else if (tone == MeaningOptionTone.wrong)
                Icon(Icons.cancel_rounded, color: colors.foreground),
            ],
          ),
        ),
      ),
    );
  }

  _MeaningOptionColors _colorsForTone(MeaningOptionTone tone) {
    return switch (tone) {
      MeaningOptionTone.neutral => const _MeaningOptionColors(
        background: Color(0xD9FFFFFF),
        border: AppColors.border,
        foreground: AppColors.ink,
        pillBackground: AppColors.mist,
      ),
      MeaningOptionTone.correct => const _MeaningOptionColors(
        background: Color(0x1F2E7D5A),
        border: AppColors.positive,
        foreground: AppColors.positive,
        pillBackground: Color(0x1F2E7D5A),
      ),
      MeaningOptionTone.wrong => const _MeaningOptionColors(
        background: Color(0x1FAF3E35),
        border: AppColors.negative,
        foreground: AppColors.negative,
        pillBackground: Color(0x1FAF3E35),
      ),
    };
  }
}

class _MeaningOptionColors {
  const _MeaningOptionColors({
    required this.background,
    required this.border,
    required this.foreground,
    required this.pillBackground,
  });

  final Color background;
  final Color border;
  final Color foreground;
  final Color pillBackground;
}
