import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class AppBackdrop extends StatelessWidget {
  const AppBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFF8EF), AppColors.parchment, Color(0xFFF0E6D8)],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: -40,
            right: -10,
            child: _GlowOrb(
              color: AppColors.terracotta.withValues(alpha: 0.18),
              size: 180,
            ),
          ),
          Positioned(
            left: -30,
            top: 180,
            child: _GlowOrb(
              color: AppColors.ocean.withValues(alpha: 0.14),
              size: 150,
            ),
          ),
          Positioned(
            bottom: 120,
            right: -40,
            child: _GlowOrb(
              color: AppColors.sage.withValues(alpha: 0.16),
              size: 190,
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(color: color, blurRadius: 60, spreadRadius: 18),
          ],
        ),
      ),
    );
  }
}
