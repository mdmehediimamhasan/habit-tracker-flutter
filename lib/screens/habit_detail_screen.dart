import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/habit_providers.dart';
import '../theme.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/habit_row.dart';

const _dayLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

/// One habit's history: streak numbers and the last 10 weeks as a
/// Monday-first calendar grid. Tap any past day to fix a missed check-in.
class HabitDetailScreen extends ConsumerWidget {
  final String habitId;
  const HabitDetailScreen({super.key, required this.habitId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habit =
        ref.watch(habitsProvider).where((h) => h.id == habitId).firstOrNull;
    if (habit == null) return const Scaffold(); // deleted while open

    final now = ref.watch(clockProvider)();
    final today = DateTime(now.year, now.month, now.day);
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    final color = Color(habit.colorValue);

    // Grid starts on the Monday 9 weeks before this week's Monday.
    final startDay = today.day - (today.weekday - 1) - 7 * 9;
    final cells = List.generate(
        70, (i) => DateTime(today.year, today.month, startDay + i));

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => showAddHabitSheet(context, existing: habit),
          ),
          IconButton(
            tooltip: 'Delete',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () => _confirmDelete(context, ref, habit.name),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
        children: [
          Text(habit.emoji, style: const TextStyle(fontSize: 40)),
          const SizedBox(height: 8),
          Text(habit.name, style: t.displaySmall),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _Number('${habit.currentStreak(today)}', 'current streak',
                  color: color, big: true),
              const SizedBox(width: 28),
              _Number('${habit.bestStreak}', 'best streak'),
              const SizedBox(width: 28),
              _Number('${(habit.completionRate(today) * 100).round()}%',
                  'last 30 days'),
            ],
          ),
          const SizedBox(height: 32),
          Text('Last 10 weeks', style: t.titleLarge),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final l in _dayLetters)
                Expanded(
                  child: Text(l,
                      textAlign: TextAlign.center,
                      style: t.labelSmall?.copyWith(color: c.muted)),
                ),
            ],
          ),
          const SizedBox(height: 6),
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
            children: [
              for (final day in cells)
                if (day.isAfter(today))
                  const SizedBox.shrink()
                else
                  LayoutBuilder(
                    builder: (_, box) => DaySquare(
                      size: box.maxWidth,
                      done: habit.isDoneOn(day),
                      color: color,
                      isToday: day == today,
                      label: day == today ? null : '${day.day}',
                      onTap: () => ref
                          .read(habitsProvider.notifier)
                          .toggle(habit.id, day),
                    ),
                  ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(
      BuildContext context, WidgetRef ref, String name) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete "$name"?'),
        content: const Text('Its whole history will be deleted.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Keep it')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      Navigator.pop(context);
      await ref.read(habitsProvider.notifier).remove(habitId);
    }
  }
}

class _Number extends StatelessWidget {
  final String value, label;
  final Color? color;
  final bool big;
  const _Number(this.value, this.label, {this.color, this.big = false});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value,
            style: (big ? t.displaySmall : t.headlineSmall)
                ?.copyWith(color: color ?? c.ink)),
        Text(label, style: t.bodySmall?.copyWith(color: c.muted)),
      ],
    );
  }
}
