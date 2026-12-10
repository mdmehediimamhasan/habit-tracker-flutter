import 'package:hive/hive.dart';

import '../models/habit.dart';

/// Stores habits on the device with Hive, so the app works fully offline.
class HabitRepository {
  static const boxName = 'habits';
  final Box<Map> _box;

  HabitRepository(this._box);

  List<Habit> getAll() {
    final habits = _box.values.map(Habit.fromMap).toList();
    habits.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return habits;
  }

  Future<void> save(Habit habit) => _box.put(habit.id, habit.toMap());

  Future<void> delete(String id) => _box.delete(id);
}
