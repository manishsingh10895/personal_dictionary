import 'package:adicty/src/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

enum AppNavDestination {
  home('Home', Icons.home_rounded),
  allWords('Words', Icons.menu_book_rounded),
  study('Study', Icons.style_rounded),
  settings('Sync', Icons.settings_suggest_rounded);

  const AppNavDestination(this.label, this.icon);

  final String label;
  final IconData icon;
}

class BottomIslandNav extends StatelessWidget {
  static const Duration _duration = Duration(milliseconds: 240);

  const BottomIslandNav({
    super.key,
    required this.currentDestination,
    required this.onSelected,
  });

  final AppNavDestination currentDestination;
  final ValueChanged<AppNavDestination> onSelected;

  @override
  Widget build(BuildContext context) {
    final currentIndex = AppNavDestination.values.indexOf(currentDestination);

    return SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Material(
            color: Colors.white.withValues(alpha: 0.92),
            elevation: 10,
            shadowColor: const Color(0x14000000),
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(32),
              side: BorderSide(color: AppColors.border),
            ),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: AnimatedAlign(
                      duration: _duration,
                      curve: Curves.easeOutCubic,
                      alignment: _alignmentForIndex(currentIndex),
                      child: FractionallySizedBox(
                        widthFactor: 1 / AppNavDestination.values.length,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Container(
                            height: 52,
                            decoration: BoxDecoration(
                              color: AppColors.ink,
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Row(
                    children: AppNavDestination.values
                        .map((destination) {
                          final isSelected = destination == currentDestination;
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(24),
                                onTap: () => onSelected(destination),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 2,
                                    vertical: 8,
                                  ),
                                  child: _BottomNavItem(
                                    destination: destination,
                                    isSelected: isSelected,
                                  ),
                                ),
                              ),
                            ),
                          );
                        })
                        .toList(growable: false),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Alignment _alignmentForIndex(int index) {
    final itemCount = AppNavDestination.values.length;
    if (itemCount <= 1) {
      return Alignment.center;
    }

    final x = -1 + ((2 * index) / (itemCount - 1));
    return Alignment(x, 0);
  }
}

class _BottomNavItem extends StatelessWidget {
  const _BottomNavItem({required this.destination, required this.isSelected});

  final AppNavDestination destination;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final activeColor = AppColors.parchmentStrong;
    final inactiveColor = AppColors.ink;

    return AnimatedSlide(
      duration: BottomIslandNav._duration,
      curve: Curves.easeOutCubic,
      offset: Offset(0, isSelected ? -0.03 : 0),
      child: AnimatedScale(
        duration: BottomIslandNav._duration,
        curve: Curves.easeOutCubic,
        scale: isSelected ? 1.0 : 0.96,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: isSelected ? 1 : 0),
              duration: BottomIslandNav._duration,
              curve: Curves.easeOutCubic,
              builder: (context, value, child) {
                return Transform.translate(
                  offset: Offset(0, 2 * (1 - value)),
                  child: Icon(
                    destination.icon,
                    size: 20 + (value * 1.5),
                    color: Color.lerp(inactiveColor, activeColor, value),
                  ),
                );
              },
            ),
            const SizedBox(height: 2),
            AnimatedDefaultTextStyle(
              duration: BottomIslandNav._duration,
              curve: Curves.easeOutCubic,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: isSelected ? activeColor : inactiveColor,
              ),
              child: Text(destination.label),
            ),
          ],
        ),
      ),
    );
  }
}
