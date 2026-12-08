import '../../core/utils/date_time_utils.dart';

enum TaskPriority {
  low(0),
  medium(1),
  high(2),
  urgent(3);

  const TaskPriority(this.value);
  final int value;

  static TaskPriority fromValue(int value) {
    return TaskPriority.values.firstWhere(
      (p) => p.value == value,
      orElse: () => TaskPriority.medium,
    );
  }
}

class TaskModel {
  const TaskModel({
    this.id,
    required this.title,
    this.description = '',
    required this.dueDate,
    this.dueTimeMinutes,
    this.priority = TaskPriority.medium,
    this.categoryId,
    this.isCompleted = false,
    this.completedAt,
    this.hasReminder = false,
    this.reminderMinutesBefore = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  final int? id;
  final String title;
  final String description;
  final DateTime dueDate;
  final int? dueTimeMinutes;
  final TaskPriority priority;
  final int? categoryId;
  final bool isCompleted;
  final DateTime? completedAt;
  final bool hasReminder;
  final int reminderMinutesBefore;
  final DateTime createdAt;
  final DateTime updatedAt;

  DateTime? get dueDateTime {
    if (dueTimeMinutes == null) return null;
    return DateTime(
      dueDate.year,
      dueDate.month,
      dueDate.day,
      dueTimeMinutes! ~/ 60,
      dueTimeMinutes! % 60,
    );
  }

  DateTime? get reminderDateTime {
    if (!hasReminder) return null;
    final base = dueDateTime ??
        DateTime(dueDate.year, dueDate.month, dueDate.day, 9, 0);
    return base.subtract(Duration(minutes: reminderMinutesBefore));
  }

  bool isOverdue(DateTime now) {
    if (isCompleted) return false;
    final today = DateTimeUtils.dateOnly(now);
    final taskDay = DateTimeUtils.dateOnly(dueDate);
    if (taskDay.isBefore(today)) return true;
    if (taskDay.isAfter(today)) return false;
    if (dueTimeMinutes != null && dueDateTime != null) {
      return dueDateTime!.isBefore(now);
    }
    return false;
  }

  bool isDueToday(DateTime now) => DateTimeUtils.isSameDay(dueDate, now);

  bool isUpcoming(DateTime now) {
    if (isCompleted) return false;
    final today = DateTimeUtils.dateOnly(now);
    final taskDay = DateTimeUtils.dateOnly(dueDate);
    return taskDay.isAfter(today);
  }

  TaskModel copyWith({
    int? id,
    String? title,
    String? description,
    DateTime? dueDate,
    int? dueTimeMinutes,
    bool clearDueTime = false,
    TaskPriority? priority,
    int? categoryId,
    bool clearCategory = false,
    bool? isCompleted,
    DateTime? completedAt,
    bool clearCompletedAt = false,
    bool? hasReminder,
    int? reminderMinutesBefore,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      dueTimeMinutes:
          clearDueTime ? null : (dueTimeMinutes ?? this.dueTimeMinutes),
      priority: priority ?? this.priority,
      categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt:
          clearCompletedAt ? null : (completedAt ?? this.completedAt),
      hasReminder: hasReminder ?? this.hasReminder,
      reminderMinutesBefore:
          reminderMinutesBefore ?? this.reminderMinutesBefore,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      if (id != null) 'id': id,
      'title': title,
      'description': description,
      'due_date': DateTimeUtils.toIsoDate(dueDate),
      'due_time_minutes': dueTimeMinutes,
      'priority': priority.value,
      'category_id': categoryId,
      'is_completed': isCompleted ? 1 : 0,
      'completed_at': completedAt?.toIso8601String(),
      'has_reminder': hasReminder ? 1 : 0,
      'reminder_minutes_before': reminderMinutesBefore,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory TaskModel.fromMap(Map<String, Object?> map) {
    return TaskModel(
      id: map['id'] as int?,
      title: map['title'] as String,
      description: (map['description'] as String?) ?? '',
      dueDate: DateTimeUtils.fromIsoDate(map['due_date'] as String),
      dueTimeMinutes: map['due_time_minutes'] as int?,
      priority: TaskPriority.fromValue(map['priority'] as int? ?? 1),
      categoryId: map['category_id'] as int?,
      isCompleted: (map['is_completed'] as int? ?? 0) == 1,
      completedAt: map['completed_at'] != null
          ? DateTime.parse(map['completed_at'] as String)
          : null,
      hasReminder: (map['has_reminder'] as int? ?? 0) == 1,
      reminderMinutesBefore: map['reminder_minutes_before'] as int? ?? 0,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }
}
