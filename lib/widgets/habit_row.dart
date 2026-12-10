import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/habit.dart';
import '../providers/habit_providers.dart';
import '../screens/habit_detail_screen.dart';
import '../theme.dart';

/// A habit as one line of a paper tracker: emoji and name on the left,
/// the last 7 days as squares on the right. Today's square is bigger.
class HabitRow extends ConsumerWidget {
  static const double cell = 20, todaySize = 30, gap = 5;

  final Habit habit;
  const HabitRow({super.key, required this.habit});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(clockProvider)();
    final today = DateTime(now.year, now.month, now.day);
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    final color = Color(habit.colorValue);
    final streak = habit.currentStreak(today);

    return InkWell(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => HabitDetailScreen(habitId: habit.id),
      )),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          children: [
            Text(habit.emoji, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(habit.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(
                    streak == 0
                        ? 'No streak yet'
                        : '$streak-day streak',
                    style: t.bodySmall?.copyWith(
                        color: streak == 0 ? c.muted : color,
                        fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            for (var i = 6; i >= 0; i--)
              Padding(
                padding: const EdgeInsets.only(left: gap),
                child: DaySquare(
                  size: i == 0 ? todaySize : cell,
                  done: habit.isDoneOn(today.subtract(Duration(days: i))),
                  color: color,
                  isToday: i == 0,
                  onTap: () => ref
                      .read(habitsProvider.notifier)
                      .toggle(habit.id, today.subtract(Duration(days: i))),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// One day on the tracker. Fills with the habit colour when done; the
/// fill animates so the tap visibly "inks" the square.
class DaySquare extends StatelessWidget {
  final double size;
  final bool done, isToday;
  final Color color;
  final VoidCallback onTap;
  final String? label;

  const DaySquare({
    super.key,
    required this.size,
    required this.done,
    required this.color,
    required this.onTap,
    this.isToday = false,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Semantics(
      button: true,
      checked: done,
      label: isToday ? 'Today' : label,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutBack,
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: done ? color : Colors.transparent,
            borderRadius: BorderRadius.circular(size * 0.28),
            border: Border.all(
              color: done ? color : (isToday ? c.ink : c.line),
              width: isToday ? 2 : 1.5,
            ),
          ),
          child: done && isToday
              ? const Icon(Icons.check_rounded, color: Colors.white, size: 20)
              : (label != null
                  ? Text(label!,
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: done ? Colors.white : c.muted))
                  : null),
        ),
      ),
    );
  }
}
