import 'package:flutter/foundation.dart';

/// Growth stages a habit plant passes through, based on total waterings.
enum GrowthStage { seed, sprout, young, mature, blooming }

extension GrowthStageX on GrowthStage {
  String get label {
    switch (this) {
      case GrowthStage.seed:
        return 'Seed';
      case GrowthStage.sprout:
        return 'Sprout';
      case GrowthStage.young:
        return 'Young plant';
      case GrowthStage.mature:
        return 'Mature';
      case GrowthStage.blooming:
        return 'Blooming';
    }
  }

  /// Total completions needed before a plant reaches this stage.
  int get requiredCompletions {
    switch (this) {
      case GrowthStage.seed:
        return 0;
      case GrowthStage.sprout:
        return 1;
      case GrowthStage.young:
        return 7;
      case GrowthStage.mature:
        return 21;
      case GrowthStage.blooming:
        return 50;
    }
  }

  GrowthStage? get next {
    final i = index + 1;
    return i < GrowthStage.values.length ? GrowthStage.values[i] : null;
  }
}

/// Date-only helpers. Days are stored as yyyy-MM-dd strings so they are
/// stable across timezone and DST changes.
DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

DateTime addDays(DateTime d, int days) => DateTime(d.year, d.month, d.day + days);

String dayKey(DateTime d) {
  final day = dateOnly(d);
  final y = day.year.toString().padLeft(4, '0');
  final m = day.month.toString().padLeft(2, '0');
  final dd = day.day.toString().padLeft(2, '0');
  return '$y-$m-$dd';
}

DateTime parseDayKey(String key) {
  final p = key.split('-');
  return DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
}

/// Whole-day number, independent of DST. Safe for day arithmetic.
int dayNumber(DateTime d) {
  final utc = DateTime.utc(d.year, d.month, d.day);
  return utc.millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
}

@immutable
class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.colorValue,
    required this.createdAt,
    this.completedDays = const {},
  });

  final String id;
  final String name;
  final int colorValue;
  final DateTime createdAt;
  final Set<String> completedDays;

  int get totalCompletions => completedDays.length;

  bool isDoneOn(DateTime day) => completedDays.contains(dayKey(day));

  GrowthStage get stage {
    var result = GrowthStage.seed;
    for (final s in GrowthStage.values) {
      if (totalCompletions >= s.requiredCompletions) result = s;
    }
    return result;
  }

  /// 0..1 progress from the current stage toward the next one.
  double get stageProgress {
    final next = stage.next;
    if (next == null) return 1;
    final start = stage.requiredCompletions;
    final span = next.requiredCompletions - start;
    return ((totalCompletions - start) / span).clamp(0.0, 1.0);
  }

  /// Consecutive completed days ending today. If today is not yet done,
  /// the streak is still alive as long as yesterday was completed.
  int currentStreak(DateTime today) {
    var cursor = dateOnly(today);
    if (!isDoneOn(cursor)) cursor = addDays(cursor, -1);
    var count = 0;
    while (isDoneOn(cursor)) {
      count++;
      cursor = addDays(cursor, -1);
    }
    return count;
  }

  int get longestStreak {
    if (completedDays.isEmpty) return 0;
    final days = completedDays.map(parseDayKey).toList()..sort();
    var best = 1;
    var run = 1;
    for (var i = 1; i < days.length; i++) {
      run = dayNumber(days[i]) - dayNumber(days[i - 1]) == 1 ? run + 1 : 1;
      if (run > best) best = run;
    }
    return best;
  }

  /// Health score from 0 (wilted) to 1 (thriving), based on the last 7 days.
  /// Today is not penalised until the day is over.
  double vitality(DateTime today) {
    final t = dateOnly(today);
    final age = dayNumber(t) - dayNumber(dateOnly(createdAt));
    final window = age.clamp(0, 7);
    if (window == 0) return isDoneOn(t) ? 1.0 : 0.85;

    var doneInWindow = 0;
    for (var i = 1; i <= window; i++) {
      if (isDoneOn(addDays(t, -i))) doneInWindow++;
    }
    final doneToday = isDoneOn(t) ? 1 : 0;
    return ((doneInWindow + doneToday) / (window + 1)).clamp(0.0, 1.0);
  }

  /// Number of days in the trailing window that can be judged, capped by
  /// how long ago the habit was created (today included).
  int trackedDaysIn(DateTime today, {int days = 7}) {
    final age = dayNumber(dateOnly(today)) - dayNumber(dateOnly(createdAt)) + 1;
    return age.clamp(1, days).toInt();
  }

  /// Completed days within the trailing window ending today.
  int completionsIn(DateTime today, {int days = 7}) {
    final t = dateOnly(today);
    final window = trackedDaysIn(t, days: days);
    var done = 0;
    for (var i = 0; i < window; i++) {
      if (isDoneOn(addDays(t, -i))) done++;
    }
    return done;
  }

  double completionRate(DateTime today, {int days = 7}) {
    return completionsIn(today, days: days) / trackedDaysIn(today, days: days);
  }

  Habit toggle(DateTime day) {
    final key = dayKey(day);
    final next = Set<String>.from(completedDays);
    if (next.contains(key)) {
      next.remove(key);
    } else {
      next.add(key);
    }
    return copyWith(completedDays: next);
  }

  Habit copyWith({String? name, int? colorValue, Set<String>? completedDays}) {
    return Habit(
      id: id,
      name: name ?? this.name,
      colorValue: colorValue ?? this.colorValue,
      createdAt: createdAt,
      completedDays: completedDays ?? this.completedDays,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'colorValue': colorValue,
        'createdAt': dateOnly(createdAt).toIso8601String(),
        'completedDays': completedDays.toList(),
      };

  factory Habit.fromJson(Map<String, dynamic> json) {
    return Habit(
      id: json['id'] as String,
      name: json['name'] as String,
      colorValue: json['colorValue'] as int,
      createdAt: DateTime.parse(json['createdAt'] as String),
      completedDays: (json['completedDays'] as List<dynamic>).cast<String>().toSet(),
    );
  }
}
