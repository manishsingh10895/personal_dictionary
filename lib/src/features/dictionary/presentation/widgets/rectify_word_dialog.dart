import 'package:adicty/src/core/theme/app_colors.dart';
import 'package:adicty/src/core/theme/app_spacing.dart';
import 'package:adicty/src/core/widgets/surface_card.dart';
import 'package:flutter/material.dart';

class RectifyWordDialog extends StatefulWidget {
  const RectifyWordDialog({
    super.key,
    required this.initialWord,
    required this.message,
  });

  final String initialWord;
  final String message;

  @override
  State<RectifyWordDialog> createState() => _RectifyWordDialogState();
}

class _RectifyWordDialogState extends State<RectifyWordDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialWord,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    Navigator.of(context).pop(_controller.text);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: SurfaceCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.terracotta.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(
                Icons.spellcheck_rounded,
                color: AppColors.terracottaDeep,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Check the selected word', style: theme.titleLarge),
            const SizedBox(height: 8),
            Text(
              widget.message,
              style: theme.bodyMedium?.copyWith(color: AppColors.smoke),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _controller,
              autofocus: true,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                hintText: 'Correct the word and try again',
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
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
                    child: const Text('Not now'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _submit,
                    child: const Text('Try again'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
