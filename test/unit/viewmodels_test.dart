import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tempo/data/models/event_model.dart';
import 'package:tempo/data/models/habit_model.dart';
import 'package:tempo/data/models/task_model.dart';
import 'package:tempo/features/calendar/calendar_viewmodel.dart';
import 'package:tempo/features/habits/habits_viewmodel.dart';
import 'package:tempo/features/settings/settings_viewmodel.dart';
import 'package:tempo/features/tasks/tasks_viewmodel.dart';
import 'package:tempo/services/notification/notification_service.dart';
import '../helpers/fakes.dart';

void main() {
  late InMemoryPreferencesStore prefs;
  late InMemoryCategoryRepository categoryRepo;
  late InMemoryTaskRepository taskRepo;
  late InMemoryEventRepository eventRepo;
  late InMemoryHabitRepository habitRepo;
  late FakeNotificationScheduler notifications;

  setUp(() {
    prefs = InMemoryPreferencesStore();
    categoryRepo = InMemoryCategoryRepository();
    taskRepo = InMemoryTaskRepository();
    eventRepo = InMemoryEventRepository();
    habitRepo = InMemoryHabitRepository();
    notifications = FakeNotificationScheduler();
  });

  test('TasksViewModel CRUD, filtering, and reminder scheduling/cancellation',
      () async {
    final vm = TasksViewModel(
      repository: taskRepo,
      notificationService: notifications,
      prefs: prefs,
    );
    await vm.loadTasks();
    expect(vm.allTasks, isEmpty);

    final futureDate = DateTime.now().add(const Duration(days: 1));
    final today = DateTime.now();

    await vm.saveTask(
      TaskModel(
        title: 'Future Urgent Task',
        dueDate: futureDate,
        dueTimeMinutes: 14 * 60,
        priority: TaskPriority.urgent,
        categoryId: 1,
        hasReminder: true,
        reminderMinutesBefore: 10,
        createdAt: today,
        updatedAt: today,
      ),
    );
    await vm.saveTask(
      TaskModel(
        title: 'Today Low Task',
        dueDate: today,
        priority: TaskPriority.low,
        categoryId: 2,
        createdAt: today,
        updatedAt: today,
      ),
    );

    expect(vm.allTasks.length, 2);
    final urgentTask = vm.allTasks.firstWhere(
      (t) => t.title == 'Future Urgent Task',
    );
    expect(
      notifications.scheduledIds.contains(
        LocalNotificationService.taskNotificationId(urgentTask.id!),
      ),
      isTrue,
    );

    vm.setFilterTab(TaskFilterTab.today);
    expect(vm.filteredTasks().map((t) => t.title), ['Today Low Task']);

    vm.setFilterTab(TaskFilterTab.upcoming);
    expect(vm.filteredTasks().map((t) => t.title), ['Future Urgent Task']);

    vm.setFilterTab(TaskFilterTab.all);
    vm.setSearchQuery('Urgent');
    expect(vm.filteredTasks().length, 1);

    vm.clearFilters();
    vm.setPriorityFilter(TaskPriority.low);
    expect(vm.filteredTasks().length, 1);
    vm.clearFilters();

    await vm.toggleTaskCompletion(urgentTask);
    expect(
      notifications.scheduledIds.contains(
        LocalNotificationService.taskNotificationId(urgentTask.id!),
      ),
      isFalse,
    );

    await vm.deleteTask(urgentTask.id!);
    expect(vm.allTasks.length, 1);
  });

  test('HabitsViewModel creates, toggles, computes streaks, and cancels alerts',
      () async {
    final vm = HabitsViewModel(
      repository: habitRepo,
      notificationService: notifications,
      prefs: prefs,
    );
    final now = DateTime.now();
    await vm.saveHabit(
      HabitModel(
        name: 'Drink Water',
        iconCode: 0xe798,
        colorValue: 0xFF38BDF8,
        weekdays: {1, 3, 5},
        hasReminder: true,
        reminderMinutes: 19 * 60,
        createdAt: now,
        updatedAt: now,
      ),
    );

    expect(vm.habits.length, 1);
    final habitId = vm.habits.first.habit.id!;
    expect(
      notifications.scheduledIds.contains(
        LocalNotificationService.habitNotificationId(habitId, 1),
      ),
      isTrue,
    );
    expect(
      notifications.scheduledIds.contains(
        LocalNotificationService.habitNotificationId(habitId, 2),
      ),
      isFalse,
    );

    await vm.toggleHabitOnDate(vm.habits.first, now);
    expect(vm.habits.first.isCompletedOn(now), isTrue);
    expect(vm.habits.first.currentStreak, 1);

    await vm.deleteHabit(habitId);
    expect(vm.habits, isEmpty);
    expect(notifications.scheduledIds, isEmpty);
  });

  test('CalendarViewModel navigates dates and manages event reminders',
      () async {
    final vm = CalendarViewModel(
      repository: eventRepo,
      notificationService: notifications,
      prefs: prefs,
    );
    final tomorrow = DateTime.now().add(const Duration(days: 1));

    await vm.saveEvent(
      EventModel(
        title: 'Thesis Defense',
        eventDate: tomorrow,
        startMinutes: 11 * 60,
        endMinutes: 12 * 60,
        location: 'Hall A',
        hasReminder: true,
        reminderMinutesBefore: 15,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    );

    expect(vm.eventsForDate(tomorrow).length, 1);
    final eventId = vm.allEvents.first.id!;
    expect(
      notifications.scheduledIds.contains(
        LocalNotificationService.eventNotificationId(eventId),
      ),
      isTrue,
    );

    final startSelected = vm.selectedDate;
    vm.setViewMode(CalendarViewMode.day);
    vm.stepNext();
    expect(vm.selectedDate.difference(startSelected).inDays, 1);
    vm.stepPrevious();
    expect(vm.selectedDate, startSelected);

    await vm.deleteEvent(eventId);
    expect(vm.allEvents, isEmpty);
    expect(notifications.scheduledIds, isEmpty);
  });

  test('SettingsViewModel handles onboarding, locale, theme, and categories',
      () async {
    bool clearedDb = false;
    final vm = SettingsViewModel(
      prefs: prefs,
      categoryRepository: categoryRepo,
      notificationService: notifications,
      onClearDatabase: () async {
        clearedDb = true;
        taskRepo.clear();
        categoryRepo.clearCustom();
      },
    );
    await vm.load();
    expect(vm.onboardingCompleted, isFalse);
    expect(vm.localeCode, 'ar');
    expect(vm.themeMode, ThemeMode.dark);

    await vm.completeOnboarding(name: 'Amira', languageCode: 'en');
    expect(vm.onboardingCompleted, isTrue);
    expect(vm.userName, 'Amira');
    expect(vm.localeCode, 'en');

    await vm.setThemeMode(ThemeMode.light);
    expect(vm.themeMode, ThemeMode.light);

    final customCat = await vm.addCategory(
      name: 'Research',
      colorValue: 0xFF7A4FFF,
      iconCode: 0xe1b2,
    );
    expect(vm.categories.any((c) => c.id == customCat.id), isTrue);

    await vm.clearAllLocalData();
    expect(clearedDb, isTrue);
    expect(vm.categories.any((c) => c.id == customCat.id), isFalse);
  });
}
