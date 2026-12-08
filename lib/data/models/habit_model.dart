import '../../core/utils/date_time_utils.dart';

class HabitModel {
  const HabitModel({
    this.id,
    required this.name,
    required this.iconCode,
    required this.colorValue,
    required this.weekdays,
    this.reminderMinutes,
    this.hasReminder = false,
    required this.createdAt,
    required this.updatedAt,
  });

  final int? id;
  final String name;
  final int iconCode;
  final int colorValue;
  /// ISO weekdays (1 = Monday .. 7 = Sunday).
  final Set<int> weekdays;
  final int? reminderMinutes;
  final bool hasReminder;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool isScheduledOn(DateTime date) => weekdays.contains(date.weekday);

  String get weekdaysMask {
    final sorted = weekdays.toList()..sort();
    return sorted.join(',');
  }

  static Set<int> parseWeekdaysMask(String mask) {
    if (mask.trim().isEmpty) return <int>{1, 2, 3, 4, 5, 6, 7};
    return mask
        .split(',')
        .map((e) => int.tryParse(e.trim()))
        .whereType<int>()
        .where((d) => d >= 1 && d <= 7)
        .toSet();
  }

  HabitModel copyWith({
    int? id,
    String? name,
    int? iconCode,
    int? colorValue,
    Set<int>? weekdays,
    int? reminderMinutes,
    bool clearReminderTime = false,
    bool? hasReminder,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return HabitModel(
      id: id ?? this.id,
      name: name ?? this.name,
      iconCode: iconCode ?? this.iconCode,
      colorValue: colorValue ?? this.colorValue,
      weekdays: weekdays ?? this.weekdays,
      reminderMinutes:
          clearReminderTime ? null : (reminderMinutes ?? this.reminderMinutes),
      hasReminder: hasReminder ?? this.hasReminder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      if (id != null) 'id': id,
      'name': name,
      'icon_code': iconCode,
      'color_value': colorValue,
      'weekdays_mask': weekdaysMask,
      'reminder_minutes': reminderMinutes,
      'has_reminder': hasReminder ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory HabitModel.fromMap(Map<String, Object?> map) {
    return HabitModel(
      id: map['id'] as int?,
      name: map['name'] as String,
      iconCode: map['icon_code'] as int,
      colorValue: map['color_value'] as int,
      weekdays: parseWeekdaysMask((map['weekdays_mask'] as String?) ?? ''),
      reminderMinutes: map['reminder_minutes'] as int?,
      hasReminder: (map['has_reminder'] as int? ?? 0) == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }
}

class HabitWithStats {
  const HabitWithStats({
    required this.habit,
    required this.completedDateKeys,
    required this.currentStreak,
    required this.longestStreak,
    required this.weeklyCompletedCount,
    required this.weeklyScheduledCount,
  });

  final HabitModel habit;
  final Set<String> completedDateKeys;
  final int currentStreak;
  final int longestStreak;
  final int weeklyCompletedCount;
  final int weeklyScheduledCount;

  bool isCompletedOn(DateTime date) =>
      completedDateKeys.contains(DateTimeUtils.toIsoDate(date));

  double get weeklyRatio => weeklyScheduledCount == 0
      ? 0.0
      : (weeklyCompletedCount / weeklyScheduledCount).clamp(0.0, 1.0);
}

class HabitStreakCalculator {
  HabitStreakCalculator._();

  static ({int current, int longest}) computeStreaks({
    required Set<int> weekdays,
    required Set<String> completedDateKeys,
    required DateTime referenceDate,
  }) {
    if (completedDateKeys.isEmpty || weekdays.isEmpty) {
      return (current: 0, longest: 0);
    }

    final today = DateTimeUtils.dateOnly(referenceDate);
    final parsedDates = completedDateKeys
        .map(DateTimeUtils.fromIsoDate)
        .map(DateTimeUtils.dateOnly)
        .toList()
      ..sort();

    final earliest = parsedDates.first;
    final latest = parsedDates.last.isAfter(today) ? parsedDates.last : today;

    // Longest streak across [earliest .. latest]
    int longest = 0;
    int running = 0;
    for (DateTime cursor = earliest;
        !cursor.isAfter(latest);
        cursor = cursor.add(const Duration(days: 1))) {
      final iso = DateTimeUtils.toIsoDate(cursor);
      final isDone = completedDateKeys.contains(iso);
      final isScheduled = weekdays.contains(cursor.weekday);

      if (isScheduled) {
        if (isDone) {
          running++;
          if (running > longest) longest = running;
        } else if (cursor.isBefore(today)) {
          running = 0;
        }
      } else if (isDone) {
        running++;
        if (running > longest) longest = running;
      }
    }

    // Current streak walking backwards from today down to earliest
    int current = 0;
    for (DateTime cursor = today;
        !cursor.isBefore(earliest);
        cursor = cursor.subtract(const Duration(days: 1))) {
      final iso = DateTimeUtils.toIsoDate(cursor);
      final isDone = completedDateKeys.contains(iso);
      final isScheduled = weekdays.contains(cursor.weekday);

      if (isDone) {
        current++;
      } else if (isScheduled) {
        if (DateTimeUtils.isSameDay(cursor, today)) {
          // Today is still in progress; allow yesterday's streak to stand.
          continue;
        }
        break;
      }
    }

    return (current: current, longest: longest);
  }
}
