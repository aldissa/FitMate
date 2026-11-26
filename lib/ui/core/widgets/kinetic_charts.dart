import 'package:flutter/material.dart';
import '../../../domain/models/dashboard_models.dart';
import '../theme/kinetic_theme.dart';

/// Seven slim bars: the last seven days, oldest to today.
class WeeklyBars extends StatelessWidget {
  final List<WeekBar> bars;

  const WeeklyBars({super.key, required this.bars});

  @override
  Widget build(BuildContext context) {
    final k = context.kinetic;
    final done = bars.where((b) => b.done).length;
    return Semantics(
      label: '$done of ${bars.length} days logged in the last week',
      child: ExcludeSemantics(
        child: SizedBox(
          height: 32,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < bars.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 6,
                  height: 32 * bars[i].height,
                  decoration: BoxDecoration(
                    color: bars[i].done ? k.fitnessGreen : k.surfaceElevated,
                    borderRadius: BorderRadius.circular(KineticTheme.radiusPill),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
