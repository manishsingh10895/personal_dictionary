import 'package:adicty/src/core/theme/app_colors.dart';
import 'package:adicty/src/core/theme/app_spacing.dart';
import 'package:adicty/src/core/widgets/surface_card.dart';
import 'package:flutter/material.dart';

class WordInputPanel extends StatelessWidget {
  const WordInputPanel({
    super.key,
    required this.controller,
    required this.isLoading,
    required this.onSubmit,
  });

  final TextEditingController controller;
  final bool isLoading;
  final Future<void> Function() onSubmit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Add a word', style: theme.titleLarge),
          const SizedBox(height: 6),
          Text(
            'Paste, type, or send a selected word from another Android app.',
            style: theme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: controller,
            enabled: !isLoading,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => onSubmit(),
            decoration: const InputDecoration(
              hintText: 'Try serendipity',
              prefixIcon: Icon(Icons.search_rounded, color: AppColors.smoke),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isLoading ? null : onSubmit,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (isLoading)
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: AppColors.parchmentStrong,
                      ),
                    )
                  else
                    const Icon(Icons.auto_stories_rounded),
                  const SizedBox(width: 10),
                  Text(isLoading ? 'Saving word...' : 'Save to Adicty'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
