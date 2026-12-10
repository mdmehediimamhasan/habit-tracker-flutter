import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/data/habit_repository.dart';
import 'package:habit_tracker/models/habit.dart';
import 'package:habit_tracker/providers/habit_providers.dart';
import 'package:hive/hive.dart';
import 'dart:io';

Habit habitDoneOn(List<String> days) => Habit(
      id: '1',
      name: 'Read',
      colorValue: 0xFF3F51B5,
      createdAt: DateTime(2026, 1, 1),
      completedDays: days.toSet(),
    );

void main() {
  final today = DateTime(2026, 12, 10);

  group('Habit model', () {
    test('streak counts consecutive days ending today', () {
      final h = habitDoneOn(['2026-12-08', '2026-12-09', '2026-12-10']);
      expect(h.currentStreak(today), 3);
    });

    test('streak still counts if today is not done yet', () {
      final h = habitDoneOn(['2026-12-08', '2026-12-09']);
      expect(h.currentStreak(today), 2);
    });

    test('a missed day breaks the streak', () {
      final h = habitDoneOn(['2026-12-07', '2026-12-09', '2026-12-10']);
      expect(h.currentStreak(today), 2);
    });

    test('best streak finds the longest run, across months', () {
      final h = habitDoneOn(
          ['2026-10-30', '2026-10-31', '2026-11-01', '2026-11-05']);
      expect(h.bestStreak, 3);
    });

    test('toggle marks and unmarks a day', () {
      final h = habitDoneOn([]).toggle(today);
      expect(h.isDoneOn(today), isTrue);
      expect(h.toggle(today).isDoneOn(today), isFalse);
    });

    test('toMap / fromMap round trip', () {
      final h = habitDoneOn(['2026-12-10']);
      final back = Habit.fromMap(h.toMap());
      expect(back.name, h.name);
      expect(back.completedDays, h.completedDays);
      expect(back.createdAt, h.createdAt);
    });
  });

  group('HabitsNotifier with Hive', () {
    late Directory dir;
    late ProviderContainer container;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('hive_test');
      Hive.init(dir.path);
      final box = await Hive.openBox<Map>(HabitRepository.boxName);
      container = ProviderContainer(overrides: [
        habitRepositoryProvider.overrideWithValue(HabitRepository(box)),
        clockProvider.overrideWithValue(() => today),
      ]);
    });

    tearDown(() async {
      container.dispose();
      await Hive.deleteFromDisk();
      await dir.delete(recursive: true);
    });

    test('add, toggle and remove persist to Hive', () async {
      final notifier = container.read(habitsProvider.notifier);
      await notifier.add('Exercise', '🏃', 0xFF009688);
      final id = container.read(habitsProvider).single.id;

      await notifier.toggle(id);
      expect(container.read(todayProgressProvider), (1, 1));

      // A fresh read from the box sees the same data.
      final stored = container.read(habitRepositoryProvider).getAll();
      expect(stored.single.isDoneOn(today), isTrue);

      await notifier.remove(id);
      expect(container.read(habitRepositoryProvider).getAll(), isEmpty);
    });
  });
}
