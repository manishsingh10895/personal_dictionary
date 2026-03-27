import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/surface_card.dart';

class SyncConfigCard extends StatelessWidget {
  const SyncConfigCard({
    super.key,
    required this.formKey,
    required this.baseUrlController,
    required this.tokenController,
    required this.syncEnabled,
    required this.onSyncEnabledChanged,
    required this.onSave,
    required this.isSubmitting,
    required this.obscureToken,
    required this.onToggleTokenVisibility,
    required this.baseUrlValidator,
    required this.tokenValidator,
    required this.hasPendingChanges,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController baseUrlController;
  final TextEditingController tokenController;
  final bool syncEnabled;
  final ValueChanged<bool> onSyncEnabledChanged;
  final Future<void> Function() onSave;
  final bool isSubmitting;
  final bool obscureToken;
  final VoidCallback onToggleTokenVisibility;
  final String? Function(String?) baseUrlValidator;
  final String? Function(String?) tokenValidator;
  final bool hasPendingChanges;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;

    return SurfaceCard(
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('Server connection', style: theme.titleLarge),
                ),
                if (hasPendingChanges)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.plum.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Unsaved',
                      style: theme.labelLarge?.copyWith(
                        color: AppColors.plum,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Paste the base URL for your Rust sync server and the bearer token used by protected endpoints.',
              style: theme.bodyMedium?.copyWith(color: AppColors.smoke),
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: baseUrlController,
              keyboardType: TextInputType.url,
              autocorrect: false,
              textInputAction: TextInputAction.next,
              validator: baseUrlValidator,
              decoration: const InputDecoration(
                labelText: 'Base URL',
                hintText: 'https://sync.example.com',
                helperText: 'Use only the server root URL, not /v1/sync.',
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: tokenController,
              obscureText: obscureToken,
              autocorrect: false,
              textInputAction: TextInputAction.done,
              validator: tokenValidator,
              decoration: InputDecoration(
                labelText: 'Bearer token',
                hintText: 'Paste your sync secret',
                helperText: 'Used for /v1/sync and /v1/restore.',
                suffixIcon: IconButton(
                  onPressed: onToggleTokenVisibility,
                  icon: Icon(
                    obscureToken
                        ? Icons.visibility_rounded
                        : Icons.visibility_off_rounded,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              value: syncEnabled,
              onChanged: onSyncEnabledChanged,
              title: const Text('Enable daily sync'),
              subtitle: const Text(
                'Runs a background sync about once every 24 hours.',
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: isSubmitting ? null : onSave,
                icon: const Icon(Icons.save_rounded),
                label: const Text('Save sync settings'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
