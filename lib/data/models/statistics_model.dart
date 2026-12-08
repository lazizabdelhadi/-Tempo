class DailyProductivityPoint {
  const DailyProductivityPoint({
    required this.date,
    required this.tasksCompleted,
    required this.habitsCompleted,
  });

  final DateTime date;
  final int tasksCompleted;
  final int habitsCompleted;

  int get totalCompleted => tasksCompleted + habitsCompleted;
}

class HabitConsistencyItem {
  const HabitConsistencyItem({
    required this.habitId,
    required this.name,
    required this.colorValue,
    required this.currentStreak,
    required this.longestStreak,
    required this.consistencyRate,
    required this.completedLast7Days,
  });

  final int habitId;
  final String name;
  final int colorValue;
  final int currentStreak;
  final int longestStreak;
  final double consistencyRate;
  final int completedLast7Days;
}

class ProductivityStats {
  const ProductivityStats({
    required this.totalTasks,
    required this.completedTasks,
    required this.remainingTasks,
    required this.overdueTasks,
    required this.taskCompletionRate,
    required this.totalHabits,
    required this.habitConsistencyRate,
    required this.bestCurrentStreak,
    required this.bestLongestStreak,
    required this.totalEvents,
    required this.last7Days,
    required this.habitItems,
  });

  final int totalTasks;
  final int completedTasks;
  final int remainingTasks;
  final int overdueTasks;
  final double taskCompletionRate;
  final int totalHabits;
  final double habitConsistencyRate;
  final int bestCurrentStreak;
  final int bestLongestStreak;
  final int totalEvents;
  final List<DailyProductivityPoint> last7Days;
  final List<HabitConsistencyItem> habitItems;

  bool get hasAnyData =>
      totalTasks > 0 || totalHabits > 0 || totalEvents > 0;
}
