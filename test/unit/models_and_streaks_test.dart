import 'package:flutter_test/flutter_test.dart';
import 'package:tempo/core/utils/date_time_utils.dart';
import 'package:tempo/data/models/category_model.dart';
import 'package:tempo/data/models/event_model.dart';
import 'package:tempo/data/models/habit_model.dart';
import 'package:tempo/data/models/task_model.dart';
import 'package:tempo/data/repositories/statistics_repository.dart';

void main() {
  group('Models & Serialization', () {
    test('TaskModel round-trip map serialization and overdue logic', () {
      final now = DateTime(2026, 12, 7, 14, 0);
      final task = TaskModel(
        id: 7,
        title: 'Prepare lab report',
        description: 'Section 3',
        dueDate: DateTime(2026, 12, 6),
        dueTimeMinutes: 9 * 60 + 30,
        priority: TaskPriority.high,
        categoryId: 2,
        isCompleted: false,
        hasReminder: true,
        reminderMinutesBefore: 15,
        createdAt: now,
        updatedAt: now,
      );

      final restored = TaskModel.fromMap(task.toMap());
      expect(restored.id, 7);
      expect(restored.title, 'Prepare lab report');
      expect(restored.priority, TaskPriority.high);
      expect(restored.dueTimeMinutes, 570);
      expect(restored.isOverdue(now), isTrue);
      expect(restored.copyWith(isCompleted: true).isOverdue(now), isFalse);
      expect(
        restored.reminderDateTime,
        DateTime(2026, 12, 6, 9, 15),
      );
    });

    test('EventModel round-trip map serialization and reminder calculation', () {
      final now = DateTime(2026, 12, 7, 10, 0);
      final event = EventModel(
        id: 3,
        title: 'Study Group',
        eventDate: DateTime(2026, 12, 8),
        startMinutes: 15 * 60,
        endMinutes: 16 * 60 + 30,
        location: 'Library',
        hasReminder: true,
        reminderMinutesBefore: 30,
        createdAt: now,
        updatedAt: now,
      );

      final restored = EventModel.fromMap(event.toMap());
      expect(restored.location, 'Library');
      expect(restored.startDateTime, DateTime(2026, 12, 8, 15, 0));
      expect(restored.endDateTime, DateTime(2026, 12, 8, 16, 30));
      expect(restored.reminderDateTime, DateTime(2026, 12, 8, 14, 30));
    });

    test('CategoryModel displays Arabic name when locale is ar', () {
      final cat = CategoryModel(
        id: 1,
        name: 'Study',
        nameAr: 'الدراسة',
        colorValue: 0xFF7A4FFF,
        iconCode: 0xe559,
        isDefault: true,
        createdAt: DateTime(2026, 12, 7),
      );

      expect(cat.displayName('ar'), 'الدراسة');
      expect(cat.displayName('en'), 'Study');
    });
  });

  group('HabitStreakCalculator', () {
    test('returns 0 streaks when no logs exist', () {
      final res = HabitStreakCalculator.computeStreaks(
        weekdays: {1, 2, 3, 4, 5, 6, 7},
        completedDateKeys: {},
        referenceDate: DateTime(2026, 12, 7),
      );
      expect(res.current, 0);
      expect(res.longest, 0);
    });

    test('keeps current streak when today is still pending', () {
      final today = DateTime(2026, 12, 7); // Monday
      final res = HabitStreakCalculator.computeStreaks(
        weekdays: {1, 2, 3, 4, 5, 6, 7},
        completedDateKeys: {
          DateTimeUtils.toIsoDate(DateTime(2026, 12, 5)),
          DateTimeUtils.toIsoDate(DateTime(2026, 12, 6)),
        },
        referenceDate: today,
      );
      expect(res.current, 2);
      expect(res.longest, 2);
    });

    test('skips unscheduled weekdays without breaking streak', () {
      // Habit scheduled Mon (1), Wed (3), Fri (5)
      final today = DateTime(2026, 12, 7); // Monday
      final res = HabitStreakCalculator.computeStreaks(
        weekdays: {1, 3, 5},
        completedDateKeys: {
          '2026-12-02', // Wed
          '2026-12-04', // Fri
          '2026-12-07', // Mon
        },
        referenceDate: today,
      );
      expect(res.current, 3);
      expect(res.longest, 3);
    });

    test('tracks longest streak separately when current streak resets', () {
      final today = DateTime(2026, 12, 7);
      final res = HabitStreakCalculator.computeStreaks(
        weekdays: {1, 2, 3, 4, 5, 6, 7},
        completedDateKeys: {
          '2026-12-01',
          '2026-12-02',
          '2026-12-03',
          '2026-12-04',
          // missed Dec 5 & Dec 6
          '2026-12-07',
        },
        referenceDate: today,
      );
      expect(res.current, 1);
      expect(res.longest, 4);
    });
  });

  group('StatisticsCalculator', () {
    test('reports empty state when no tasks, habits, or events exist', () {
      final stats = StatisticsCalculator.compute(
        tasks: const [],
        habits: const [],
        events: const [],
        referenceDate: DateTime(2026, 12, 7),
      );
      expect(stats.hasAnyData, isFalse);
      expect(stats.taskCompletionRate, 0.0);
      expect(stats.habitConsistencyRate, 0.0);
    });

    test('computes accurate task rates, habit consistency, and 7-day trend', () {
      final ref = DateTime(2026, 12, 7, 15, 0);
      final tasks = [
        TaskModel(
          id: 1,
          title: 'Done task',
          dueDate: ref,
          isCompleted: true,
          completedAt: ref,
          createdAt: ref,
          updatedAt: ref,
        ),
        TaskModel(
          id: 2,
          title: 'Pending task',
          dueDate: ref,
          isCompleted: false,
          createdAt: ref,
          updatedAt: ref,
        ),
      ];
      final habit = HabitWithStats(
        habit: HabitModel(
          id: 1,
          name: 'Reading',
          iconCode: 0xe3dd,
          colorValue: 0xFF7A4FFF,
          weekdays: {1, 2, 3, 4, 5, 6, 7},
          createdAt: ref,
          updatedAt: ref,
        ),
        completedDateKeys: {'2026-12-06', '2026-12-07'},
        currentStreak: 2,
        longestStreak: 2,
        weeklyCompletedCount: 1,
        weeklyScheduledCount: 7,
      );

      final stats = StatisticsCalculator.compute(
        tasks: tasks,
        habits: [habit],
        events: const [],
        referenceDate: ref,
      );

      expect(stats.hasAnyData, isTrue);
      expect(stats.completedTasks, 1);
      expect(stats.remainingTasks, 1);
      expect(stats.taskCompletionRate, 0.5);
      expect(stats.bestCurrentStreak, 2);
      expect(stats.last7Days.length, 7);
      expect(stats.last7Days.last.tasksCompleted, 1);
      expect(stats.last7Days.last.habitsCompleted, 1);
      expect(stats.habitConsistencyRate, closeTo(2 / 7, 0.001));
    });
  });
}
