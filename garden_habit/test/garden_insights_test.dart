import 'package:flutter_test/flutter_test.dart';
import 'package:habit_garden/models/garden_insights.dart';
import 'package:habit_garden/models/habit.dart';

void main() {
  final today = DateTime(2026, 12, 1);

  Habit habit(String id, {DateTime? createdAt, Set<String> days = const {}}) {
    return Habit(
      id: id,
      name: id,
      colorValue: 0xFF000000,
      createdAt: createdAt ?? DateTime(2026, 11, 1),
      completedDays: days,
    );
  }

  test('empty garden yields zeros and no leader', () {
    final insights = GardenInsights(habits: const [], today: today);
    expect(insights.totalWaterings, 0);
    expect(insights.longestStreakHabit, isNull);
    expect(insights.averageRate(), 0);
    expect(insights.dailyRates(days: 30).every((r) => r == 0), isTrue);
  });

  test('daily rates reflect the share of habits watered', () {
    final habits = [
      habit('a', days: {dayKey(today)}),
      habit('b'),
    ];
    final rates = GardenInsights(habits: habits, today: today).dailyRates(days: 30);

    expect(rates.length, 30);
    expect(rates.last, 0.5);
  });

  test('a habit is not counted before it was created', () {
    final habits = [
      habit('old', createdAt: DateTime(2026, 11, 1), days: {dayKey(today)}),
      habit('new', createdAt: DateTime(2026, 11, 30)),
    ];
    final rates = GardenInsights(habits: habits, today: today).dailyRates(days: 30);

    // 29 Nov: only "old" exists and it was not watered that day.
    expect(rates[rates.length - 3], 0);
    // 1 Dec: both exist, one watered.
    expect(rates.last, 0.5);
  });

  test('leaderboard orders by total waterings', () {
    final habits = [
      habit('few', days: {dayKey(today)}),
      habit('many', days: {
        dayKey(DateTime(2026, 11, 29)),
        dayKey(DateTime(2026, 11, 30)),
        dayKey(today),
      }),
    ];
    final board = GardenInsights(habits: habits, today: today).leaderboard;
    expect(board.first.id, 'many');
  });

  test('longest streak habit is identified', () {
    final habits = [
      habit('short', days: {dayKey(today)}),
      habit('long', days: {
        dayKey(DateTime(2026, 11, 27)),
        dayKey(DateTime(2026, 11, 28)),
        dayKey(DateTime(2026, 11, 29)),
      }),
    ];
    expect(
      GardenInsights(habits: habits, today: today).longestStreakHabit!.id,
      'long',
    );
  });
}
