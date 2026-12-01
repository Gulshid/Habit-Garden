import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/habit.dart';

/// Persists the full habit list as a versioned JSON document.
/// Swap this class for a database or cloud backend without touching the UI.
class HabitRepository {
  static const _storageKey = 'habit_garden.habits.v1';

  Future<List<Habit>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return [];

    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => Habit.fromJson(e as Map<String, dynamic>))
        .toList(growable: true);
  }

  Future<void> save(List<Habit> habits) async {
    final prefs = await SharedPreferences.getInstance();
    final payload = jsonEncode(habits.map((h) => h.toJson()).toList());
    await prefs.setString(_storageKey, payload);
  }
}
