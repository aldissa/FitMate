import 'package:flutter/material.dart';
import '../../../domain/models/workout_task.dart';
import '../theme/kinetic_theme.dart';

IconData taskIcon(TaskType type) => switch (type) {
      TaskType.workout => Icons.fitness_center,
      TaskType.hydration => Icons.water_drop_outlined,
      TaskType.nutrition => Icons.restaurant_outlined,
      TaskType.recovery => Icons.self_improvement,
    };

/// Checklist row built on CheckboxListTile. Hydration uses Hydration Blue,
/// everything else Fitness Green.
class TaskTile extends StatelessWidget {
  final WorkoutTask task;
  final ValueChanged<bool> onChanged;

  const TaskTile({super.key, required this.task, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final k = context.kinetic;
    final isHydration = task.type == TaskType.hydration;
    final accent = isHydration ? k.hydrationBlue : k.fitnessGreen;
    final accentText = isHydration ? k.blueText : k.greenText;
    final done = task.isDone;

    final subtitle = done && task.completedAtLabel != null
        ? '${task.subtitle} · ${task.completedAtLabel}'
        : task.subtitle;

    return Material(
      color: done ? Colors.transparent : k.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(KineticTheme.radiusInput),
        side: BorderSide(color: k.innerBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: CheckboxListTile(
        value: done,
        onChanged: (v) => onChanged(v ?? false),
        controlAffinity: ListTileControlAffinity.leading,
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        activeColor: accent,
        checkColor: k.onFitnessGreen,
        side: BorderSide(color: accent, width: 2),
        checkboxShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(7),
        ),
        title: Text(
          task.title,
          style: KineticTypography.labelLg(k.textPrimary).copyWith(
            decoration: done ? TextDecoration.lineThrough : null,
            decorationColor: k.textSecondary,
          ),
        ),
        subtitle: subtitle.isEmpty
            ? null
            : Text(subtitle, style: KineticTypography.bodySm(k.textSecondary)),
        secondary: Icon(taskIcon(task.type), size: 20, color: accentText),
      ),
    );
  }
}
