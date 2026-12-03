import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../services/app_settings.dart';
import '../state/garden_controller.dart';
import '../theme/app_routes.dart';
import '../widgets/plant_painter.dart';
import 'garden_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.controller,
    required this.settings,
  });

  final GardenController controller;
  final AppSettings settings;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingPageData {
  const _OnboardingPageData({
    required this.title,
    required this.body,
    required this.stage,
    required this.vitality,
  });

  final String title;
  final String body;
  final GrowthStage stage;
  final double vitality;
}

const _pages = <_OnboardingPageData>[
  _OnboardingPageData(
    title: 'Plant your habits',
    body: 'Every habit you create becomes a plant that lives in your garden.',
    stage: GrowthStage.seed,
    vitality: 1,
  ),
  _OnboardingPageData(
    title: 'Water it every day',
    body: 'Complete a habit today to water it. Each return helps it grow.',
    stage: GrowthStage.young,
    vitality: 1,
  ),
  _OnboardingPageData(
    title: 'Miss a day, it wilts',
    body: 'Consistency keeps plants healthy. A wilting plant recovers as soon as you water it again.',
    stage: GrowthStage.mature,
    vitality: 0.3,
  ),
  _OnboardingPageData(
    title: 'Watch your garden bloom',
    body: 'Track streaks, weekly progress, and a 12-week history for every habit.',
    stage: GrowthStage.blooming,
    vitality: 1,
  ),
];

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  int _index = 0;

  bool get _isLast => _index == _pages.length - 1;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await widget.settings.markOnboardingComplete();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      fadeRoute(
        GardenScreen(controller: widget.controller, settings: widget.settings),
      ),
    );
  }

  void _next() {
    if (_isLast) {
      _finish();
    } else {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: scheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: AnimatedOpacity(
                opacity: _isLast ? 0 : 1,
                duration: const Duration(milliseconds: 200),
                child: TextButton(
                  onPressed: _isLast ? null : _finish,
                  child: const Text('Skip'),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) => _OnboardingPage(
                  data: _pages[i],
                  pageIndex: i,
                  activeIndex: _index,
                ),
              ),
            ),
            _PageDots(count: _pages.length, index: _index),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _next,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(_isLast ? 'Start my garden' : 'Next'),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({
    required this.data,
    required this.pageIndex,
    required this.activeIndex,
  });

  final _OnboardingPageData data;
  final int pageIndex;
  final int activeIndex;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            height: 300,
            width: 300,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 240,
                  height: 240,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: scheme.primaryContainer.withValues(alpha: 0.6),
                  ),
                ),
                // Grow the plant each time its page becomes active.
                TweenAnimationBuilder<double>(
                  key: ValueKey('growth-$pageIndex-${pageIndex == activeIndex}'),
                  tween: Tween<double>(begin: 0, end: 1),
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 900),
                  curve: Curves.easeOutCubic,
                  builder: (context, growth, _) => CustomPaint(
                    size: const Size(260, 280),
                    painter: PlantPainter(
                      stage: data.stage,
                      vitality: data.vitality,
                      accent: scheme.tertiary,
                      growth: growth,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          Text(
            data.title,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            data.body,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _PageDots extends StatelessWidget {
  const _PageDots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final active = i == index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: active ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: active ? scheme.primary : scheme.outlineVariant,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }
}
