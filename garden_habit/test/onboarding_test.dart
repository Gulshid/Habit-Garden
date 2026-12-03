import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_garden/screens/onboarding_screen.dart';
import 'package:habit_garden/services/app_settings.dart';
import 'package:habit_garden/services/habit_repository.dart';
import 'package:habit_garden/state/garden_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('onboarding walks through all pages and shows final CTA',
      (tester) async {
    final controller = GardenController(repository: HabitRepository());
    final settings = AppSettings();

    await tester.pumpWidget(MaterialApp(
      home: OnboardingScreen(controller: controller, settings: settings),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Plant your habits'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);

    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
    }

    expect(find.text('Watch your garden bloom'), findsOneWidget);
    expect(find.text('Start my garden'), findsOneWidget);
  });

  testWidgets('skip is hidden on the final page', (tester) async {
    final controller = GardenController(repository: HabitRepository());
    await tester.pumpWidget(MaterialApp(
      home: OnboardingScreen(controller: controller, settings: AppSettings()),
    ));
    await tester.pumpAndSettle();

    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
    }
    final skip = tester.widget<AnimatedOpacity>(find.ancestor(
      of: find.text('Skip'),
      matching: find.byType(AnimatedOpacity),
    ));
    expect(skip.opacity, 0);
  });
}
