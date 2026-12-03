import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../services/habit_repository.dart';

/// A habit removed from the garden, kept so the action can be undone.
typedef DeletedHabit = ({Habit habit, int index});

/// Single source of truth for the garden. Updates apply immediately,
/// then persist. Widgets rebuild via [ListenableBuilder].
class GardenController extends ChangeNotifier {
  GardenController({required HabitRepository repository})
      : _repository = repository;

  final HabitRepository _repository;
  final List<Habit> _habits = [];

  /// If the stored data could not be read, we refuse to write over it.
  /// Overwriting would silently destroy the user's history.
  bool _loadFailed = false;
  bool get loadFailed => _loadFailed;

  List<Habit> get habits => List.unmodifiable(_habits);

  DateTime get today => dateOnly(DateTime.now());

  int get wateredToday => _habits.where((h) => h.isDoneOn(today)).length;

  double get dailyProgress =>
      _habits.isEmpty ? 0 : wateredToday / _habits.length;

  /// Average vitality across all plants, 0..1.
  double get gardenHealth {
    if (_habits.isEmpty) return 0;
    final total = _habits.fold<double>(0, (sum, h) => sum + h.vitality(today));
    return total / _habits.length;
  }

  Habit? habitById(String id) {
    for (final h in _habits) {
      if (h.id == id) return h;
    }
    return null;
  }

  Future<void> load() async {
    try {
      final loaded = await _repository.load();
      _habits
        ..clear()
        ..addAll(loaded);
      _loadFailed = false;
    } catch (error, stack) {
      _loadFailed = true;
      debugPrint('Failed to load habits: $error\n$stack');
    }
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

  Future<void> updateHabit({
    required String id,
    required String name,
    required int colorValue,
  }) {
    final index = _indexOf(id);
    if (index == -1) return Future.value();
    _habits[index] = _habits[index].copyWith(
      name: name.trim(),
      colorValue: colorValue,
    );
    return _commit();
  }

  Future<void> toggleToday(String id) {
    final index = _indexOf(id);
    if (index == -1) return Future.value();
    HapticFeedback.lightImpact();
    _habits[index] = _habits[index].toggle(today);
    return _commit();
  }

  /// Removes a habit and returns it with its position for [restoreHabit].
  Future<DeletedHabit?> deleteHabit(String id) async {
    final index = _indexOf(id);
    if (index == -1) return null;
    final removed = _habits.removeAt(index);
    await _commit();
    return (habit: removed, index: index);
  }

  Future<void> restoreHabit(DeletedHabit deleted) {
    final index = deleted.index.clamp(0, _habits.length).toInt();
    _habits.insert(index, deleted.habit);
    return _commit();
  }

  /// Replaces the whole garden, used when restoring a backup. This is an
  /// explicit user action, so it also clears the load-failure guard.
  Future<void> replaceAll(List<Habit> habits) {
    _habits
      ..clear()
      ..addAll(habits);
    _loadFailed = false;
    return _commit();
  }

  int _indexOf(String id) => _habits.indexWhere((h) => h.id == id);

  Future<void> _commit() async {
    notifyListeners();
    if (_loadFailed) return;
    try {
      await _repository.save(_habits);
    } catch (error, stack) {
      debugPrint('Failed to save habits: $error\n$stack');
    }
  }
}
