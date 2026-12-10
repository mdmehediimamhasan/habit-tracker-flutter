import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/habit.dart';
import '../providers/habit_providers.dart';
import '../theme.dart';

const _emojis = [
  '📚', '💧', '🏃', '🧘', '💤', '🥗', '✍️', '💻',
  '🎧', '🙏', '🚶', '🦷', '💊', '🌱', '🧹', '📵',
];

const _suggestions = [
  ('📚', 'Read 20 pages'),
  ('💧', 'Drink 8 glasses of water'),
  ('🏃', 'Morning run'),
  ('💻', 'Solve one LeetCode problem'),
  ('🧘', 'Meditate 10 minutes'),
];

/// Opens the sheet to add a habit, or to edit [existing] if given.
Future<void> showAddHabitSheet(BuildContext context, {Habit? existing}) =>
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _HabitSheet(existing: existing),
    );

class _HabitSheet extends ConsumerStatefulWidget {
  final Habit? existing;
  const _HabitSheet({this.existing});

  @override
  ConsumerState<_HabitSheet> createState() => _HabitSheetState();
}

class _HabitSheetState extends ConsumerState<_HabitSheet> {
  late final _name = TextEditingController(text: widget.existing?.name);
  late String _emoji = widget.existing?.emoji ?? _emojis.first;
  late Color _color = widget.existing != null
      ? Color(widget.existing!.colorValue)
      : habitPalette.first;

  bool get _editing => widget.existing != null;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    final notifier = ref.read(habitsProvider.notifier);
    if (_editing) {
      notifier.edit(widget.existing!.id,
          name: name, emoji: _emoji, colorValue: _color.toARGB32());
    } else {
      notifier.add(name, _emoji, _color.toARGB32());
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(
          24, 0, 24, MediaQuery.viewInsetsOf(context).bottom + 24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_editing ? 'Edit habit' : 'New habit', style: t.headlineSmall),
            const SizedBox(height: 16),
            TextField(
              controller: _name,
              autofocus: !_editing,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(hintText: 'What will you do?'),
              onSubmitted: (_) => _save(),
            ),
            if (!_editing) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (emoji, name) in _suggestions)
                    ActionChip(
                      label: Text('$emoji  $name'),
                      side: BorderSide(color: c.line),
                      onPressed: () => setState(() {
                        _name.text = name;
                        _emoji = emoji;
                      }),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 20),
            Text('Icon', style: t.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final e in _emojis)
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => setState(() => _emoji = e),
                    child: Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: e == _emoji ? c.paper : null,
                        border: Border.all(
                            color: e == _emoji ? c.ink : Colors.transparent,
                            width: 1.5),
                      ),
                      child: Text(e, style: const TextStyle(fontSize: 22)),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text('Colour', style: t.titleSmall),
            const SizedBox(height: 8),
            Row(
              children: [
                for (final col in habitPalette)
                  Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: Semantics(
                      button: true,
                      selected: col == _color,
                      child: GestureDetector(
                        onTap: () => setState(() => _color = col),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: col,
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(
                                color: col == _color ? c.ink : Colors.transparent,
                                width: 2.5),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 28),
            FilledButton(
              onPressed: _save,
              child: Text(_editing ? 'Save changes' : 'Add habit'),
            ),
          ],
        ),
      ),
    );
  }
}
