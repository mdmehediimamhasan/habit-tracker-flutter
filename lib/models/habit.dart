/// A habit the user wants to build, plus the days it was completed.
///
/// Completed days are stored as `yyyy-mm-dd` keys so they are independent
/// of time zones and time of day.
class Habit {
  final String id;
  final String name;
  final String emoji;
  final int colorValue;
  final DateTime createdAt;
  final Set<String> completedDays;

  const Habit({
    required this.id,
    required this.name,
    this.emoji = '✅',
    required this.colorValue,
    required this.createdAt,
    this.completedDays = const {},
  });

  static String dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  bool isDoneOn(DateTime day) => completedDays.contains(dayKey(day));

  /// Returns a copy with [day] marked done, or unmarked if it already was.
  Habit toggle(DateTime day) {
    final key = dayKey(day);
    final next = Set<String>.of(completedDays);
    next.contains(key) ? next.remove(key) : next.add(key);
    return copyWith(completedDays: next);
  }

  /// Consecutive completed days ending today. If today is not done yet,
  /// the streak ending yesterday still counts, so it doesn't reset at midnight.
  int currentStreak(DateTime today) {
    var day = DateTime(today.year, today.month, today.day);
    if (!isDoneOn(day)) day = day.subtract(const Duration(days: 1));
    var streak = 0;
    while (isDoneOn(day)) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  /// Longest run of consecutive completed days ever.
  int get bestStreak {
    if (completedDays.isEmpty) return 0;
    final days = completedDays.map(DateTime.parse).toList()..sort();
    var best = 1, run = 1;
    for (var i = 1; i < days.length; i++) {
      final gap = days[i].difference(days[i - 1]).inDays;
      run = gap == 1 ? run + 1 : 1;
      if (run > best) best = run;
    }
    return best;
  }

  /// Share of the last [days] days (including today) that were completed.
  double completionRate(DateTime today, {int days = 30}) {
    var done = 0;
    for (var i = 0; i < days; i++) {
      if (isDoneOn(today.subtract(Duration(days: i)))) done++;
    }
    return done / days;
  }

  Habit copyWith(
          {String? name,
          String? emoji,
          int? colorValue,
          Set<String>? completedDays}) =>
      Habit(
        id: id,
        name: name ?? this.name,
        emoji: emoji ?? this.emoji,
        colorValue: colorValue ?? this.colorValue,
        createdAt: createdAt,
        completedDays: completedDays ?? this.completedDays,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'emoji': emoji,
        'colorValue': colorValue,
        'createdAt': createdAt.toIso8601String(),
        'completedDays': completedDays.toList(),
      };

  factory Habit.fromMap(Map<dynamic, dynamic> map) => Habit(
        id: map['id'] as String,
        name: map['name'] as String,
        emoji: map['emoji'] as String? ?? '✅',
        colorValue: map['colorValue'] as int,
        createdAt: DateTime.parse(map['createdAt'] as String),
        completedDays: Set<String>.from(map['completedDays'] as List),
      );
}
