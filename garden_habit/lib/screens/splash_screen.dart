import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../services/app_settings.dart';
import '../state/garden_controller.dart';
import '../theme/app_routes.dart';
import '../widgets/plant_painter.dart';
import 'garden_screen.dart';
import 'onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.controller,
    required this.settings,
    required this.onboardingComplete,
  });

  final GardenController controller;
  final AppSettings settings;
  final bool onboardingComplete;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animation = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );

  late final Animation<double> _growth = CurvedAnimation(
    parent: _animation,
    curve: const Interval(0.0, 0.7, curve: Curves.easeOutCubic),
  );

  late final Animation<double> _titleFade = CurvedAnimation(
    parent: _animation,
    curve: const Interval(0.55, 1.0, curve: Curves.easeOut),
  );

  @override
  void initState() {
    super.initState();
    // Wait for the first frame so MediaQuery is available for reduced motion.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _run();
    });
  }

  Future<void> _run() async {
    if (MediaQuery.disableAnimationsOf(context)) {
      _animation.value = 1;
    } else {
      await _animation.forward();
    }
    // Brief hold so the brand is readable before we move on.
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;

    final destination = widget.onboardingComplete
        ? GardenScreen(
            controller: widget.controller,
            settings: widget.settings,
          )
        : OnboardingScreen(
            controller: widget.controller,
            settings: widget.settings,
          );
    Navigator.of(context).pushReplacement(fadeRoute(destination));
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              scheme.primaryContainer,
              scheme.surface,
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedBuilder(
                animation: _growth,
                builder: (context, _) {
                  final stage = _growth.value < 0.2
                      ? GrowthStage.seed
                      : _growth.value < 0.5
                          ? GrowthStage.sprout
                          : GrowthStage.young;
                  return SizedBox(
                    width: 220,
                    height: 220,
                    child: CustomPaint(
                      painter: PlantPainter(
                        stage: stage,
                        vitality: 1,
                        accent: scheme.tertiary,
                        growth: _growth.value,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
              FadeTransition(
                opacity: _titleFade,
                child: Column(
                  children: [
                    Text(
                      'Habit Garden',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Grow your habits, one day at a time',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
