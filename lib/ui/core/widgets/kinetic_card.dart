import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/kinetic_theme.dart';

class KineticCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool elevated;
  final bool glassmorphic;
  final VoidCallback? onTap;
  final Color? color;

  const KineticCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.elevated = false,
    this.glassmorphic = false,
    this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final k = context.kinetic;
    final bgColor = color ??
        (glassmorphic
            ? k.glassOverlay
            : (elevated ? k.surfaceElevated : k.surface));

    Widget content = Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(KineticTheme.radiusCard),
        border: Border.all(color: k.innerBorder, width: 1.0),
      ),
      child: child,
    );

    if (glassmorphic) {
      content = ClipRRect(
        borderRadius: BorderRadius.circular(KineticTheme.radiusCard),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: content,
        ),
      );
    }

    if (onTap != null) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: content,
      );
    }
    return content;
  }
}

/// Pill button. 52dp by default; scales to 0.98 while pressed.
class KineticPrimaryButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onPressed;
  final bool secondary;
  final double height;

  const KineticPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.secondary = false,
    this.height = 52,
  });

  @override
  State<KineticPrimaryButton> createState() => _KineticPrimaryButtonState();
}

class _KineticPrimaryButtonState extends State<KineticPrimaryButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final k = context.kinetic;
    final fg = widget.secondary ? k.textPrimary : k.onFitnessGreen;
    return Semantics(
      button: true,
      label: widget.label,
      excludeSemantics: true,
      onTap: widget.onPressed,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) {
          setState(() => _pressed = false);
          widget.onPressed();
        },
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedScale(
          scale: _pressed ? 0.98 : 1.0,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOutCubic,
          child: Container(
            height: widget.height,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: widget.secondary ? k.surfaceElevated : k.fitnessGreen,
              borderRadius: BorderRadius.circular(KineticTheme.radiusPill),
              border: widget.secondary
                  ? Border.all(color: k.innerBorder, width: 1)
                  : null,
              boxShadow: widget.secondary
                  ? null
                  : [
                      BoxShadow(
                        color: k.fitnessGreen.withValues(alpha: 0.25),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                        spreadRadius: -4,
                      ),
                    ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.icon != null) ...[
                  Icon(widget.icon, size: 20, color: fg),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    widget.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: KineticTypography.labelLg(fg).copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
