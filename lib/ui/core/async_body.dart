import 'package:flutter/material.dart';
import 'theme/kinetic_theme.dart';
import 'widgets/kinetic_card.dart';

/// Shows a spinner while loading, an error with retry on failure, and the
/// real content otherwise.
class AsyncBody extends StatelessWidget {
  final bool isLoading;
  final String? error;
  final VoidCallback onRetry;
  final WidgetBuilder builder;

  const AsyncBody({
    super.key,
    required this.isLoading,
    required this.error,
    required this.onRetry,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    final k = context.kinetic;
    if (isLoading) {
      return Center(child: CircularProgressIndicator(color: k.fitnessGreen));
    }
    if (error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.cloud_off_outlined, size: 36, color: k.textSecondary),
              const SizedBox(height: 8),
              Text(
                error!,
                textAlign: TextAlign.center,
                style: KineticTypography.bodyMd(k.textSecondary),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: 180,
                child: KineticPrimaryButton(
                  label: 'Try again',
                  height: 44,
                  onPressed: onRetry,
                ),
              ),
            ],
          ),
        ),
      );
    }
    return builder(context);
  }
}
