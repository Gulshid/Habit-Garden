import 'habit.dart';

/// Read-only analytics over the garden. Pure Dart, so it is easy to test.
class GardenInsights {
  GardenInsights({required this.habits, required DateTime today})
      : today = dateOnly(today);

  final List<Habit> habits;
  final DateTime today;

  int get totalWaterings =>
      habits.fold(0, (sum, habit) => sum + habit.totalCompletions);

  int get wateredToday => habits.where((h) => h.isDoneOn(today)).length;

  /// The habit with the best streak ever, or null when the garden is empty.
  Habit? get longestStreakHabit {
    if (habits.isEmpty) return null;
    return habits.reduce(
      (best, h) => h.longestStreak > best.longestStreak ? h : best,
    );
  }

  /// Habits ordered by total waterings, most first.
  List<Habit> get leaderboard {
    final sorted = List<Habit>.of(habits)
      ..sort((a, b) => b.totalCompletions.compareTo(a.totalCompletions));
    return sorted;
  }

  /// Share of eligible habits watered on each of the last [days] days,
  /// oldest first. A habit is eligible from the day it was created.
  List<double> dailyRates({int days = 30}) {
    return List.generate(days, (i) {
      final day = addDays(today, -(days - 1 - i));
      final eligible =
          habits.where((h) => !day.isBefore(dateOnly(h.createdAt))).toList();
      if (eligible.isEmpty) return 0.0;
      final done = eligible.where((h) => h.isDoneOn(day)).length;
      return done / eligible.length;
    });
  }

  /// Mean of [dailyRates]. Returns 0 when there is no data.
  double averageRate({int days = 30}) {
    final rates = dailyRates(days: days);
    if (rates.isEmpty) return 0;
    return rates.reduce((a, b) => a + b) / rates.length;
  }
}
