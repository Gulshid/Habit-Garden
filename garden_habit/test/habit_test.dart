import 'package:flutter_test/flutter_test.dart';
import 'package:garden_habit/models/habit.dart';

void main() {
  final today = DateTime(2026, 12, 1);

  Habit habitWith(Set<String> days, {DateTime? createdAt}) {
    return Habit(
      id: 'test',
      name: 'Read',
      colorValue: 0xFF2E7D32,
      createdAt: createdAt ?? DateTime(2026, 10, 1),
      completedDays: days,
    );
  }

  test('current streak counts back from today', () {
    final habit = habitWith({
      dayKey(DateTime(2026, 11, 29)),
      dayKey(DateTime(2026, 11, 30)),
      dayKey(DateTime(2026, 12, 1)),
    });
    expect(habit.currentStreak(today), 3);
  });

  test('streak stays alive until today ends', () {
    final habit = habitWith({
      dayKey(DateTime(2026, 11, 30)),
    });
    expect(habit.currentStreak(today), 1);
  });

  test('a missed day breaks the streak', () {
    final habit = habitWith({
      dayKey(DateTime(2026, 11, 27)),
      dayKey(DateTime(2026, 11, 28)),
    });
    expect(habit.currentStreak(today), 0);
    expect(habit.longestStreak, 2);
  });

  test('stage advances with total completions', () {
    final seed = habitWith({});
    expect(seed.stage, GrowthStage.seed);

    final sprout = habitWith({dayKey(DateTime(2026, 11, 1))});
    expect(sprout.stage, GrowthStage.sprout);

    final days = {
      for (var i = 0; i < 21; i++) dayKey(DateTime(2026, 10, 1 + i)),
    };
    expect(habitWith(days).stage, GrowthStage.mature);
  });

  test('vitality drops when recent days are missed', () {
    final thriving = habitWith({
      for (var i = 1; i <= 7; i++) dayKey(DateTime(2026, 11, 30 - (i - 1))),
    });
    final neglected = habitWith({});
    expect(thriving.vitality(today), greaterThan(neglected.vitality(today)));
    expect(neglected.vitality(today), lessThan(0.5));
  });

  test('toggle adds and removes the day', () {
    final base = habitWith({});
    final watered = base.toggle(today);
    expect(watered.isDoneOn(today), isTrue);
    expect(watered.toggle(today).isDoneOn(today), isFalse);
  });

  test('json round trip preserves data', () {
    final habit = habitWith({dayKey(today)});
    final restored = Habit.fromJson(habit.toJson());
    expect(restored.name, habit.name);
    expect(restored.completedDays, habit.completedDays);
    expect(restored.colorValue, habit.colorValue);
  });
}
