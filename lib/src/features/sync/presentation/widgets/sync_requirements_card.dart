import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/surface_card.dart';

class SyncRequirementsCard extends StatelessWidget {
  const SyncRequirementsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Server contract', style: theme.titleLarge),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Use the server root URL only. Adicty calls the required endpoints itself.',
            style: theme.bodyMedium?.copyWith(color: AppColors.smoke),
          ),
          const SizedBox(height: AppSpacing.md),
          const _EndpointRow(
            method: 'GET',
            path: '/v1/health',
            description: 'Public readiness check.',
            color: AppColors.sage,
          ),
          const SizedBox(height: AppSpacing.sm),
          const _EndpointRow(
            method: 'POST',
            path: '/v1/sync',
            description: 'Protected snapshot merge.',
            color: AppColors.ocean,
          ),
          const SizedBox(height: AppSpacing.sm),
          const _EndpointRow(
            method: 'GET',
            path: '/v1/restore',
            description: 'Protected restore snapshot.',
            color: AppColors.terracottaDeep,
          ),
        ],
      ),
    );
  }
}

class _EndpointRow extends StatelessWidget {
  const _EndpointRow({
    required this.method,
    required this.path,
    required this.description,
    required this.color,
  });

  final String method;
  final String path;
  final String description;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            method,
            style: theme.labelLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                path,
                style: theme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: theme.bodyMedium?.copyWith(color: AppColors.smoke),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
