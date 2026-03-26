import 'package:adicty/src/core/theme/app_colors.dart';
import 'package:adicty/src/core/widgets/surface_card.dart';
import 'package:flutter/material.dart';

class DefinitionSection extends StatelessWidget {
  const DefinitionSection({
    super.key,
    required this.title,
    required this.content,
    this.accentColor = AppColors.terracotta,
  });

  final String title;
  final String content;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              title,
              style: theme.labelLarge?.copyWith(color: accentColor),
            ),
          ),
          const SizedBox(height: 14),
          Text(content, style: theme.bodyLarge),
        ],
      ),
    );
  }
}
