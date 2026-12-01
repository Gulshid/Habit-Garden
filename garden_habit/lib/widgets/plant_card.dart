import 'package:flutter/material.dart';

import '../models/habit.dart';
import 'plant_painter.dart';

/// Grid tile for a habit. The plant sways gently, re-animates its growth
/// when the stage changes, and shares a Hero tag with the detail screen.
class PlantCard extends StatefulWidget {
  const PlantCard({
    super.key,
    required this.habit,
    required this.today,
    required this.onTap,
    required this.onLongPress,
    required this.onToggle,
  });

  final Habit habit;
  final DateTime today;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onToggle;

  @override
  State<PlantCard> createState() => _PlantCardState();
}

class _PlantCardState extends State<PlantCard> with SingleTickerProviderStateMixin {
  late final AnimationController _sway = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _sway.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final habit = widget.habit;
    final today = widget.today;
    final accent = Color(habit.colorValue);
    final stage = habit.stage;
    final streak = habit.currentStreak(today);
    final done = habit.isDoneOn(today);

    return Semantics(
      button: true,
      label: '${habit.name}, ${stage.label}, $streak day streak',
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.onTap,
          onLongPress: widget.onLongPress,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AnimatedBuilder(
                    animation: _sway,
                    builder: (context, _) {
                      return TweenAnimationBuilder<double>(
                        key: ValueKey(stage),
                        tween: Tween(begin: 0, end: 1),
                        duration: const Duration(milliseconds: 900),
                        curve: Curves.easeOut,
                        builder: (context, growth, _) {
                          return Hero(
                            tag: 'plant-${habit.id}',
                            child: CustomPaint(
                              size: Size.infinite,
                              painter: PlantPainter(
                                stage: stage,
                                vitality: habit.vitality(today),
                                accent: accent,
                                growth: growth,
                                sway: (_sway.value * 2) - 1,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  habit.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${stage.label} · $streak day${streak == 1 ? '' : 's'}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: IconButton.filledTonal(
                        key: ValueKey(done),
                        tooltip: done ? 'Mark as not done' : 'Water today',
                        onPressed: widget.onToggle,
                        color: accent,
                        icon: Icon(done ? Icons.water_drop : Icons.water_drop_outlined),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
