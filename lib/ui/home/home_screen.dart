import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/models/formatters.dart';
import '../core/app_state.dart';
import '../core/async_body.dart';
import '../core/theme/kinetic_theme.dart';
import '../core/widgets/kinetic_card.dart';
import '../core/widgets/kinetic_charts.dart';
import '../core/widgets/kinetic_rings.dart';
import '../core/widgets/kinetic_widgets.dart';
import '../core/widgets/task_tile.dart';
import '../workout/active_workout_screen.dart';
import '../workout/active_workout_view_model.dart';
import 'home_view_model.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static String _dateLabel(DateTime d) {
    const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${days[d.weekday - 1]}, ${months[d.month - 1]} ${d.day}';
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.read<HomeViewModel>();
    final app = context.read<AppState>();
    final active = context.read<ActiveWorkoutViewModel>();
    return ListenableBuilder(
      listenable: Listenable.merge([vm, app, active]),
      builder: (context, _) => AsyncBody(
        isLoading: vm.isLoading,
        error: vm.error,
        onRetry: vm.load,
        builder: (context) => _buildContent(context, vm, app, active),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    HomeViewModel c,
    AppState app,
    ActiveWorkoutViewModel active,
  ) {
    final k = context.kinetic;
    final pending = c.pendingTasks;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
      children: [
        // Header
        Row(
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: k.surfaceElevated,
                shape: BoxShape.circle,
                border: Border.all(color: k.fitnessGreen.withValues(alpha: 0.5)),
              ),
              child: Text(c.userName.substring(0, 1),
                  style: KineticTypography.titleMd(k.greenText)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Hi, ${c.userName}',
                      style: KineticTypography.titleMd(k.textPrimary)
                          .copyWith(fontWeight: FontWeight.w700)),
                  Text(_dateLabel(DateTime.now()),
                      style: KineticTypography.bodySm(k.textSecondary)),
                ],
              ),
            ),
            RoundIconButton(
              icon: app.themeMode == ThemeMode.dark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
              tooltip: 'Switch to ${app.themeMode == ThemeMode.dark ? 'light' : 'dark'} theme',
              onPressed: app.toggleThemeMode,
            ),
          ],
        ),
        const SizedBox(height: 16),

        _HeroCard(viewModel: c, active: active),
        const SizedBox(height: 12),

        // Consistency
        KineticCard(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ProgressRing(
                progress: c.consistency,
                color: k.fitnessGreen,
                label: '${(c.consistency * 100).round()}%',
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Consistency',
                        style: KineticTypography.labelLg(k.textPrimary)),
                    Text('${c.loggedDays} of ${c.plannedDays} days logged',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: KineticTypography.bodySm(k.textSecondary)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              WeeklyBars(bars: c.weekBars),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Unfinished today
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(child: SectionLabel('Unfinished today')),
            if (pending.isNotEmpty)
              TextButton(
                onPressed: () => app.setNavIndex(2),
                style: TextButton.styleFrom(
                  foregroundColor: k.greenText,
                  minimumSize: const Size(48, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                child: Text('See all (${pending.length})',
                    style: KineticTypography.labelMd(k.greenText)),
              ),
          ],
        ),
        if (pending.isEmpty)
          const EmptyHint('Everything is checked off for today.')
        else
          for (final t in pending.take(3))
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: TaskTile(task: t, onChanged: (v) => c.toggleTask(t.id, v)),
            ),
        const SizedBox(height: 12),

        // Calories
        KineticCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.local_fire_department_outlined,
                      size: 20, color: k.coralText),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text('Calories',
                        style: KineticTypography.labelLg(k.textPrimary)),
                  ),
                  Text(
                    '${formatNumber(c.calorieIntake)} / ${formatNumber(c.calorieTarget)} kcal',
                    style: KineticTypography.labelMd(k.textSecondary)
                        .copyWith(fontFeatures: KineticTypography.tabular),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              KineticProgressBar(
                value: c.calorieIntake / c.calorieTarget,
                color: k.calorieCoral,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _MacroCell(label: 'Carbs', grams: c.carbsGrams)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _MacroCell(
                      label: 'Protein',
                      grams: c.proteinGrams,
                      valueColor: k.coralText,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: _MacroCell(label: 'Fat', grams: c.fatGrams)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Recovery
        KineticCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.bedtime_outlined, size: 20, color: k.blueText),
                  const SizedBox(width: 6),
                  Text('Recovery', style: KineticTypography.labelLg(k.textPrimary)),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _Stat(label: 'Sleep', value: '${c.sleepHours} h', color: k.blueText),
                  ),
                  Expanded(
                    child: _Stat(
                      label: 'Hydration',
                      value:
                          '${c.hydrationLiters} / ${c.hydrationTargetLiters} L',
                      color: k.blueText,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              KineticProgressBar(
                value: c.hydrationLiters / c.hydrationTargetLiters,
                color: k.hydrationBlue,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // AI shortcut
        KineticCard(
          color: Color.alphaBlend(
              k.fitnessGreen.withValues(alpha: 0.10), k.surface),
          padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
          child: Row(
            children: [
              Icon(Icons.auto_awesome, size: 20, color: k.greenText),
              const SizedBox(width: 10),
              Expanded(
                child: Text('Need a swap or a quick plan?',
                    style: KineticTypography.labelLg(k.textPrimary)),
              ),
              KineticPrimaryButton(
                label: 'Ask AI',
                height: 40,
                onPressed: () => app.setNavIndex(3),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  final HomeViewModel viewModel;
  final ActiveWorkoutViewModel active;

  const _HeroCard({required this.viewModel, required this.active});

  @override
  Widget build(BuildContext context) {
    final k = context.kinetic;
    final today = viewModel.todayWorkout;
    final tint = Color.alphaBlend(k.fitnessGreen.withValues(alpha: 0.14), k.surface);

    return Container(
      height: 164,
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: tint,
        borderRadius: BorderRadius.circular(KineticTheme.radiusCard),
        border: Border.all(color: k.innerBorder),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -18,
            top: -10,
            child: Icon(Icons.fitness_center,
                size: 132, color: k.fitnessGreen.withValues(alpha: 0.10)),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionLabel(
                        today == null ? 'Today' : "Today's protocol",
                        color: k.greenText,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        today?.title ?? 'All sessions done',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: KineticTypography.headlineMd(k.textPrimary),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        today == null
                            ? 'Rest up. Your next workout is on the Workout tab.'
                            : '${today.durationMinutes} min · ${today.kcal} kcal · ${today.level}',
                        style: KineticTypography.bodySm(k.textSecondary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                if (today != null)
                  Semantics(
                    button: true,
                    label: active.hasSession
                        ? 'Resume ${today.title}'
                        : 'Start ${today.title}',
                    excludeSemantics: true,
                    child: GestureDetector(
                      onTap: () => openActiveWorkout(
                        context,
                        active,
                        schedule: today,
                      ),
                      child: Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: k.fitnessGreen,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: k.fitnessGreen.withValues(alpha: 0.25),
                              blurRadius: 24,
                              offset: const Offset(0, 8),
                              spreadRadius: -4,
                            ),
                          ],
                        ),
                        child: Icon(Icons.play_arrow_rounded,
                            size: 30, color: k.onFitnessGreen),
                      ),
                    ),
                  )
                else
                  Icon(Icons.check_circle, size: 40, color: k.greenText),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MacroCell extends StatelessWidget {
  final String label;
  final int grams;
  final Color? valueColor;

  const _MacroCell({required this.label, required this.grams, this.valueColor});

  @override
  Widget build(BuildContext context) {
    final k = context.kinetic;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: k.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(label, style: KineticTypography.bodySm(k.textSecondary)),
          const SizedBox(height: 2),
          Text('$grams g',
              style: KineticTypography.labelLg(valueColor ?? k.textPrimary)
                  .copyWith(fontFeatures: KineticTypography.tabular)),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _Stat({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    final k = context.kinetic;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: KineticTypography.bodySm(k.textSecondary)),
        const SizedBox(height: 2),
        Text(value,
            style: KineticTypography.titleMd(color)
                .copyWith(fontFeatures: KineticTypography.tabular)),
      ],
    );
  }
}
