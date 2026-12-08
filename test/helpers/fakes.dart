import 'package:material_ui/material_ui.dart';
import 'package:tempo/core/localization/app_localizations.dart';
import 'package:tempo/core/utils/date_time_utils.dart';
import 'package:tempo/data/models/category_model.dart';
import 'package:tempo/data/models/event_model.dart';
import 'package:tempo/data/models/habit_model.dart';
import 'package:tempo/data/models/task_model.dart';
import 'package:tempo/data/repositories/category_repository.dart';
import 'package:tempo/data/repositories/event_repository.dart';
import 'package:tempo/data/repositories/habit_repository.dart';
import 'package:tempo/data/repositories/task_repository.dart';
import 'package:tempo/services/notification/notification_service.dart';
import 'package:tempo/services/storage/preferences_service.dart';

class InMemoryPreferencesStore implements PreferencesStore {
  String _userName = '';
  bool _onboardingCompleted = false;
  String _localeCode = 'ar';
  ThemeMode _themeMode = ThemeMode.dark;
  bool _notificationsEnabled = true;
  bool _taskRemindersEnabled = true;
  bool _eventRemindersEnabled = true;
  bool _habitRemindersEnabled = true;

  @override
  String get userName => _userName;
  @override
  bool get onboardingCompleted => _onboardingCompleted;
  @override
  String get localeCode => _localeCode;
  @override
  ThemeMode get themeMode => _themeMode;
  @override
  bool get notificationsEnabled => _notificationsEnabled;
  @override
  bool get taskRemindersEnabled => _taskRemindersEnabled;
  @override
  bool get eventRemindersEnabled => _eventRemindersEnabled;
  @override
  bool get habitRemindersEnabled => _habitRemindersEnabled;

  @override
  Future<void> setUserName(String value) async => _userName = value.trim();
  @override
  Future<void> setOnboardingCompleted(bool value) async =>
      _onboardingCompleted = value;
  @override
  Future<void> setLocaleCode(String value) async =>
      _localeCode = value == 'en' ? 'en' : 'ar';
  @override
  Future<void> setThemeMode(ThemeMode value) async => _themeMode = value;
  @override
  Future<void> setNotificationsEnabled(bool value) async =>
      _notificationsEnabled = value;
  @override
  Future<void> setTaskRemindersEnabled(bool value) async =>
      _taskRemindersEnabled = value;
  @override
  Future<void> setEventRemindersEnabled(bool value) async =>
      _eventRemindersEnabled = value;
  @override
  Future<void> setHabitRemindersEnabled(bool value) async =>
      _habitRemindersEnabled = value;
  @override
  Future<void> resetAllKeepingDefaults() async {}
}

class InMemoryCategoryRepository implements CategoryRepository {
  InMemoryCategoryRepository() {
    final now = DateTime.now();
    _items.addAll(<CategoryModel>[
      CategoryModel(
        id: _nextId++,
        name: 'Study',
        nameAr: 'الدراسة',
        colorValue: 0xFF7A4FFF,
        iconCode: 0xe559,
        isDefault: true,
        createdAt: now,
      ),
      CategoryModel(
        id: _nextId++,
        name: 'Work',
        nameAr: 'العمل',
        colorValue: 0xFF38BDF8,
        iconCode: 0xe57a,
        isDefault: true,
        createdAt: now,
      ),
    ]);
  }

  final List<CategoryModel> _items = <CategoryModel>[];
  int _nextId = 1;

  @override
  Future<List<CategoryModel>> getAllCategories() async =>
      List<CategoryModel>.from(_items);

  @override
  Future<CategoryModel> createCategory(CategoryModel category) async {
    final created = category.copyWith(id: _nextId++);
    _items.add(created);
    return created;
  }

  @override
  Future<void> updateCategory(CategoryModel category) async {
    final idx = _items.indexWhere((c) => c.id == category.id);
    if (idx != -1) _items[idx] = category;
  }

  @override
  Future<void> deleteCategory(int id) async {
    _items.removeWhere((c) => c.id == id);
  }

  void clearCustom() {
    _items.removeWhere((c) => !c.isDefault);
  }
}

class InMemoryTaskRepository implements TaskRepository {
  final List<TaskModel> _items = <TaskModel>[];
  int _nextId = 1;

  @override
  Future<List<TaskModel>> getAllTasks() async {
    final list = List<TaskModel>.from(_items);
    list.sort((a, b) {
      if (a.isCompleted != b.isCompleted) {
        return a.isCompleted ? 1 : -1;
      }
      final d = a.dueDate.compareTo(b.dueDate);
      if (d != 0) return d;
      return b.priority.value.compareTo(a.priority.value);
    });
    return list;
  }

  @override
  Future<TaskModel> createTask(TaskModel task) async {
    final created = task.copyWith(id: _nextId++);
    _items.add(created);
    return created;
  }

  @override
  Future<void> updateTask(TaskModel task) async {
    final idx = _items.indexWhere((t) => t.id == task.id);
    if (idx != -1) _items[idx] = task;
  }

  @override
  Future<void> deleteTask(int id) async {
    _items.removeWhere((t) => t.id == id);
  }

  @override
  Future<void> toggleTaskCompletion(int id, bool isCompleted) async {
    final idx = _items.indexWhere((t) => t.id == id);
    if (idx == -1) return;
    final now = DateTime.now();
    _items[idx] = _items[idx].copyWith(
      isCompleted: isCompleted,
      completedAt: isCompleted ? now : null,
      clearCompletedAt: !isCompleted,
      updatedAt: now,
    );
  }

  void clear() => _items.clear();
}

class InMemoryEventRepository implements EventRepository {
  final List<EventModel> _items = <EventModel>[];
  int _nextId = 1;

  @override
  Future<List<EventModel>> getAllEvents() async {
    final list = List<EventModel>.from(_items);
    list.sort((a, b) {
      final d = a.eventDate.compareTo(b.eventDate);
      if (d != 0) return d;
      return a.startMinutes.compareTo(b.startMinutes);
    });
    return list;
  }

  @override
  Future<EventModel> createEvent(EventModel event) async {
    final created = event.copyWith(id: _nextId++);
    _items.add(created);
    return created;
  }

  @override
  Future<void> updateEvent(EventModel event) async {
    final idx = _items.indexWhere((e) => e.id == event.id);
    if (idx != -1) _items[idx] = event;
  }

  @override
  Future<void> deleteEvent(int id) async {
    _items.removeWhere((e) => e.id == id);
  }

  void clear() => _items.clear();
}

class InMemoryHabitRepository implements HabitRepository {
  final List<HabitModel> _habits = <HabitModel>[];
  final Map<int, Set<String>> _logs = <int, Set<String>>{};
  int _nextId = 1;

  @override
  Future<List<HabitWithStats>> getAllHabitsWithStats({
    DateTime? referenceDate,
  }) async {
    final now = DateTimeUtils.dateOnly(referenceDate ?? DateTime.now());
    final weekDays = DateTimeUtils.weekDaysFor(now);

    return _habits.map((habit) {
      final completed = Set<String>.from(_logs[habit.id] ?? <String>{});
      final streaks = HabitStreakCalculator.computeStreaks(
        weekdays: habit.weekdays,
        completedDateKeys: completed,
        referenceDate: now,
      );

      int weeklyScheduled = 0;
      int weeklyCompleted = 0;
      for (final day in weekDays) {
        if (habit.isScheduledOn(day)) {
          weeklyScheduled++;
          if (completed.contains(DateTimeUtils.toIsoDate(day))) {
            weeklyCompleted++;
          }
        }
      }

      return HabitWithStats(
        habit: habit,
        completedDateKeys: completed,
        currentStreak: streaks.current,
        longestStreak: streaks.longest,
        weeklyCompletedCount: weeklyCompleted,
        weeklyScheduledCount: weeklyScheduled,
      );
    }).toList();
  }

  @override
  Future<HabitModel> createHabit(HabitModel habit) async {
    final created = habit.copyWith(id: _nextId++);
    _habits.add(created);
    return created;
  }

  @override
  Future<void> updateHabit(HabitModel habit) async {
    final idx = _habits.indexWhere((h) => h.id == habit.id);
    if (idx != -1) _habits[idx] = habit;
  }

  @override
  Future<void> deleteHabit(int id) async {
    _habits.removeWhere((h) => h.id == id);
    _logs.remove(id);
  }

  @override
  Future<void> setHabitCompletedOn(
    int habitId,
    DateTime date,
    bool completed,
  ) async {
    final key = DateTimeUtils.toIsoDate(date);
    final set = _logs.putIfAbsent(habitId, () => <String>{});
    if (completed) {
      set.add(key);
    } else {
      set.remove(key);
    }
  }

  void clear() {
    _habits.clear();
    _logs.clear();
  }
}

class FakeNotificationScheduler implements NotificationScheduler {
  final Set<int> scheduledIds = <int>{};
  final List<String> log = <String>[];
  bool notificationsAllowed = true;
  bool exactAlarmsAllowed = true;

  @override
  Future<void> initialize({required String localeCode}) async {
    log.add('init:$localeCode');
  }

  @override
  Future<void> refreshTimezone() async {}

  @override
  Future<NotificationPermissionStatus> getPermissionStatus() async {
    return NotificationPermissionStatus(
      notificationsAllowed: notificationsAllowed,
      exactAlarmsAllowed: exactAlarmsAllowed,
    );
  }

  @override
  Future<bool> requestNotificationPermission() async {
    notificationsAllowed = true;
    return true;
  }

  @override
  Future<bool> requestExactAlarmPermission() async {
    exactAlarmsAllowed = true;
    return true;
  }

  @override
  Future<void> scheduleTaskReminder(
    TaskModel task,
    AppLocalizations l10n,
  ) async {
    if (task.id == null || task.isCompleted || !task.hasReminder) return;
    final trigger = task.reminderDateTime;
    if (trigger == null || !trigger.isAfter(DateTime.now())) return;
    final id = LocalNotificationService.taskNotificationId(task.id!);
    scheduledIds.add(id);
    log.add('scheduleTask:$id');
  }

  @override
  Future<void> cancelTaskReminder(int taskId) async {
    final id = LocalNotificationService.taskNotificationId(taskId);
    scheduledIds.remove(id);
    log.add('cancelTask:$id');
  }

  @override
  Future<void> scheduleEventReminder(
    EventModel event,
    AppLocalizations l10n,
  ) async {
    if (event.id == null || !event.hasReminder) return;
    final trigger = event.reminderDateTime;
    if (trigger == null || !trigger.isAfter(DateTime.now())) return;
    final id = LocalNotificationService.eventNotificationId(event.id!);
    scheduledIds.add(id);
    log.add('scheduleEvent:$id');
  }

  @override
  Future<void> cancelEventReminder(int eventId) async {
    final id = LocalNotificationService.eventNotificationId(eventId);
    scheduledIds.remove(id);
    log.add('cancelEvent:$id');
  }

  @override
  Future<void> scheduleHabitReminders(
    HabitModel habit,
    AppLocalizations l10n,
  ) async {
    if (habit.id == null || !habit.hasReminder || habit.reminderMinutes == null) {
      return;
    }
    for (final day in habit.weekdays) {
      final id = LocalNotificationService.habitNotificationId(habit.id!, day);
      scheduledIds.add(id);
    }
    log.add('scheduleHabit:${habit.id}');
  }

  @override
  Future<void> cancelHabitReminders(int habitId) async {
    for (int d = 1; d <= 7; d++) {
      scheduledIds.remove(LocalNotificationService.habitNotificationId(habitId, d));
    }
    log.add('cancelHabit:$habitId');
  }

  @override
  Future<void> cancelAll() async {
    scheduledIds.clear();
    log.add('cancelAll');
  }

  @override
  Future<void> rescheduleAll({
    required List<TaskModel> tasks,
    required List<EventModel> events,
    required List<HabitModel> habits,
    required PreferencesStore prefs,
    required AppLocalizations l10n,
  }) async {
    await cancelAll();
    if (!prefs.notificationsEnabled) return;
    if (prefs.taskRemindersEnabled) {
      for (final t in tasks) {
        await scheduleTaskReminder(t, l10n);
      }
    }
    if (prefs.eventRemindersEnabled) {
      for (final e in events) {
        await scheduleEventReminder(e, l10n);
      }
    }
    if (prefs.habitRemindersEnabled) {
      for (final h in habits) {
        await scheduleHabitReminders(h, l10n);
      }
    }
  }
}
