import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/garden_controller.dart';
import '../widgets/habit_actions.dart';
import '../widgets/habit_sheet.dart';
import '../widgets/plant_painter.dart';

class HabitDetailScreen extends StatelessWidget {
  const HabitDetailScreen({
    super.key,
    required this.controller,
    required this.habitId,
  });

  final GardenController controller;
  final String habitId;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final habit = controller.habitById(habitId);
        if (habit == null) {
          // Habit was removed while this screen was open.
          return const Scaffold(body: SizedBox.shrink());
        }

        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final today = controller.today;
        final accent = Color(habit.colorValue);
        final doneToday = habit.isDoneOn(today);
        final next = habit.stage.next;
        final remaining =
            next == null ? 0 : next.requiredCompletions - habit.totalCompletions;
        final weekDone = habit.completionsIn(today, days: 7);
        final weekTracked = habit.trackedDaysIn(today, days: 7);

        return Scaffold(
          appBar: AppBar(
            title: Text(habit.name),
            actions: [
              IconButton(
                tooltip: 'Edit',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () =>
                    showHabitSheet(context, controller, habit: habit),
              ),
              IconButton(
                tooltip: 'Remove',
                icon: const Icon(Icons.delete_outline),
                onPressed: () async {
                  final deleted = await deleteHabitWithUndo(
                    context,
                    controller,
                    habit,
                  );
                  if (deleted && context.mounted) Navigator.of(context).pop();
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Hero(
                tag: 'plant-${habit.id}',
                child: SizedBox(
                  height: 240,
                  child: CustomPaint(
                    size: Size.infinite,
                    painter: PlantPainter(
                      stage: habit.stage,
                      vitality: habit.vitality(today),
                      accent: accent,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  'Health ${(habit.vitality(today) * 100).round()}%',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => controller.toggleToday(habit.id),
                style: FilledButton.styleFrom(backgroundColor: accent),
                icon: Icon(doneToday ? Icons.check_circle : Icons.water_drop),
                label: Text(doneToday ? 'Watered today' : 'Water today'),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _StatTile(
                      label: 'Current',
                      value: '${habit.currentStreak(today)}d',
                      icon: Icons.local_fire_department,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatTile(
                      label: 'Longest',
                      value: '${habit.longestStreak}d',
                      icon: Icons.emoji_events,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatTile(
                      label: 'Total',
                      value: '${habit.totalCompletions}',
                      icon: Icons.water_drop,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _SectionCard(
                title: 'This week',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: habit.completionRate(today, days: 7),
                        minHeight: 8,
                        color: accent,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$weekDone of $weekTracked days completed',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _SectionCard(
                title: habit.stage.label,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: habit.stageProgress,
                        minHeight: 8,
                        color: accent,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      next == null
                          ? 'Fully bloomed. Keep the streak alive.'
                          : '$remaining more waterings until ${next.label}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _SectionCard(
                title: 'Last 12 weeks',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _StreakCalendar(habit: habit, today: today),
                    const SizedBox(height: 12),
                    const _Legend(),
                  ],
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        );
      },
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        child: Column(
          children: [
            Icon(icon, color: theme.colorScheme.primary),
            const SizedBox(height: 6),
            Text(value, style: theme.textTheme.titleLarge),
            Text(label, style: theme.textTheme.labelMedium),
          ],
        ),
      ),
    );
  }
}

class _StreakCalendar extends StatelessWidget {
  const _StreakCalendar({required this.habit, required this.today});

  final Habit habit;
  final DateTime today;

  static const _weeks = 12;
  static const _cell = 14.0;
  static const _margin = 2.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = Color(habit.colorValue);
    final end = dateOnly(today);
    final start = addDays(end, -(_weeks * 7 - 1));
    final leading = start.weekday - 1; // Monday-first grid
    final totalCells = leading + _weeks * 7;
    final columns = (totalCells / 7).ceil();
    final createdDay = dateOnly(habit.createdAt);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      reverse: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(columns, (col) {
          return Column(
            children: List.generate(7, (row) {
              final index = col * 7 + row;
              if (index < leading || index >= totalCells) {
                return const SizedBox(
                  width: _cell + _margin * 2,
                  height: _cell + _margin * 2,
                );
              }

              final day = addDays(start, index - leading);
              final beforeHabit = day.isBefore(createdDay);
              final done = habit.isDoneOn(day);
              final isToday = day == end;

              final Color fill;
              final String status;
              if (beforeHabit) {
                fill = Colors.transparent;
                status = '';
              } else if (done) {
                fill = color;
                status = ' · watered';
              } else {
                fill = scheme.surfaceContainerHighest;
                status = ' · missed';
              }

              return Tooltip(
                message: '${day.day}/${day.month}/${day.year}$status',
                child: Container(
                  margin: const EdgeInsets.all(_margin),
                  width: _cell,
                  height: _cell,
                  decoration: BoxDecoration(
                    color: fill,
                    borderRadius: BorderRadius.circular(4),
                    border: isToday
                        ? Border.all(color: scheme.primary, width: 1.5)
                        : null,
                  ),
                ),
              );
            }),
          );
        }),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        _dot(theme.colorScheme.surfaceContainerHighest),
        const SizedBox(width: 6),
        Text('Missed', style: theme.textTheme.labelSmall),
        const SizedBox(width: 16),
        _dot(theme.colorScheme.primary),
        const SizedBox(width: 6),
        Text('Watered', style: theme.textTheme.labelSmall),
      ],
    );
  }

  Widget _dot(Color color) => Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(3),
        ),
      );
}
