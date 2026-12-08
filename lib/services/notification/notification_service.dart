import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../../core/constants/app_constants.dart';
import '../../core/localization/app_localizations.dart';
import '../../data/models/event_model.dart';
import '../../data/models/habit_model.dart';
import '../../data/models/task_model.dart';
import '../storage/preferences_service.dart';

class NotificationPermissionStatus {
  const NotificationPermissionStatus({
    required this.notificationsAllowed,
    required this.exactAlarmsAllowed,
  });

  final bool notificationsAllowed;
  final bool exactAlarmsAllowed;
}

abstract class NotificationScheduler {
  Future<void> initialize({required String localeCode});
  Future<void> refreshTimezone();
  Future<NotificationPermissionStatus> getPermissionStatus();
  Future<bool> requestNotificationPermission();
  Future<bool> requestExactAlarmPermission();
  Future<void> scheduleTaskReminder(TaskModel task, AppLocalizations l10n);
  Future<void> cancelTaskReminder(int taskId);
  Future<void> scheduleEventReminder(EventModel event, AppLocalizations l10n);
  Future<void> cancelEventReminder(int eventId);
  Future<void> scheduleHabitReminders(HabitModel habit, AppLocalizations l10n);
  Future<void> cancelHabitReminders(int habitId);
  Future<void> cancelAll();
  Future<void> rescheduleAll({
    required List<TaskModel> tasks,
    required List<EventModel> events,
    required List<HabitModel> habits,
    required PreferencesStore prefs,
    required AppLocalizations l10n,
  });
}

class LocalNotificationService implements NotificationScheduler {
  LocalNotificationService({
    FlutterLocalNotificationsPlugin? plugin,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;
  bool _timezonesInitialized = false;

  static int taskNotificationId(int taskId) =>
      AppConstants.taskNotificationBaseId + taskId;

  static int eventNotificationId(int eventId) =>
      AppConstants.eventNotificationBaseId + eventId;

  static int habitNotificationId(int habitId, int isoWeekday) =>
      AppConstants.habitNotificationBaseId + (habitId * 10) + isoWeekday;

  @override
  Future<void> initialize({required String localeCode}) async {
    await refreshTimezone();

    if (!_initialized) {
      const androidSettings = AndroidInitializationSettings(
        '@mipmap/ic_launcher',
      );
      const settings = InitializationSettings(android: androidSettings);
      await _plugin.initialize(settings: settings);
      _initialized = true;
    }

    await _createChannels(AppLocalizations.byCode(localeCode));
  }

  @override
  Future<void> refreshTimezone() async {
    if (!_timezonesInitialized) {
      tz.initializeTimeZones();
      _timezonesInitialized = true;
    }
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (e) {
      debugPrint('Timezone lookup fallback to UTC: $e');
      tz.setLocalLocation(tz.UTC);
    }
  }

  Future<void> _createChannels(AppLocalizations l10n) async {
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin == null) return;

    await androidPlugin.createNotificationChannel(
      AndroidNotificationChannel(
        AppConstants.taskChannelId,
        l10n.notifTaskChannelName,
        description: l10n.notifTaskChannelDesc,
        importance: Importance.high,
      ),
    );
    await androidPlugin.createNotificationChannel(
      AndroidNotificationChannel(
        AppConstants.eventChannelId,
        l10n.notifEventChannelName,
        description: l10n.notifEventChannelDesc,
        importance: Importance.high,
      ),
    );
    await androidPlugin.createNotificationChannel(
      AndroidNotificationChannel(
        AppConstants.habitChannelId,
        l10n.notifHabitChannelName,
        description: l10n.notifHabitChannelDesc,
        importance: Importance.defaultImportance,
      ),
    );
  }

  @override
  Future<NotificationPermissionStatus> getPermissionStatus() async {
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin == null) {
      return const NotificationPermissionStatus(
        notificationsAllowed: false,
        exactAlarmsAllowed: false,
      );
    }
    final enabled = await androidPlugin.areNotificationsEnabled() ?? false;
    final exact = await androidPlugin.canScheduleExactNotifications() ?? false;
    return NotificationPermissionStatus(
      notificationsAllowed: enabled,
      exactAlarmsAllowed: exact,
    );
  }

  @override
  Future<bool> requestNotificationPermission() async {
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin == null) return false;
    return await androidPlugin.requestNotificationsPermission() ?? false;
  }

  @override
  Future<bool> requestExactAlarmPermission() async {
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin == null) return false;
    return await androidPlugin.requestExactAlarmsPermission() ?? false;
  }

  Future<AndroidScheduleMode> _resolveScheduleMode() async {
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin == null) {
      return AndroidScheduleMode.inexactAllowWhileIdle;
    }
    final canExact = await androidPlugin.canScheduleExactNotifications() ?? false;
    return canExact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
  }

  @override
  Future<void> scheduleTaskReminder(
    TaskModel task,
    AppLocalizations l10n,
  ) async {
    final taskId = task.id;
    if (taskId == null) return;
    await cancelTaskReminder(taskId);

    if (task.isCompleted || !task.hasReminder) return;
    final trigger = task.reminderDateTime;
    if (trigger == null || !trigger.isAfter(DateTime.now())) return;

    await refreshTimezone();
    final scheduled = tz.TZDateTime.from(trigger, tz.local);
    final mode = await _resolveScheduleMode();

    await _plugin.zonedSchedule(
      id: taskNotificationId(taskId),
      title: l10n.notifTaskReminderTitle,
      body: task.title,
      scheduledDate: scheduled,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          AppConstants.taskChannelId,
          l10n.notifTaskChannelName,
          channelDescription: l10n.notifTaskChannelDesc,
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: mode,
      payload: 'task:$taskId',
    );
  }

  @override
  Future<void> cancelTaskReminder(int taskId) async {
    await _plugin.cancel(id: taskNotificationId(taskId));
  }

  @override
  Future<void> scheduleEventReminder(
    EventModel event,
    AppLocalizations l10n,
  ) async {
    final eventId = event.id;
    if (eventId == null) return;
    await cancelEventReminder(eventId);

    if (!event.hasReminder) return;
    final trigger = event.reminderDateTime;
    if (trigger == null || !trigger.isAfter(DateTime.now())) return;

    await refreshTimezone();
    final scheduled = tz.TZDateTime.from(trigger, tz.local);
    final mode = await _resolveScheduleMode();

    final body = event.location.trim().isNotEmpty
        ? '${event.title} • ${event.location}'
        : event.title;

    await _plugin.zonedSchedule(
      id: eventNotificationId(eventId),
      title: l10n.notifEventReminderTitle,
      body: body,
      scheduledDate: scheduled,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          AppConstants.eventChannelId,
          l10n.notifEventChannelName,
          channelDescription: l10n.notifEventChannelDesc,
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: mode,
      payload: 'event:$eventId',
    );
  }

  @override
  Future<void> cancelEventReminder(int eventId) async {
    await _plugin.cancel(id: eventNotificationId(eventId));
  }

  @override
  Future<void> scheduleHabitReminders(
    HabitModel habit,
    AppLocalizations l10n,
  ) async {
    final habitId = habit.id;
    if (habitId == null) return;
    await cancelHabitReminders(habitId);

    if (!habit.hasReminder || habit.reminderMinutes == null) return;

    await refreshTimezone();
    final mode = await _resolveScheduleMode();
    final hour = (habit.reminderMinutes! ~/ 60) % 24;
    final minute = habit.reminderMinutes! % 60;
    final now = tz.TZDateTime.now(tz.local);

    for (final weekday in habit.weekdays) {
      final scheduled = _nextInstanceOfWeekdayTime(now, weekday, hour, minute);
      await _plugin.zonedSchedule(
        id: habitNotificationId(habitId, weekday),
        title: l10n.notifHabitReminderTitle,
        body: l10n.notifHabitReminderBody(habit.name),
        scheduledDate: scheduled,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            AppConstants.habitChannelId,
            l10n.notifHabitChannelName,
            channelDescription: l10n.notifHabitChannelDesc,
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
          ),
        ),
        androidScheduleMode: mode,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
        payload: 'habit:$habitId',
      );
    }
  }

  tz.TZDateTime _nextInstanceOfWeekdayTime(
    tz.TZDateTime now,
    int isoWeekday,
    int hour,
    int minute,
  ) {
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    while (scheduled.weekday != isoWeekday || !scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  @override
  Future<void> cancelHabitReminders(int habitId) async {
    for (int weekday = 1; weekday <= 7; weekday++) {
      await _plugin.cancel(id: habitNotificationId(habitId, weekday));
    }
  }

  @override
  Future<void> cancelAll() async {
    await _plugin.cancelAll();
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

    await _createChannels(l10n);

    if (prefs.taskRemindersEnabled) {
      for (final task in tasks) {
        if (!task.isCompleted && task.hasReminder) {
          await scheduleTaskReminder(task, l10n);
        }
      }
    }

    if (prefs.eventRemindersEnabled) {
      for (final event in events) {
        if (event.hasReminder) {
          await scheduleEventReminder(event, l10n);
        }
      }
    }

    if (prefs.habitRemindersEnabled) {
      for (final habit in habits) {
        if (habit.hasReminder) {
          await scheduleHabitReminders(habit, l10n);
        }
      }
    }
  }
}
