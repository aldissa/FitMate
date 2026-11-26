import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/async_body.dart';
import '../core/theme/kinetic_theme.dart';
import '../core/widgets/kinetic_widgets.dart';
import '../core/widgets/task_tile.dart';
import 'checklist_view_model.dart';

class ChecklistScreen extends StatelessWidget {
  const ChecklistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.read<ChecklistViewModel>();
    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) => AsyncBody(
        isLoading: vm.isLoading,
        error: vm.error,
        onRetry: vm.load,
        builder: (context) => _buildContent(context, vm),
      ),
    );
  }

  Widget _buildContent(BuildContext context, ChecklistViewModel c) {
    final k = context.kinetic;
    final total = c.tasks.length;
    final pending = c.pendingTasks;
    final done = c.completedTasks;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Daily protocol',
                  style: KineticTypography.headlineMd(k.textPrimary)),
            ),
            StatusPill.tinted(
              '${done.length} of $total done',
              tint: k.fitnessGreen,
              textColor: k.greenText,
            ),
          ],
        ),
        const SizedBox(height: 12),
        KineticProgressBar(
          value: total == 0 ? 0 : done.length / total,
          color: k.fitnessGreen,
        ),
        const SizedBox(height: 20),
        const SectionLabel('To do'),
        const SizedBox(height: 8),
        if (pending.isEmpty)
          const EmptyHint('Everything is checked off for today.')
        else
          for (final t in pending)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: TaskTile(task: t, onChanged: (v) => c.toggleTask(t.id, v)),
            ),
        if (done.isNotEmpty) ...[
          const SizedBox(height: 12),
          const SectionLabel('Completed'),
          const SizedBox(height: 8),
          for (final t in done)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Opacity(
                opacity: 0.65,
                child: TaskTile(task: t, onChanged: (v) => c.toggleTask(t.id, v)),
              ),
            ),
        ],
      ],
    );
  }
}
