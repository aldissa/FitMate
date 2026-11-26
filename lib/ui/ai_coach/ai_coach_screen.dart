import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/models/ai_models.dart';
import '../core/theme/kinetic_theme.dart';
import '../core/widgets/kinetic_card.dart';
import '../core/widgets/kinetic_widgets.dart';
import '../fitness_tips/fitness_tips_screen.dart';
import 'ai_coach_view_model.dart';

class AiCoachScreen extends StatefulWidget {
  final bool keyboardOpen;

  const AiCoachScreen({
    super.key,
    this.keyboardOpen = false,
  });

  @override
  State<AiCoachScreen> createState() => _AiCoachScreenState();
}

class _AiCoachScreenState extends State<AiCoachScreen> {
  final TextEditingController _input = TextEditingController();

  static const _shortcuts = [
    (label: 'Workout plan', prompt: 'Build me a workout plan for this week'),
    (label: 'Nutrition', prompt: 'What should I eat to hit my protein target?'),
    (
      label: 'Substitute',
      prompt: 'Can you swap Barbell Squats? My lower back is feeling tight today.'
    ),
  ];

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _send(String text) {
    if (text.trim().isEmpty) return;
    context.read<AICoachViewModel>().sendMessage(text);
    _input.clear();
  }

  void _openTips() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const FitnessTipsScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.read<AICoachViewModel>();
    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) => _buildContent(context, vm),
    );
  }

  Widget _buildContent(BuildContext context, AICoachViewModel c) {
    final k = context.kinetic;
    final msgs = c.messages.reversed.toList();
    final count = msgs.length + (c.isCoachTyping ? 1 : 0);
    final maxBubble = MediaQuery.sizeOf(context).width * 0.85;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: k.fitnessGreen.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.auto_awesome, size: 20, color: k.greenText),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('FitMate AI Coach',
                        style: KineticTypography.titleMd(k.textPrimary)
                            .copyWith(fontWeight: FontWeight.w700)),
                    Text('Educational guidance · Not medical advice',
                        style: KineticTypography.bodySm(k.textSecondary)),
                  ],
                ),
              ),
              RoundIconButton(
                icon: Icons.lightbulb_outline,
                tooltip: 'Fitness tips and AI plan',
                onPressed: _openTips,
              ),
            ],
          ),
        ),
        SizedBox(
          height: 36,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: _shortcuts.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final s = _shortcuts[i];
              return Semantics(
                button: true,
                label: s.label,
                excludeSemantics: true,
                child: GestureDetector(
                  onTap: () => c.sendMessage(s.prompt),
                  child: Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: k.surface,
                      borderRadius: BorderRadius.circular(KineticTheme.radiusPill),
                      border: Border.all(color: k.innerBorder),
                    ),
                    child: Text(s.label, style: KineticTypography.labelLg(k.textPrimary)),
                  ),
                ),
              );
            },
          ),
        ),
        Expanded(
          child: ListView.builder(
            reverse: true,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            itemCount: count,
            itemBuilder: (context, i) {
              if (c.isCoachTyping) {
                if (i == 0) {
                  return const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: Align(alignment: Alignment.centerLeft, child: _TypingBubble()),
                  );
                }
                i -= 1;
              }
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _Bubble(
                  message: msgs[i],
                  controller: c,
                  maxWidth: maxBubble,
                  onOpenPlan: _openTips,
                ),
              );
            },
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(16, 4, 16, widget.keyboardOpen ? 12 : 100),
          child: Container(
            height: 52,
            padding: const EdgeInsets.fromLTRB(16, 0, 8, 0),
            decoration: BoxDecoration(
              color: k.surface,
              borderRadius: BorderRadius.circular(KineticTheme.radiusPill),
              border: Border.all(color: k.innerBorder),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _input,
                    textInputAction: TextInputAction.send,
                    onSubmitted: _send,
                    style: KineticTypography.bodyMd(k.textPrimary),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Ask about training, food or recovery',
                      hintStyle: KineticTypography.bodyMd(k.textSecondary),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Send message',
                  onPressed: () => _send(_input.text),
                  style: IconButton.styleFrom(
                    backgroundColor: k.fitnessGreen,
                    fixedSize: const Size(40, 40),
                  ),
                  icon: Icon(Icons.send_rounded, size: 18, color: k.onFitnessGreen),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Bubble extends StatelessWidget {
  final ChatMessage message;
  final AICoachViewModel controller;
  final double maxWidth;
  final VoidCallback onOpenPlan;

  const _Bubble({
    required this.message,
    required this.controller,
    required this.maxWidth,
    required this.onOpenPlan,
  });

  @override
  Widget build(BuildContext context) {
    final k = context.kinetic;
    final m = message;

    if (m.fromUser) {
      return Align(
        alignment: Alignment.centerRight,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: k.fitnessGreen,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
                bottomLeft: Radius.circular(18),
                bottomRight: Radius.circular(4),
              ),
            ),
            child: Text(m.text,
                style: KineticTypography.bodyMd(k.onFitnessGreen)
                    .copyWith(fontWeight: FontWeight.w500)),
          ),
        ),
      );
    }

    final saved = controller.isMessageSaved(m.id);
    final scheduled = controller.isMessageScheduled(m.id);

    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: k.surface,
            border: Border.all(color: k.innerBorder),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(18),
              topRight: Radius.circular(18),
              bottomLeft: Radius.circular(4),
              bottomRight: Radius.circular(18),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(m.text, style: KineticTypography.bodyMd(k.textPrimary)),
              if (m.suggestions.isNotEmpty) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: k.surfaceElevated,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = 0; i < m.suggestions.length; i++)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text('${i + 1}. ${m.suggestions[i].name}',
                                    style: KineticTypography.labelLg(k.textPrimary)),
                              ),
                              Flexible(
                                child: Text(m.suggestions[i].tag,
                                    textAlign: TextAlign.right,
                                    style: KineticTypography.labelSm(k.greenText)),
                              ),
                            ],
                          ),
                        ),
                      Row(
                        children: [
                          Expanded(
                            child: KineticPrimaryButton(
                              label: saved ? 'Saved' : 'Save',
                              secondary: true,
                              height: 40,
                              onPressed: () => controller.toggleSavedMessage(m.id),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: KineticPrimaryButton(
                              label: scheduled ? 'Added' : 'Add to tasks',
                              height: 40,
                              onPressed: () {
                                controller.addSuggestionToTasks(m);
                                if (!scheduled) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Added to your checklist')),
                                  );
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
              if (m.offersPlan) ...[
                const SizedBox(height: 10),
                KineticPrimaryButton(
                  label: 'Review plan',
                  icon: Icons.calendar_month_outlined,
                  height: 40,
                  onPressed: onOpenPlan,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TypingBubble extends StatefulWidget {
  const _TypingBubble();

  @override
  State<_TypingBubble> createState() => _TypingBubbleState();
}

class _TypingBubbleState extends State<_TypingBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  )..repeat();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final k = context.kinetic;
    final still = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      label: 'Coach is typing',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: k.surface,
          border: Border.all(color: k.innerBorder),
          borderRadius: BorderRadius.circular(KineticTheme.radiusPill),
        ),
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (context, _) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < 3; i++)
                  Container(
                    width: 6,
                    height: 6,
                    margin: EdgeInsets.only(right: i == 2 ? 0 : 4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: k.fitnessGreen.withValues(
                        alpha: still
                            ? 0.7
                            : 0.3 +
                                0.7 *
                                    (0.5 +
                                        0.5 *
                                            math.sin(2 * math.pi * (_ctrl.value - i * 0.15))),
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
