import 'package:flutter/material.dart';
import '../../domain/models/exercise.dart';
import '../../domain/models/formatters.dart';
import '../../domain/models/workout_schedule.dart';
import '../../domain/models/workout_session.dart';
import '../core/theme/kinetic_theme.dart';
import '../core/widgets/kinetic_card.dart';
import '../core/widgets/kinetic_widgets.dart';
import 'active_workout_view_model.dart';

/// Starts (or resumes) a session and opens the tracker.
Future<void> openActiveWorkout(
  BuildContext context,
  ActiveWorkoutViewModel controller, {
  WorkoutSchedule? schedule,
  Exercise? firstExercise,
}) {
  controller.startWorkout(schedule: schedule, firstExercise: firstExercise);
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => ActiveWorkoutScreen(controller: controller),
    ),
  );
}

class ActiveWorkoutScreen extends StatelessWidget {
  final ActiveWorkoutViewModel controller;

  const ActiveWorkoutScreen({super.key, required this.controller});

  Future<void> _confirmEnd(BuildContext context) async {
    final k = context.kinetic;
    final navigator = Navigator.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: k.surfaceElevated,
        title: Text('End workout?', style: KineticTypography.titleLg(k.textPrimary)),
        content: Text(
          'Sets you logged in this session will be discarded. Use Finish workout to save them.',
          style: KineticTypography.bodyMd(k.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('Keep going', style: KineticTypography.labelLg(k.textPrimary)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text('End workout', style: KineticTypography.labelLg(k.coralText)),
          ),
        ],
      ),
    );
    if (ok == true) {
      controller.endWorkout();
      navigator.pop();
    }
  }

  void _finish(BuildContext context) {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final title = controller.session?.title ?? 'Workout';
    controller.finishWorkout();
    navigator.pop();
    messenger.showSnackBar(SnackBar(content: Text('$title saved to your history')));
  }

  @override
  Widget build(BuildContext context) {
    final k = context.kinetic;
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([controller, controller.clock]),
          builder: (context, _) {
            final s = controller.session;
            if (s == null) return const SizedBox.shrink();
            final ex = s.exercises[s.currentExercise];
            final next = s.currentExercise + 1 < s.exercises.length
                ? s.exercises[s.currentExercise + 1]
                : null;

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                Row(
                  children: [
                    RoundIconButton(
                      icon: Icons.arrow_back,
                      tooltip: 'Minimize workout',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SectionLabel('Active session', color: k.greenText),
                          Text(ex.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: KineticTypography.titleLg(k.textPrimary)),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => _confirmEnd(context),
                      child: Text('End', style: KineticTypography.labelLg(k.coralText)),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Exercise ${s.currentExercise + 1} of ${s.exercises.length}',
                        style: KineticTypography.labelMd(k.textSecondary)),
                    Text('Elapsed ${formatClock(controller.elapsed)}',
                        style: KineticTypography.labelMd(k.greenText)
                            .copyWith(fontFeatures: KineticTypography.tabular)),
                  ],
                ),
                const SizedBox(height: 8),
                KineticProgressBar(
                  value: s.totalSets == 0 ? 0 : s.doneSets / s.totalSets,
                  color: k.fitnessGreen,
                  height: 6,
                ),
                const SizedBox(height: 16),
                KineticCard(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            for (final h in ['Set', 'Target', 'Reps', 'Status'])
                              Expanded(child: Center(child: SectionLabel(h))),
                          ],
                        ),
                      ),
                      for (var i = 0; i < ex.sets.length; i++)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: _SetRow(
                            index: i,
                            set: ex.sets[i],
                            active: i == ex.nextSetIndex,
                            onLog: controller.completeActiveSet,
                          ),
                        ),
                      if (!s.isComplete && ex.nextSetIndex != -1)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text('Tap the highlighted set to log it',
                              style: KineticTypography.bodySm(k.textSecondary)),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (s.isComplete)
                  KineticCard(
                    child: Row(
                      children: [
                        Icon(Icons.check_circle, color: k.greenText),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text('All sets logged. Finish the workout to save it.',
                              style: KineticTypography.bodyMd(k.textPrimary)),
                        ),
                      ],
                    ),
                  )
                else
                  _RestCard(controller: controller),
                if (next != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: k.surface,
                      borderRadius: BorderRadius.circular(KineticTheme.radiusInput),
                      border: Border.all(color: k.innerBorder),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.upcoming_outlined, size: 20, color: k.textSecondary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Up next', style: KineticTypography.bodySm(k.textSecondary)),
                              Text(next.name, style: KineticTypography.labelLg(k.textPrimary)),
                            ],
                          ),
                        ),
                        Text('${next.sets.length} sets',
                            style: KineticTypography.labelMd(k.greenText)),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                KineticPrimaryButton(
                  label: 'Finish workout',
                  onPressed: () => _finish(context),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SetRow extends StatelessWidget {
  final int index;
  final SessionSet set;
  final bool active;
  final VoidCallback onLog;

  const _SetRow({
    required this.index,
    required this.set,
    required this.active,
    required this.onLog,
  });

  @override
  Widget build(BuildContext context) {
    final k = context.kinetic;
    final textColor = active ? k.greenText : k.textPrimary;
    final style = KineticTypography.labelMd(textColor).copyWith(
      fontWeight: active ? FontWeight.w700 : FontWeight.w500,
      fontFeatures: KineticTypography.tabular,
    );

    Widget status;
    if (set.done) {
      status = Icon(Icons.check_circle, size: 20, color: k.greenText);
    } else if (active) {
      status = StatusPill.filled(context, 'Log set');
    } else {
      status = Container(
        width: 18,
        height: 18,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: k.textSecondary.withValues(alpha: 0.6)),
        ),
      );
    }

    return Opacity(
      opacity: set.done ? 0.75 : 1,
      child: Semantics(
        button: active,
        label: 'Set ${index + 1}, ${set.weightLabel}, ${set.reps} reps'
            '${set.done ? ', done' : active ? ', tap to log' : ''}',
        excludeSemantics: true,
        child: Material(
          color: active ? k.fitnessGreen.withValues(alpha: 0.15) : k.surfaceElevated,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: active ? BorderSide(color: k.fitnessGreen) : BorderSide.none,
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: active ? onLog : null,
            child: SizedBox(
              height: 44,
              child: Row(
                children: [
                  Expanded(child: Center(child: Text('${index + 1}', style: style))),
                  Expanded(child: Center(child: Text(set.weightLabel, style: style))),
                  Expanded(child: Center(child: Text('${set.reps}', style: style))),
                  Expanded(child: Center(child: status)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RestCard extends StatelessWidget {
  final ActiveWorkoutViewModel controller;

  const _RestCard({required this.controller});

  @override
  Widget build(BuildContext context) {
    final k = context.kinetic;
    final active = controller.isRestActive;
    final total = Duration(seconds: controller.restTotalSeconds);
    final remaining = controller.restRemaining;

    return KineticCard(
      child: Column(
        children: [
          const SectionLabel('Rest interval'),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                formatClock(active ? remaining : total),
                style: KineticTypography.timer(active ? k.greenText : k.textSecondary),
              ),
              if (active) ...[
                const SizedBox(width: 8),
                Text('/ ${formatClock(total)}',
                    style: KineticTypography.bodyMd(k.textSecondary)
                        .copyWith(fontFeatures: KineticTypography.tabular)),
              ],
            ],
          ),
          if (active) ...[
            const SizedBox(height: 12),
            KineticProgressBar(
              value: total.inSeconds == 0 ? 0 : remaining.inSeconds / total.inSeconds,
              color: k.fitnessGreen,
              height: 6,
            ),
          ],
          const SizedBox(height: 16),
          if (active)
            Row(
              children: [
                Expanded(
                  child: KineticPrimaryButton(
                    label: '+15 s',
                    secondary: true,
                    height: 44,
                    onPressed: () => controller.addRestTime(15),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: KineticPrimaryButton(
                    label: controller.isRestPaused ? 'Resume' : 'Pause',
                    height: 44,
                    onPressed: controller.isRestPaused
                        ? controller.resumeRest
                        : controller.pauseRest,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: KineticPrimaryButton(
                    label: 'Skip',
                    secondary: true,
                    height: 44,
                    onPressed: controller.skipRest,
                  ),
                ),
              ],
            )
          else
            KineticPrimaryButton(
              label: 'Start rest',
              secondary: true,
              height: 44,
              onPressed: controller.startRestManually,
            ),
        ],
      ),
    );
  }
}
