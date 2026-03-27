import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../domain/sync_settings.dart';

class SyncStatusCard extends StatelessWidget {
  const SyncStatusCard({super.key, required this.settings});

  final SyncSettings settings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final (label, color) = switch (settings.lastSyncStatus) {
      SyncStatusKind.idle => ('Not synced yet', AppColors.plum),
      SyncStatusKind.success => ('Last sync succeeded', AppColors.positive),
      SyncStatusKind.failure => ('Last sync failed', AppColors.negative),
    };

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Sync status', style: theme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              label,
              style: theme.labelLarge?.copyWith(
                color: color,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            settings.lastSyncAt == null
                ? 'No previous sync recorded on this device.'
                : 'Updated ${_formatTimestamp(context, settings.lastSyncAt!)}',
            style: theme.bodyMedium?.copyWith(color: AppColors.smoke),
          ),
          if (settings.lastSyncMessage case final message?) ...[
            const SizedBox(height: 8),
            Text(message, style: theme.bodyMedium),
          ],
          const SizedBox(height: 8),
          Text(
            'Device ID: ${settings.deviceId}',
            style: theme.labelMedium?.copyWith(color: AppColors.smoke),
          ),
        ],
      ),
    );
  }

  String _formatTimestamp(BuildContext context, DateTime value) {
    final localizations = MaterialLocalizations.of(context);
    final localValue = value.toLocal();
    final date = localizations.formatMediumDate(localValue);
    final time = localizations.formatTimeOfDay(
      TimeOfDay.fromDateTime(localValue),
    );
    return '$date at $time';
  }
}
