import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/habit_repository.dart';
import '../models/habit.dart';

/// Overridden in main() with a repository backed by an opened Hive box.
final habitRepositoryProvider = Provider<HabitRepository>(
  (ref) => throw UnimplementedError('Override habitRepositoryProvider in main()'),
);

/// Lets tests freeze "today".
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final habitsProvider =
    NotifierProvider<HabitsNotifier, List<Habit>>(HabitsNotifier.new);

class HabitsNotifier extends Notifier<List<Habit>> {
  HabitRepository get _repo => ref.read(habitRepositoryProvider);
  DateTime get _now => ref.read(clockProvider)();

  @override
  List<Habit> build() => _repo.getAll();

  Future<void> add(String name, String emoji, int colorValue) async {
    final habit = Habit(
      id: _now.microsecondsSinceEpoch.toString(),
      name: name.trim(),
      emoji: emoji,
      colorValue: colorValue,
      createdAt: _now,
    );
    state = [...state, habit];
    await _repo.save(habit);
  }

  /// Marks [day] (default: today) done, or undone if it already was.
  Future<void> toggle(String id, [DateTime? day]) =>
      _update(id, (h) => h.toggle(day ?? _now));

  Future<void> edit(String id, {String? name, String? emoji, int? colorValue}) =>
      _update(
        id,
        (h) => h.copyWith(
            name: name?.trim(), emoji: emoji, colorValue: colorValue),
      );

  Future<void> remove(String id) async {
    state = state.where((h) => h.id != id).toList();
    await _repo.delete(id);
  }

  Future<void> _update(String id, Habit Function(Habit) change) async {
    final i = state.indexWhere((h) => h.id == id);
    if (i == -1) return;
    final updated = change(state[i]);
    state = [...state]..[i] = updated;
    await _repo.save(updated);
  }
}

/// How many habits are done today, for the progress ticks.
final todayProgressProvider = Provider<(int done, int total)>((ref) {
  final habits = ref.watch(habitsProvider);
  final today = ref.watch(clockProvider)();
  return (habits.where((h) => h.isDoneOn(today)).length, habits.length);
});
