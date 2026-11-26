import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/models/ai_models.dart';
import '../../domain/models/fitness_tip.dart';
import '../../domain/models/workout_schedule.dart';
import '../ai_coach/ai_coach_view_model.dart';
import '../core/theme/kinetic_theme.dart';
import '../core/widgets/kinetic_card.dart';
import '../core/widgets/kinetic_widgets.dart';
import 'fitness_tips_view_model.dart';

class FitnessTipsScreen extends StatefulWidget {
  const FitnessTipsScreen({super.key});

  @override
  State<FitnessTipsScreen> createState() => _FitnessTipsScreenState();
}

class _FitnessTipsScreenState extends State<FitnessTipsScreen> {

  void _openTip(FitnessTip tip) {
    final k = context.kinetic;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: k.surfaceElevated,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.75,
        maxChildSize: 0.95,
        builder: (_, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: StatusPill.tinted(tip.category,
                  tint: k.fitnessGreen, textColor: k.greenText),
            ),
            const SizedBox(height: 12),
            Text(tip.title, style: KineticTypography.headlineMd(k.textPrimary)),
            const SizedBox(height: 16),
            Text(tip.content,
                style: KineticTypography.bodyLg(k.textPrimary).copyWith(height: 1.55)),
          ],
        ),
      ),
    );
  }

  void _openEditSheet() {
    final k = context.kinetic;
    final c = context.read<AICoachViewModel>();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: k.surfaceElevated,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => ListenableBuilder(
        listenable: c,
        builder: (ctx, _) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Edit plan', style: KineticTypography.titleLg(k.textPrimary)),
                const SizedBox(height: 4),
                Text('Untick the days you want to skip.',
                    style: KineticTypography.bodySm(k.textSecondary)),
                const SizedBox(height: 8),
                for (var i = 0; i < c.plan.length; i++)
                  CheckboxListTile(
                    value: c.plan[i].included,
                    onChanged: (v) => c.togglePlanDay(i, v ?? true),
                    controlAffinity: ListTileControlAffinity.leading,
                    activeColor: k.fitnessGreen,
                    checkColor: k.onFitnessGreen,
                    contentPadding: EdgeInsets.zero,
                    title: Text('${c.plan[i].day} · ${c.plan[i].title}',
                        style: KineticTypography.labelLg(k.textPrimary)),
                    subtitle: Text('${c.plan[i].minutes} min',
                        style: KineticTypography.bodySm(k.textSecondary)),
                  ),
                const SizedBox(height: 8),
                KineticPrimaryButton(
                  label: 'Done',
                  onPressed: () => Navigator.of(ctx).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final k = context.kinetic;
    final c = context.read<AICoachViewModel>();
    final tipsVm = context.read<FitnessTipsViewModel>();

    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([c, tipsVm]),
          builder: (context, _) {
            final tips = tipsVm.visibleTips;
            final categories = tipsVm.categories;
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                Row(
                  children: [
                    RoundIconButton(
                      icon: Icons.arrow_back,
                      tooltip: 'Back',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text('Tips & plan',
                          style: KineticTypography.titleLg(k.textPrimary)),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _PlanCard(controller: c, onEdit: _openEditSheet),
                const SizedBox(height: 24),
                const SectionLabel('Fitness tips'),
                const SizedBox(height: 8),
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, i) {
                      final label = categories[i];
                      final active = label == tipsVm.selectedCategory;
                      return GestureDetector(
                        onTap: () => tipsVm.setCategory(label),
                        child: Container(
                          height: 36,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: active ? k.fitnessGreen : k.surface,
                            borderRadius:
                                BorderRadius.circular(KineticTheme.radiusPill),
                            border: Border.all(
                                color: active ? k.fitnessGreen : k.innerBorder),
                          ),
                          child: Text(label,
                              style: KineticTypography.labelLg(
                                  active ? k.onFitnessGreen : k.textPrimary)),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                if (tipsVm.isLoading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (tipsVm.error != null)
                  Column(
                    children: [
                      EmptyHint(tipsVm.error!),
                      KineticPrimaryButton(
                        label: 'Try again',
                        height: 44,
                        onPressed: tipsVm.load,
                      ),
                    ],
                  )
                else if (tips.isEmpty)
                  const EmptyHint('No tips in this category yet.')
                else
                  for (final t in tips)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: KineticCard(
                        onTap: () => _openTip(t),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            StatusPill.tinted(t.category,
                                tint: k.fitnessGreen, textColor: k.greenText),
                            const SizedBox(height: 8),
                            Text(t.title,
                                style: KineticTypography.titleMd(k.textPrimary)),
                            const SizedBox(height: 4),
                            Text(t.description,
                                style: KineticTypography.bodySm(k.textSecondary)),
                          ],
                        ),
                      ),
                    ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  final AICoachViewModel controller;
  final VoidCallback onEdit;

  const _PlanCard({required this.controller, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    final k = context.kinetic;
    final c = controller;
    final approved = c.planStatus == AiPlanStatus.approved;
    final days = c.plan.where((d) => d.included).toList();

    if (c.isLoading) {
      return const KineticCard(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 16),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }
    if (c.error != null) {
      return KineticCard(
        child: Column(
          children: [
            EmptyHint(c.error!),
            KineticPrimaryButton(
              label: 'Try again',
              height: 44,
              onPressed: c.load,
            ),
          ],
        ),
      );
    }

    return KineticCard(
      elevated: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.calendar_month_outlined, size: 20, color: k.greenText),
              const SizedBox(width: 6),
              Expanded(
                child: Text('AI 7-day plan',
                    style: KineticTypography.labelLg(k.textPrimary)),
              ),
              approved
                  ? StatusPill.tinted(c.planStatus.label,
                      tint: k.fitnessGreen, textColor: k.greenText)
                  : StatusPill.tinted(c.planStatus.label,
                      tint: k.calorieCoral, textColor: k.coralText),
            ],
          ),
          const SizedBox(height: 12),
          if (days.isEmpty)
            const EmptyHint('All days are skipped. Edit the plan to add some back.')
          else
            for (final d in days)
              Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: k.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 40,
                      child: Text(d.day, style: KineticTypography.labelLg(k.textPrimary)),
                    ),
                    Expanded(
                      child: Text(d.title,
                          style: KineticTypography.bodyMd(k.textSecondary)),
                    ),
                    Text('${d.minutes} min',
                        style: KineticTypography.labelMd(
                                d.category == WorkoutCategory.strength
                                    ? k.greenText
                                    : k.blueText)
                            .copyWith(fontFeatures: KineticTypography.tabular)),
                  ],
                ),
              ),
          const SizedBox(height: 8),
          if (approved)
            Text('Added to your schedule on the Workout tab.',
                style: KineticTypography.bodySm(k.textSecondary))
          else ...[
            Row(
              children: [
                Expanded(
                  child: KineticPrimaryButton(
                    label: 'Edit',
                    secondary: true,
                    height: 44,
                    onPressed: onEdit,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: KineticPrimaryButton(
                    label: 'Approve',
                    height: 44,
                    onPressed: days.isEmpty ? () {} : c.approvePlan,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('The AI never changes your active schedule without your approval.',
                style: KineticTypography.bodySm(k.textSecondary)),
          ],
        ],
      ),
    );
  }
}
