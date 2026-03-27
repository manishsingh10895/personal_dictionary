import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/surface_card.dart';

class SyncActionsCard extends StatelessWidget {
  const SyncActionsCard({
    super.key,
    required this.onTestConnection,
    required this.onSyncNow,
    required this.onRestore,
    required this.isSubmitting,
    required this.canUseRemoteActions,
    required this.hasPendingChanges,
  });

  final Future<Object?> Function() onTestConnection;
  final Future<void> Function() onSyncNow;
  final Future<void> Function() onRestore;
  final bool isSubmitting;
  final bool canUseRemoteActions;
  final bool hasPendingChanges;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final helper = hasPendingChanges
        ? 'Save your changes before testing, syncing, or restoring.'
        : 'Test the server first, then sync or restore when you are ready.';

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Backup actions', style: theme.titleLarge),
          const SizedBox(height: AppSpacing.xs),
          Text(
            helper,
            style: theme.bodyMedium?.copyWith(color: AppColors.smoke),
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: isSubmitting || !canUseRemoteActions
                  ? null
                  : onTestConnection,
              icon: const Icon(Icons.wifi_tethering_rounded),
              label: const Text('Test connection'),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: isSubmitting || !canUseRemoteActions
                  ? null
                  : onSyncNow,
              icon: const Icon(Icons.cloud_upload_rounded),
              label: const Text('Sync now'),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: isSubmitting || !canUseRemoteActions
                  ? null
                  : onRestore,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.negative,
                side: const BorderSide(color: AppColors.negative),
              ),
              icon: const Icon(Icons.restore_rounded),
              label: const Text('Restore from server'),
            ),
          ),
        ],
      ),
    );
  }
}
