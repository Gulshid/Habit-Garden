import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../services/habit_repository.dart';

/// Single source of truth for the garden. Widgets listen to this and
/// rebuild on change. Updates apply immediately, then persist.
class GardenController extends ChangeNotifier {
  GardenController({required HabitRepository repository})
      : _repository = repository;

  final HabitRepository _repository;
  final List<Habit> _habits = [];

  List<Habit> get habits => List.unmodifiable(_habits);

  DateTime get today => dateOnly(DateTime.now());

  int get wateredToday => _habits.where((h) => h.isDoneOn(today)).length;

  double get dailyProgress =>
      _habits.isEmpty ? 0 : wateredToday / _habits.length;

  Habit? habitById(String id) {
    for (final h in _habits) {
      if (h.id == id) return h;
    }
    return null;
  }

  Future<void> load() async {
    final loaded = await _repository.load();
    _habits
      ..clear()
      ..addAll(loaded);
    notifyListeners();
  }

  Future<void> addHabit({required String name, required int colorValue}) {
    final habit = Habit(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name.trim(),
      colorValue: colorValue,
      createdAt: today,
    );
    _habits.add(habit);
    return _commit();
  }

  Future<void> toggleToday(String id) {
    final index = _habits.indexWhere((h) => h.id == id);
    if (index == -1) return Future.value();
    HapticFeedback.lightImpact();
    _habits[index] = _habits[index].toggle(today);
    return _commit();
  }

  Future<void> deleteHabit(String id) {
    _habits.removeWhere((h) => h.id == id);
    return _commit();
  }

  Future<void> _commit() async {
    notifyListeners();
    await _repository.save(_habits);
  }
}
