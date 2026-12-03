import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../services/app_settings.dart';
import '../state/garden_controller.dart';
import '../widgets/habit_actions.dart';
import '../widgets/habit_sheet.dart';
import '../widgets/plant_card.dart';
import 'habit_detail_screen.dart';
import 'insights_screen.dart';
import 'settings_screen.dart';

class GardenScreen extends StatelessWidget {
  const GardenScreen({
    super.key,
    required this.controller,
    required this.settings,
  });

  final GardenController controller;
  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final habits = controller.habits;
        final today = controller.today;

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              SliverAppBar.large(
                title: const Text('Habit Garden'),
                actions: [
                  IconButton(
                    tooltip: 'Insights',
                    icon: const Icon(Icons.insights_outlined),
                    onPressed: () => _push(
                      context,
                      InsightsScreen(controller: controller),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Settings',
                    icon: const Icon(Icons.settings_outlined),
                    onPressed: () => _push(
                      context,
                      SettingsScreen(controller: controller, settings: settings),
                    ),
                  ),
                  const SizedBox(width: 4),
                ],
              ),
              if (controller.loadFailed)
                const SliverToBoxAdapter(child: _LoadWarning()),
              if (habits.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _EmptyGarden(
                    onAdd: () => showHabitSheet(context, controller),
                  ),
                )
              else ...[
                SliverToBoxAdapter(
                  child: _SummaryCard(controller: controller),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  sliver: SliverGrid.builder(
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 220,
                      mainAxisExtent: 250,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: habits.length,
                    itemBuilder: (context, index) {
                      final habit = habits[index];
                      return PlantCard(
                        key: ValueKey(habit.id),
                        habit: habit,
                        today: today,
                        onTap: () => _push(
                          context,
                          HabitDetailScreen(
                            controller: controller,
                            habitId: habit.id,
                          ),
                        ),
                        onLongPress: () => _showActions(context, habit),
                        onToggle: () => _toggle(context, habit),
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => showHabitSheet(context, controller),
            icon: const Icon(Icons.add),
            label: const Text('New habit'),
          ),
        );
      },
    );
  }

  void _push(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  /// Waters or un-waters a habit, and celebrates when it reaches a new stage.
  Future<void> _toggle(BuildContext context, Habit habit) async {
    final wasDone = habit.isDoneOn(controller.today);
    final before = habit.stage;

    await controller.toggleToday(habit.id);

    final after = controller.habitById(habit.id);
    if (after == null || wasDone || !context.mounted) return;
    if (after.stage.index > before.index) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 3),
            content: Row(
              children: [
                const Icon(Icons.celebration_outlined, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text('${after.name} reached ${after.stage.label}'),
                ),
              ],
            ),
          ),
        );
    }
  }

  Future<void> _showActions(BuildContext context, Habit habit) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        final scheme = Theme.of(context).colorScheme;
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: const Text('Edit habit'),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  showHabitSheet(context, controller, habit: habit);
                },
              ),
              ListTile(
                leading: Icon(Icons.delete_outline, color: scheme.error),
                title: Text('Remove habit', style: TextStyle(color: scheme.error)),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  deleteHabitWithUndo(context, controller, habit);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.controller});

  final GardenController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final total = controller.habits.length;
    final done = controller.wateredToday;
    final complete = total > 0 && done == total;
    final healthPercent = (controller.gardenHealth * 100).round();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Card(
        color: scheme.primaryContainer,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      complete
                          ? 'Everything is watered today'
                          : '$done of $total watered today',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                  _HealthChip(percent: healthPercent),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: controller.dailyProgress),
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) => LinearProgressIndicator(
                    value: value,
                    minHeight: 8,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HealthChip extends StatelessWidget {
  const _HealthChip({required this.percent});

  final int percent;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: 'Garden health $percent percent',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.favorite, size: 14, color: scheme.primary),
            const SizedBox(width: 4),
            Text(
              '$percent%',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadWarning extends StatelessWidget {
  const _LoadWarning();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Card(
        color: scheme.errorContainer,
        child: ListTile(
          leading: Icon(Icons.warning_amber_rounded, color: scheme.onErrorContainer),
          title: Text(
            'Could not read saved data',
            style: TextStyle(color: scheme.onErrorContainer),
          ),
          subtitle: Text(
            "Changes won't be saved this session, so your existing data is protected. "
            'You can restore a backup from Settings.',
            style: TextStyle(color: scheme.onErrorContainer),
          ),
        ),
      ),
    );
  }
}

class _EmptyGarden extends StatelessWidget {
  const _EmptyGarden({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.eco, size: 72, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text('Your garden is empty', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Plant your first habit. Water it every day and watch it grow.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Plant a habit'),
            ),
          ],
        ),
      ),
    );
  }
}
