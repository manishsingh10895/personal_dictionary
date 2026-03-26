import 'package:adicty/src/core/theme/app_colors.dart';
import 'package:adicty/src/core/widgets/surface_card.dart';
import 'package:flutter/material.dart';

class EmptyDictionaryState extends StatelessWidget {
  const EmptyDictionaryState({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.plum.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.menu_book_rounded,
              color: AppColors.plum,
              size: 28,
            ),
          ),
          const SizedBox(height: 16),
          Text('Your dictionary is empty', style: theme.titleLarge),
          const SizedBox(height: 8),
          Text(
            'Add a word manually or use the Android context menu to send selected text into Adicty.',
            style: theme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
