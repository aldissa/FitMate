import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/models/exercise.dart';
import '../../domain/models/workout_schedule.dart';
import '../core/async_body.dart';
import '../core/theme/kinetic_theme.dart';
import '../core/widgets/kinetic_card.dart';
import '../core/widgets/kinetic_widgets.dart';
import 'active_workout_screen.dart';
import 'active_workout_view_model.dart';
import 'exercise_detail_screen.dart';
import 'workout_view_model.dart';

class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({super.key});

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  final TextEditingController _search = TextEditingController();
  bool _searching = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    setState(() {
      _searching = !_searching;
      if (!_searching) _search.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.read<WorkoutViewModel>();
    final active = context.read<ActiveWorkoutViewModel>();
    return ListenableBuilder(
      listenable: Listenable.merge([vm, active]),
      builder: (context, _) => AsyncBody(
        isLoading: vm.isLoading,
        error: vm.error,
        onRetry: vm.load,
        builder: (context) => _buildContent(context, vm, active),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    WorkoutViewModel c,
    ActiveWorkoutViewModel active,
  ) {
    final k = context.kinetic;
    final schedules = c.schedulesFor(c.selectedCategory);
    final exercises = c.exercisesFor(query: _search.text);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Workouts', style: KineticTypography.headlineMd(k.textPrimary)),
            ),
            RoundIconButton(
              icon: _searching ? Icons.close : Icons.search,
              tooltip: _searching ? 'Close search' : 'Search exercises',
              onPressed: _toggleSearch,
            ),
          ],
        ),
        if (_searching) ...[
          const SizedBox(height: 8),
          SizedBox(
            height: 52,
            child: TextField(
              controller: _search,
              autofocus: true,
              onChanged: (_) => setState(() {}),
              style: KineticTypography.bodyMd(k.textPrimary),
              decoration: InputDecoration(
                hintText: 'Search exercises',
                hintStyle: KineticTypography.bodyMd(k.textSecondary),
                prefixIcon: Icon(Icons.search, color: k.textSecondary),
                filled: true,
                fillColor: k.surface,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(KineticTheme.radiusInput),
                  borderSide: BorderSide(color: k.innerBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(KineticTheme.radiusInput),
                  borderSide: BorderSide(color: k.fitnessGreen, width: 1.5),
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: 12),

        // Category: SegmentedButton styled as a pill track.
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: k.surface,
            borderRadius: BorderRadius.circular(KineticTheme.radiusPill),
            border: Border.all(color: k.innerBorder),
          ),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<WorkoutCategory>(
              showSelectedIcon: false,
              segments: [
                for (final cat in WorkoutCategory.values)
                  ButtonSegment<WorkoutCategory>(value: cat, label: Text(cat.label)),
              ],
              selected: {c.selectedCategory},
              onSelectionChanged: (s) => c.setCategory(s.first),
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.resolveWith(
                  (states) => states.contains(WidgetState.selected)
                      ? k.fitnessGreen
                      : Colors.transparent,
                ),
                foregroundColor: WidgetStateProperty.resolveWith(
                  (states) => states.contains(WidgetState.selected)
                      ? k.onFitnessGreen
                      : k.textSecondary,
                ),
                side: WidgetStateProperty.all(BorderSide.none),
                shape: WidgetStateProperty.all(const StadiumBorder()),
                minimumSize: WidgetStateProperty.all(const Size(0, 40)),
                textStyle: WidgetStateProperty.all(
                  KineticTypography.labelLg(k.textPrimary),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),

        if (active.hasSession) ...[
          KineticCard(
            color: Color.alphaBlend(k.fitnessGreen.withValues(alpha: 0.10), k.surface),
            padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
            child: Row(
              children: [
                Icon(Icons.timer_outlined, color: k.greenText),
                const SizedBox(width: 10),
                Expanded(
                  child: Text('Workout in progress',
                      style: KineticTypography.labelLg(k.textPrimary)),
                ),
                KineticPrimaryButton(
                  label: 'Resume',
                  height: 40,
                  onPressed: () => openActiveWorkout(context, active),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],

        const SectionLabel('Scheduled'),
        const SizedBox(height: 8),
        for (final s in schedules)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _ScheduleCard(viewModel: c, active: active, schedule: s),
          ),
        const SizedBox(height: 12),

        const SectionLabel('Exercise library'),
        const SizedBox(height: 8),
        SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: c.muscleFilters.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final label = c.muscleFilters[i];
              final active = label == c.muscleFilter;
              return Semantics(
                button: true,
                selected: active,
                label: label,
                excludeSemantics: true,
                child: GestureDetector(
                  onTap: () => c.setMuscleFilter(label),
                  child: Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: active ? k.fitnessGreen : k.surface,
                      borderRadius: BorderRadius.circular(KineticTheme.radiusPill),
                      border: Border.all(
                          color: active ? k.fitnessGreen : k.innerBorder),
                    ),
                    child: Text(label,
                        style: KineticTypography.labelLg(
                            active ? k.onFitnessGreen : k.textPrimary)),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        if (exercises.isEmpty)
          const EmptyHint('No exercises match. Clear the search or pick another muscle group.')
        else
          for (final e in exercises)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _ExerciseRow(
                exercise: e,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ExerciseDetailScreen(exercise: e),
                  ),
                ),
              ),
            ),

        if (c.history.isNotEmpty) ...[
          const SizedBox(height: 12),
          const SectionLabel('History'),
          const SizedBox(height: 8),
          for (final h in c.history.take(3))
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: KineticCard(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Icon(Icons.check_circle, size: 20, color: k.greenText),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(h.title, style: KineticTypography.labelLg(k.textPrimary)),
                          Text('${h.finishedLabel} · ${h.minutes} min · ${h.sets} sets',
                              style: KineticTypography.bodySm(k.textSecondary)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ],
    );
  }
}

class _ScheduleCard extends StatelessWidget {
  final WorkoutViewModel viewModel;
  final ActiveWorkoutViewModel active;
  final WorkoutSchedule schedule;

  const _ScheduleCard({
    required this.viewModel,
    required this.active,
    required this.schedule,
  });

  @override
  Widget build(BuildContext context) {
    final k = context.kinetic;
    final s = schedule;
    final isStrength = s.category == WorkoutCategory.strength;

    Widget trailing;
    if (isStrength) {
      trailing = s.isCompleted
          ? Icon(Icons.check_circle, size: 20, color: k.greenText)
          : Icon(Icons.arrow_forward, size: 20, color: k.greenText);
    } else {
      trailing = TextButton(
        onPressed: () => viewModel.setScheduleCompleted(s.id, !s.isCompleted),
        style: TextButton.styleFrom(
          foregroundColor: k.greenText,
          minimumSize: const Size(48, 40),
          padding: const EdgeInsets.symmetric(horizontal: 8),
        ),
        child: Text(s.isCompleted ? 'Undo' : 'Mark done',
            style: KineticTypography.labelMd(k.greenText)),
      );
    }

    return KineticCard(
      onTap: isStrength && !s.isCompleted
          ? () => openActiveWorkout(context, active, schedule: s)
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              s.isCompleted
                  ? StatusPill.tinted('Done', tint: k.fitnessGreen, textColor: k.greenText)
                  : s.isToday
                      ? StatusPill.tinted('Scheduled today',
                          tint: k.fitnessGreen, textColor: k.greenText)
                      : StatusPill(
                          label: s.dayLabel,
                          background: k.surfaceElevated,
                          foreground: k.textSecondary,
                        ),
              Text(s.timeLabel,
                  style: KineticTypography.labelMd(k.textSecondary)
                      .copyWith(fontFeatures: KineticTypography.tabular)),
            ],
          ),
          const SizedBox(height: 10),
          Text(s.title, style: KineticTypography.titleMd(k.textPrimary)),
          const SizedBox(height: 2),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${s.durationMinutes} min · ${s.kcal} kcal · ${s.exerciseCount} ${s.exerciseCount == 1 ? 'exercise' : 'exercises'}',
                  style: KineticTypography.bodySm(k.textSecondary),
                ),
              ),
              trailing,
            ],
          ),
        ],
      ),
    );
  }
}

class _ExerciseRow extends StatelessWidget {
  final Exercise exercise;
  final VoidCallback onTap;

  const _ExerciseRow({required this.exercise, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final k = context.kinetic;
    final e = exercise;
    final featured = e.featured;
    return Semantics(
      button: true,
      label: '${e.name}, ${e.difficulty.label}',
      excludeSemantics: true,
      child: Material(
        color: featured ? k.surfaceElevated : k.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KineticTheme.radiusInput),
          side: BorderSide(color: k.innerBorder),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(KineticTheme.radiusInput),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: featured ? k.surface : k.surfaceElevated,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(e.icon, size: 22,
                      color: featured ? k.greenText : k.textPrimary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(e.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: KineticTypography.labelLg(k.textPrimary)),
                      Text(
                        '${e.primaryMuscles.first} · ${e.defaultSets} ${e.defaultSets == 1 ? 'set' : 'sets'}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: KineticTypography.bodySm(k.textSecondary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                featured
                    ? StatusPill.tinted('Featured',
                        tint: k.fitnessGreen, textColor: k.greenText)
                    : StatusPill(
                        label: e.difficulty.label,
                        background: k.surfaceElevated,
                        foreground: k.textSecondary,
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
