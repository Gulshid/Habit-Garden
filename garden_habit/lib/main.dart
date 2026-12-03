import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/splash_screen.dart';
import 'services/app_settings.dart';
import 'services/habit_repository.dart';
import 'state/garden_controller.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final settings = AppSettings();
  final controller = GardenController(repository: HabitRepository());

  // Load everything before the first frame so the splash never flashes
  // an empty state.
  await controller.load();
  final onboardingComplete = await settings.hasCompletedOnboarding();

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarBrightness: Brightness.light,
    statusBarIconBrightness: Brightness.dark,
  ));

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
    return MaterialApp(
      title: 'Habit Garden',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: SplashScreen(
        controller: controller,
        settings: settings,
        onboardingComplete: onboardingComplete,
      ),
    );
  }
}
