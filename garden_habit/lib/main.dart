import 'package:flutter/material.dart';

import 'screens/garden_screen.dart';
import 'services/habit_repository.dart';
import 'state/garden_controller.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final controller = GardenController(repository: HabitRepository());
  await controller.load();

  runApp(HabitGardenApp(controller: controller));
}

class HabitGardenApp extends StatelessWidget {
  const HabitGardenApp({super.key, required this.controller});

  final GardenController controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Habit Garden',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: GardenScreen(controller: controller),
    );
  }
}
