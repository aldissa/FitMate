import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/kinetic_theme.dart';

class FloatingNavDock extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onSelect;
  final int taskBadge;

  const FloatingNavDock({
    super.key,
    required this.currentIndex,
    required this.onSelect,
    this.taskBadge = 0,
  });

  static const _items = [
    (icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'Home'),
    (icon: Icons.fitness_center, activeIcon: Icons.fitness_center, label: 'Workout'),
    (icon: Icons.checklist_rounded, activeIcon: Icons.checklist_rounded, label: 'Tasks'),
    (icon: Icons.psychology_outlined, activeIcon: Icons.psychology, label: 'AI Coach'),
  ];

  @override
  Widget build(BuildContext context) {
    final k = context.kinetic;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(KineticTheme.radiusCard),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              height: 68,
              decoration: BoxDecoration(
                color: k.glassOverlay,
                borderRadius: BorderRadius.circular(KineticTheme.radiusCard),
                border: Border.all(color: k.innerBorder, width: 1),
              ),
              child: Row(
                children: List.generate(_items.length, (i) {
                  final item = _items[i];
                  final active = i == currentIndex;
                  final color = active ? k.greenText : k.textSecondary;
                  final badge = i == 2 ? taskBadge : 0;
                  return Expanded(
                    child: Semantics(
                      button: true,
                      selected: active,
                      label: badge > 0
                          ? '${item.label}, $badge open'
                          : item.label,
                      excludeSemantics: true,
                      onTap: () => onSelect(i),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => onSelect(i),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  width: 56,
                                  height: 28,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: active
                                        ? k.fitnessGreen.withValues(alpha: 0.2)
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(
                                        KineticTheme.radiusPill),
                                  ),
                                  child: Icon(
                                    active ? item.activeIcon : item.icon,
                                    size: 22,
                                    color: color,
                                  ),
                                ),
                                if (badge > 0)
                                  Positioned(
                                    top: -4,
                                    right: 4,
                                    child: Container(
                                      constraints: const BoxConstraints(
                                          minWidth: 16, minHeight: 16),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 4),
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: k.fitnessGreen,
                                        borderRadius: BorderRadius.circular(
                                            KineticTheme.radiusPill),
                                      ),
                                      child: Text(
                                        '$badge',
                                        style: KineticTypography.labelSm(
                                                k.onFitnessGreen)
                                            .copyWith(fontSize: 10),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              item.label,
                              style: KineticTypography.labelSm(color).copyWith(
                                fontWeight:
                                    active ? FontWeight.w700 : FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
