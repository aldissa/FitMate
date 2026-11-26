import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../ai_coach/ai_coach_screen.dart';
import '../checklist/checklist_screen.dart';
import '../checklist/checklist_view_model.dart';
import '../core/app_state.dart';
import '../core/widgets/floating_nav_dock.dart';
import '../home/home_screen.dart';
import '../workout/workout_screen.dart';

/// Four-tab shell. The Tasks badge follows the checklist repository.
class AppShell extends StatelessWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.read<AppState>();
    final checklist = context.read<ChecklistViewModel>();

    return ListenableBuilder(
      listenable: Listenable.merge([app, checklist]),
      builder: (context, _) {
        final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
        final screens = [
          const HomeScreen(),
          const WorkoutScreen(),
          const ChecklistScreen(),
          AiCoachScreen(keyboardOpen: keyboardOpen),
        ];

        return Scaffold(
          extendBody: true,
          body: SafeArea(
            bottom: false,
            child: IndexedStack(index: app.navIndex, children: screens),
          ),
          bottomNavigationBar: keyboardOpen
              ? null
              : FloatingNavDock(
                  currentIndex: app.navIndex,
                  onSelect: app.setNavIndex,
                  taskBadge: checklist.pendingCount,
                ),
        );
      },
    );
  }
}
