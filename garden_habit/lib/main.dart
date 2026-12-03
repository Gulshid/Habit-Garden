import 'package:flutter/material.dart';

import 'screens/splash_screen.dart';
import 'services/app_settings.dart';
import 'services/habit_repository.dart';
import 'state/garden_controller.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final settings = AppSettings();
  final controller = GardenController(repository: HabitRepository());

  // Everything loads before the first frame so no screen flashes empty.
  await settings.load();
  await controller.load();
  final onboardingComplete = await settings.hasCompletedOnboarding();

  runApp(
    HabitGardenApp(
      controller: controller,
      settings: settings,
      onboardingComplete: onboardingComplete,
    ),
  );
}

class HabitGardenApp extends StatelessWidget {
  const HabitGardenApp({
    super.key,
    required this.controller,
    required this.settings,
    required this.onboardingComplete,
  });

  final GardenController controller;
  final AppSettings settings;
  final bool onboardingComplete;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: settings.themeMode,
      builder: (context, mode, _) {
        // Material 3 app bars already pick status bar icon colors from the
        // active theme, so no SystemChrome override is needed here.
        return MaterialApp(
          title: 'Habit Garden',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: mode,
          home: SplashScreen(
            controller: controller,
            settings: settings,
            onboardingComplete: onboardingComplete,
          ),
        );
      },
    );
  }
}
