import 'package:material_ui/material_ui.dart';
import '../../core/utils/date_time_utils.dart';
import '../../data/models/event_model.dart';
import '../../data/models/habit_model.dart';
import '../../data/models/task_model.dart';

class UpcomingReminderItem {
  const UpcomingReminderItem({
    required this.title,
    required this.scheduledAt,
    required this.isEvent,
  });

  final String title;
  final DateTime scheduledAt;
  final bool isEvent;
}

class DashboardViewModel extends ChangeNotifier {
  List<TaskModel> _todayTasks = <TaskModel>[];
  List<EventModel> _upcomingEvents = <EventModel>[];
  List<HabitWithStats> _todayHabits = <HabitWithStats>[];
  List<UpcomingReminderItem> _upcomingReminders = <UpcomingReminderItem>[];
  double _dailyProgress = 0.0;
  int _tasksDoneToday = 0;
  int _tasksTotalToday = 0;
  int _habitsDoneToday = 0;
  int _habitsTotalToday = 0;

  List<TaskModel> get todayTasks => _todayTasks;
  List<EventModel> get upcomingEvents => _upcomingEvents;
  List<HabitWithStats> get todayHabits => _todayHabits;
  List<UpcomingReminderItem> get upcomingReminders => _upcomingReminders;
  double get dailyProgress => _dailyProgress;
  int get tasksDoneToday => _tasksDoneToday;
  int get tasksTotalToday => _tasksTotalToday;
  int get habitsDoneToday => _habitsDoneToday;
  int get habitsTotalToday => _habitsTotalToday;

  void updateFromData({
    required List<TaskModel> tasks,
    required List<EventModel> events,
    required List<HabitWithStats> habits,
    DateTime? nowOverride,
  }) {
    final now = nowOverride ?? DateTime.now();
    final today = DateTimeUtils.dateOnly(now);

    _todayTasks = tasks.where((t) => t.isDueToday(now)).toList();
    _tasksTotalToday = _todayTasks.length;
    _tasksDoneToday = _todayTasks.where((t) => t.isCompleted).length;

    _todayHabits = habits.where((h) => h.habit.isScheduledOn(today)).toList();
    _habitsTotalToday = _todayHabits.length;
    _habitsDoneToday =
        _todayHabits.where((h) => h.isCompletedOn(today)).length;

    final totalUnits = _tasksTotalToday + _habitsTotalToday;
    final doneUnits = _tasksDoneToday + _habitsDoneToday;
    _dailyProgress = totalUnits == 0 ? 0.0 : (doneUnits / totalUnits).clamp(0.0, 1.0);

    _upcomingEvents = events
        .where((e) => !e.endDateTime.isBefore(now))
        .take(4)
        .toList();

    final reminders = <UpcomingReminderItem>[];
    for (final task in tasks) {
      if (!task.isCompleted && task.hasReminder) {
        final trigger = task.reminderDateTime;
        if (trigger != null && trigger.isAfter(now)) {
          reminders.add(
            UpcomingReminderItem(
              title: task.title,
              scheduledAt: trigger,
              isEvent: false,
            ),
          );
        }
      }
    }
    for (final event in events) {
      if (event.hasReminder) {
        final trigger = event.reminderDateTime;
        if (trigger != null && trigger.isAfter(now)) {
          reminders.add(
            UpcomingReminderItem(
              title: event.title,
              scheduledAt: trigger,
              isEvent: true,
            ),
          );
        }
      }
    }
    reminders.sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    _upcomingReminders = reminders.take(4).toList();

    notifyListeners();
  }
}
