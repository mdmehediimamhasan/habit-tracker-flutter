import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/habit_providers.dart';
import '../theme.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/habit_row.dart';

const _weekdays = [
  'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday',
];
const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];
const _dayLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habits = ref.watch(habitsProvider);
    final now = ref.watch(clockProvider)();
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showAddHabitSheet(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add habit',
            style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
              sliver: SliverList.list(children: [
                Text(_weekdays[now.weekday - 1],
                    style: t.titleMedium?.copyWith(color: c.muted)),
                Text('${now.day} ${_months[now.month - 1]}',
                    style: t.displaySmall),
                const SizedBox(height: 20),
                const _TodayTicks(),
                const SizedBox(height: 32),
                if (habits.isNotEmpty) _GridHeader(today: now),
              ]),
            ),
            if (habits.isEmpty)
              const SliverFillRemaining(hasScrollBody: false, child: _Empty())
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 120),
                sliver: SliverList.separated(
                  itemCount: habits.length,
                  separatorBuilder: (_, __) =>
                      Divider(height: 1, color: c.line),
                  itemBuilder: (_, i) => HabitRow(habit: habits[i]),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// One thin tick per habit; filled ticks are done today.
class _TodayTicks extends ConsumerWidget {
  const _TodayTicks();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (done, total) = ref.watch(todayProgressProvider);
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    if (total == 0) return const SizedBox.shrink();

    final label = done == total
        ? 'All $total done today'
        : '$done of $total done today';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            for (var i = 0; i < total; i++)
              Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  height: 6,
                  margin: EdgeInsets.only(right: i == total - 1 ? 0 : 4),
                  decoration: BoxDecoration(
                    color: i < done ? c.accent : c.line,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(label, style: t.bodyMedium?.copyWith(color: c.muted)),
      ],
    );
  }
}

/// Day letters above the 7-day grid, aligned with HabitRow's squares.
class _GridHeader extends StatelessWidget {
  final DateTime today;
  const _GridHeader({required this.today});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final style = Theme.of(context)
        .textTheme
        .labelSmall
        ?.copyWith(color: c.muted, fontWeight: FontWeight.w600);
    return Row(
      children: [
        const Spacer(),
        for (var i = 6; i >= 0; i--)
          SizedBox(
            width: i == 0 ? HabitRow.todaySize + HabitRow.gap : HabitRow.cell + HabitRow.gap,
            child: Text(
              _dayLetters[today.subtract(Duration(days: i)).weekday - 1],
              textAlign: TextAlign.center,
              style: i == 0 ? style?.copyWith(color: c.ink) : style,
            ),
          ),
      ],
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // A blank week, the way an empty paper tracker looks.
          Row(children: [
            for (var i = 0; i < 7; i++)
              Container(
                width: 28,
                height: 28,
                margin: const EdgeInsets.only(right: 6),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: c.line, width: 1.5),
                ),
              ),
          ]),
          const SizedBox(height: 20),
          Text('Your week is empty', style: t.headlineSmall),
          const SizedBox(height: 6),
          Text(
            'Add a habit, then tap today\'s square each time you do it.',
            style: t.bodyLarge?.copyWith(color: c.muted),
          ),
        ],
      ),
    );
  }
}
