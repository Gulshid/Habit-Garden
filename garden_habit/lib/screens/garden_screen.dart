import 'package:flutter/material.dart';

import '../state/garden_controller.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/plant_card.dart';
import 'habit_detail_screen.dart';

class GardenScreen extends StatelessWidget {
  const GardenScreen({super.key, required this.controller});

  final GardenController controller;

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
              const SliverAppBar.large(title: Text('Habit Garden')),
              if (habits.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _EmptyGarden(
                    onAdd: () => showAddHabitSheet(context, controller),
                  ),
                )
              else ...[
                SliverToBoxAdapter(child: _DailySummary(controller: controller)),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  sliver: SliverGrid.builder(
                    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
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
                        onTap: () => _openDetail(context, habit.id),
                        onLongPress: () => _confirmDelete(context, habit.id, habit.name),
                        onToggle: () => controller.toggleToday(habit.id),
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => showAddHabitSheet(context, controller),
            icon: const Icon(Icons.add),
            label: const Text('New habit'),
          ),
        );
      },
    );
  }

  void _openDetail(BuildContext context, String habitId) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => HabitDetailScreen(controller: controller, habitId: habitId),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, String id, String name) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Remove "$name"?'),
        content: const Text('This plant and its history will be permanently deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.deleteHabit(id);
    }
  }
}

class _DailySummary extends StatelessWidget {
  const _DailySummary({required this.controller});

  final GardenController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = controller.habits.length;
    final done = controller.wateredToday;
    final complete = total > 0 && done == total;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Card(
        color: theme.colorScheme.primaryContainer,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                complete ? 'Your garden is thriving today' : '$done of $total plants watered today',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onPrimaryContainer,
                ),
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
