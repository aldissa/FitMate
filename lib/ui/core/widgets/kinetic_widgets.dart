import 'package:flutter/material.dart';
import '../theme/kinetic_theme.dart';

/// Small uppercase caption used above groups of content.
class SectionLabel extends StatelessWidget {
  final String text;
  final Color? color;

  const SectionLabel(this.text, {super.key, this.color});

  @override
  Widget build(BuildContext context) {
    final k = context.kinetic;
    return Text(
      text.toUpperCase(),
      style: KineticTypography.labelSm(color ?? k.textSecondary),
    );
  }
}

/// Fully rounded status/label pill.
class StatusPill extends StatelessWidget {
  final String label;
  final Color background;
  final Color foreground;

  const StatusPill({
    super.key,
    required this.label,
    required this.background,
    required this.foreground,
  });

  /// Solid Fitness Green pill with dark text.
  factory StatusPill.filled(BuildContext context, String label) {
    final k = context.kinetic;
    return StatusPill(
      label: label,
      background: k.fitnessGreen,
      foreground: k.onFitnessGreen,
    );
  }

  /// Tinted pill: `tint` at low alpha behind `textColor`.
  factory StatusPill.tinted(
    String label, {
    required Color tint,
    required Color textColor,
  }) {
    return StatusPill(
      label: label,
      background: tint.withValues(alpha: 0.2),
      foreground: textColor,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(KineticTheme.radiusPill),
      ),
      child: Text(label, style: KineticTypography.labelSm(foreground)),
    );
  }
}

/// 44dp circular icon button with the 1px hairline border.
class RoundIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final Color? background;
  final Color? iconColor;
  final bool bordered;

  const RoundIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.background,
    this.iconColor,
    this.bordered = true,
  });

  @override
  Widget build(BuildContext context) {
    final k = context.kinetic;
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      style: IconButton.styleFrom(
        fixedSize: const Size(44, 44),
        backgroundColor: background ?? k.surface,
        shape: CircleBorder(
          side: bordered ? BorderSide(color: k.innerBorder) : BorderSide.none,
        ),
      ),
      icon: Icon(icon, size: 22, color: iconColor ?? k.textPrimary),
    );
  }
}

/// Rounded linear gauge that animates to its new value.
class KineticProgressBar extends StatelessWidget {
  final double value;
  final Color color;
  final double height;
  final Color? trackColor;

  const KineticProgressBar({
    super.key,
    required this.value,
    required this.color,
    this.height = 8,
    this.trackColor,
  });

  @override
  Widget build(BuildContext context) {
    final k = context.kinetic;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: value.clamp(0.0, 1.0)),
      duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(KineticTheme.radiusPill),
          child: LinearProgressIndicator(
            value: v,
            minHeight: height,
            backgroundColor: trackColor ?? k.surfaceElevated,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        );
      },
    );
  }
}

/// Inline hint used when a list has nothing to show.
class EmptyHint extends StatelessWidget {
  final String message;

  const EmptyHint(this.message, {super.key});

  @override
  Widget build(BuildContext context) {
    final k = context.kinetic;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 8),
      child: Center(
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: KineticTypography.bodyMd(k.textSecondary),
        ),
      ),
    );
  }
}
