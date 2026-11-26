import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'ui/core/app_state.dart';
import 'ui/core/theme/kinetic_theme.dart';
import 'ui/shell/app_shell.dart';

class FitMateApp extends StatelessWidget {
  const FitMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.read<AppState>();
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final isDark = appState.themeMode == ThemeMode.dark;
        final overlay = (isDark
                ? SystemUiOverlayStyle.light
                : SystemUiOverlayStyle.dark)
            .copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: Colors.transparent,
        );
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: overlay,
          child: MaterialApp(
            title: 'FitMate',
            debugShowCheckedModeBanner: false,
            themeMode: appState.themeMode,
            theme: KineticTheme.buildLight(),
            darkTheme: KineticTheme.buildDark(),
            home: const AppShell(),
          ),
        );
      },
    );
  }
}
