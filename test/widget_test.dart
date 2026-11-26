import 'package:fit_mate/app.dart';
import 'package:fit_mate/config/dependencies.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('FitMate loads Home and shows the four tabs', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MultiProvider(providers: providers, child: const FitMateApp()),
    );
    // Let the simulated server delays (Future.delayed) finish.
    await tester.pump(const Duration(seconds: 2));

    expect(find.text('Home'), findsWidgets);
    expect(find.text('Workout'), findsWidgets);
    expect(find.text('Tasks'), findsWidgets);
    expect(find.text('AI Coach'), findsWidgets);
  });
}
