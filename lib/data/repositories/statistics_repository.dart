import 'dart:math';
import '../../core/utils/date_time_utils.dart';
import '../models/event_model.dart';
import '../models/habit_model.dart';
import '../models/statistics_model.dart';
import '../models/task_model.dart';

class StatisticsCalculator {
  StatisticsCalculator._();

  static ProductivityStats compute({
    required List<TaskModel> tasks,
    required List<HabitWithStats> habits,
    required List<EventModel> events,
    DateTime? referenceDate,
  }) {
    final now = referenceDate ?? DateTime.now();
    final today = DateTimeUtils.dateOnly(now);

    final totalTasks = tasks.length;
    final completedTasks = tasks.where((t) => t.isCompleted).length;
    final remainingTasks = totalTasks - completedTasks;
    final overdueTasks = tasks.where((t) => t.isOverdue(now)).length;
    final taskCompletionRate =
        totalTasks == 0 ? 0.0 : completedTasks / totalTasks;

    // Last 7 days productivity trend (oldest -> today)
    final last7Days = <DailyProductivityPoint>[];
    for (int offset = 6; offset >= 0; offset--) {
      final day = today.subtract(Duration(days: offset));
      final dayKey = DateTimeUtils.toIsoDate(day);

      final dayTasksCompleted = tasks.where((t) {
        if (!t.isCompleted) return false;
        final doneDate = t.completedAt ?? t.updatedAt;
        return DateTimeUtils.isSameDay(doneDate, day);
      }).length;

      final dayHabitsCompleted = habits
          .where((h) => h.completedDateKeys.contains(dayKey))
          .length;

      last7Days.add(
        DailyProductivityPoint(
          date: day,
          tasksCompleted: dayTasksCompleted,
          habitsCompleted: dayHabitsCompleted,
        ),
      );
    }

    // Habit consistency over the last 7 days (scheduled vs completed)
    int scheduledSlots = 0;
    int completedSlots = 0;
    int bestCurrentStreak = 0;
    int bestLongestStreak = 0;
    final habitItems = <HabitConsistencyItem>[];

    for (final item in habits) {
      bestCurrentStreak = max(bestCurrentStreak, item.currentStreak);
      bestLongestStreak = max(bestLongestStreak, item.longestStreak);

      int itemScheduled = 0;
      int itemCompleted = 0;
      for (int offset = 6; offset >= 0; offset--) {
        final day = today.subtract(Duration(days: offset));
        if (item.habit.isScheduledOn(day)) {
          itemScheduled++;
          if (item.isCompletedOn(day)) {
            itemCompleted++;
          }
        }
      }
      scheduledSlots += itemScheduled;
      completedSlots += itemCompleted;

      final rate = itemScheduled == 0 ? 0.0 : itemCompleted / itemScheduled;
      habitItems.add(
        HabitConsistencyItem(
          habitId: item.habit.id ?? 0,
          name: item.habit.name,
          colorValue: item.habit.colorValue,
          currentStreak: item.currentStreak,
          longestStreak: item.longestStreak,
          consistencyRate: rate.clamp(0.0, 1.0),
          completedLast7Days: itemCompleted,
        ),
      );
    }

    final habitConsistencyRate =
        scheduledSlots == 0 ? 0.0 : (completedSlots / scheduledSlots).clamp(0.0, 1.0);

    return ProductivityStats(
      totalTasks: totalTasks,
      completedTasks: completedTasks,
      remainingTasks: remainingTasks,
      overdueTasks: overdueTasks,
      taskCompletionRate: taskCompletionRate,
      totalHabits: habits.length,
      habitConsistencyRate: habitConsistencyRate,
      bestCurrentStreak: bestCurrentStreak,
      bestLongestStreak: bestLongestStreak,
      totalEvents: events.length,
      last7Days: last7Days,
      habitItems: habitItems,
    );
  }
}
