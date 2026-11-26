import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/models/exercise.dart';
import '../ai_coach/ai_coach_view_model.dart';
import '../core/app_state.dart';
import '../core/theme/kinetic_theme.dart';
import '../core/widgets/kinetic_card.dart';
import '../core/widgets/kinetic_widgets.dart';
import 'active_workout_screen.dart';
import 'active_workout_view_model.dart';
import 'workout_view_model.dart';

class ExerciseDetailScreen extends StatelessWidget {
  final Exercise exercise;

  const ExerciseDetailScreen({super.key, required this.exercise});

  void _addToWorkout(BuildContext context) {
    final active = context.read<ActiveWorkoutViewModel>();
    final title = active.addToSession(exercise);
    if (title != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Added to $title')));
    } else {
      openActiveWorkout(context, active, firstExercise: exercise);
    }
  }

  void _askSubstitute(BuildContext context) {
    context.read<AppState>().setNavIndex(3);
    context.read<AICoachViewModel>().sendMessage(
        'Suggest a substitute for ${exercise.name}. Keep similar muscle targets.');
    Navigator.of(context).popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.read<WorkoutViewModel>();
    final k = context.kinetic;
    final e = exercise;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          return Stack(
            children: [
              ListView(
                padding: EdgeInsets.only(bottom: 100 + bottomInset),
                children: [
                  _Media(exercise: e, controller: controller),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(e.name,
                                      style: KineticTypography.headlineMd(k.textPrimary)),
                                  const SizedBox(height: 2),
                                  Text('${e.movementType} · ${e.equipment}',
                                      style: KineticTypography.bodySm(k.textSecondary)),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            StatusPill.tinted(
                              e.difficulty.label,
                              tint: k.fitnessGreen,
                              textColor: k.greenText,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final m in e.primaryMuscles) _MuscleBadge(label: m, primary: true),
                            for (final m in e.secondaryMuscles)
                              _MuscleBadge(label: '$m · secondary', primary: false),
                          ],
                        ),
                        const SizedBox(height: 16),
                        KineticCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SectionLabel('How to do it'),
                              const SizedBox(height: 12),
                              for (var i = 0; i < e.steps.length; i++)
                                Padding(
                                  padding: EdgeInsets.only(
                                      bottom: i == e.steps.length - 1 ? 0 : 12),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 24,
                                        height: 24,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: k.surfaceElevated,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Text('${i + 1}',
                                            style: KineticTypography.labelSm(k.greenText)),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(e.steps[i],
                                            style: KineticTypography.bodyMd(k.textPrimary)),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        _NoteCard(
                          icon: Icons.warning_amber_rounded,
                          iconColor: k.coralText,
                          title: 'Common form breakdown',
                          body: e.commonMistake,
                        ),
                        const SizedBox(height: 12),
                        _NoteCard(
                          icon: Icons.verified_user_outlined,
                          iconColor: k.greenText,
                          title: 'Safety tip',
                          body: e.safetyTip,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + bottomInset),
                  decoration: BoxDecoration(
                    color: k.glassOverlay,
                    border: Border(top: BorderSide(color: k.innerBorder)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: KineticPrimaryButton(
                          label: 'AI substitute',
                          icon: Icons.auto_awesome,
                          secondary: true,
                          onPressed: () => _askSubstitute(context),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: KineticPrimaryButton(
                          label: 'Add to workout',
                          onPressed: () => _addToWorkout(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Media extends StatelessWidget {
  final Exercise exercise;
  final WorkoutViewModel controller;

  const _Media({required this.exercise, required this.controller});

  @override
  Widget build(BuildContext context) {
    final k = context.kinetic;
    final saved = controller.isExerciseSaved(exercise.id);
    final top = MediaQuery.paddingOf(context).top;
    final scrim = Colors.black.withValues(alpha: 0.35);

    Widget placeholder() => Container(
          color: Color.alphaBlend(k.fitnessGreen.withValues(alpha: 0.12), k.surface),
          alignment: Alignment.center,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(exercise.icon, size: 80, color: k.fitnessGreen.withValues(alpha: 0.5)),
              const SizedBox(height: 8),
              Text('Demo photo and video are not added yet',
                  style: KineticTypography.bodySm(k.textSecondary)),
            ],
          ),
        );

    return SizedBox(
      height: 220 + top,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (exercise.imageUrl != null)
            Image.network(
              exercise.imageUrl!,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => placeholder(),
            )
          else
            placeholder(),
          Positioned(
            top: top + 4,
            left: 12,
            right: 12,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                RoundIconButton(
                  icon: Icons.arrow_back,
                  tooltip: 'Back',
                  background: scrim,
                  iconColor: Colors.white,
                  bordered: false,
                  onPressed: () => Navigator.of(context).pop(),
                ),
                RoundIconButton(
                  icon: saved ? Icons.bookmark : Icons.bookmark_border,
                  tooltip: saved ? 'Remove bookmark' : 'Bookmark exercise',
                  background: scrim,
                  iconColor: Colors.white,
                  bordered: false,
                  onPressed: () => controller.toggleSavedExercise(exercise.id),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MuscleBadge extends StatelessWidget {
  final String label;
  final bool primary;

  const _MuscleBadge({required this.label, required this.primary});

  @override
  Widget build(BuildContext context) {
    final k = context.kinetic;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: primary ? k.fitnessGreen : k.surfaceElevated,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: KineticTypography.labelSm(
            primary ? k.onFitnessGreen : k.textSecondary),
      ),
    );
  }
}

class _NoteCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String body;

  const _NoteCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    final k = context.kinetic;
    return KineticCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: iconColor),
              const SizedBox(width: 6),
              Text(title, style: KineticTypography.labelLg(iconColor)),
            ],
          ),
          const SizedBox(height: 6),
          Text(body, style: KineticTypography.bodyMd(k.textSecondary)),
        ],
      ),
    );
  }
}
