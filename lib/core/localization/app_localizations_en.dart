import 'package:material_ui/material_ui.dart';
import 'app_localizations.dart';

class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn() : super(const Locale('en'));

  @override
  String get appName => 'Tempo';
  @override
  String get ok => 'OK';
  @override
  String get cancel => 'Cancel';
  @override
  String get save => 'Save';
  @override
  String get delete => 'Delete';
  @override
  String get edit => 'Edit';
  @override
  String get add => 'Add';
  @override
  String get close => 'Close';
  @override
  String get confirm => 'Confirm';
  @override
  String get retry => 'Retry';
  @override
  String get search => 'Search';
  @override
  String get clear => 'Clear';
  @override
  String get today => 'Today';
  @override
  String get tomorrow => 'Tomorrow';
  @override
  String get yesterday => 'Yesterday';
  @override
  String get none => 'None';
  @override
  String get optional => 'Optional';
  @override
  String get requiredField => 'This field is required';
  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get navDashboard => 'Home';
  @override
  String get navTasks => 'Tasks';
  @override
  String get navHabits => 'Habits';
  @override
  String get navCalendar => 'Calendar';
  @override
  String get navStats => 'Stats';
  @override
  String get settings => 'Settings';

  @override
  String get onboardingWelcomeTitle => 'Welcome to Tempo';
  @override
  String get onboardingWelcomeSubtitle =>
      'Organize your tasks, daily habits, and events in one calm, focused space.';
  @override
  String get onboardingNameLabel => 'What is your name?';
  @override
  String get onboardingNameHint => 'Enter your name';
  @override
  String get onboardingNameError => 'Please enter your name to continue';
  @override
  String get onboardingLanguageTitle => 'Preferred Language';
  @override
  String get onboardingFeatureTasksTitle => 'Smart Tasks & Reminders';
  @override
  String get onboardingFeatureTasksDesc =>
      'Prioritize your day with categories and local alerts.';
  @override
  String get onboardingFeatureHabitsTitle => 'Consistent Daily Habits';
  @override
  String get onboardingFeatureHabitsDesc =>
      'Track streaks and weekly progress effortlessly.';
  @override
  String get onboardingFeatureCalendarTitle => 'Calendar & Clear Insights';
  @override
  String get onboardingFeatureCalendarDesc =>
      'View daily, weekly, and monthly plans with real stats.';
  @override
  String get onboardingGetStarted => 'Get Started';
  @override
  String get arabicLabel => 'العربية';
  @override
  String get englishLabel => 'English';

  @override
  String greetingMorning(String name) => 'Good morning, $name';
  @override
  String greetingAfternoon(String name) => 'Good afternoon, $name';
  @override
  String greetingEvening(String name) => 'Good evening, $name';

  @override
  String get dailyOverview => 'Daily Overview';
  @override
  String get dailyProgress => 'Daily Progress';
  @override
  String tasksCompletedCount(int done, int total) => '$done of $total tasks';
  @override
  String habitsCompletedCount(int done, int total) => '$done of $total habits';
  @override
  String get quickAddTask => 'New Task';
  @override
  String get quickAddHabit => 'New Habit';
  @override
  String get quickAddEvent => 'New Event';
  @override
  String get todaysTasks => "Today's Tasks";
  @override
  String get upcomingEvents => 'Upcoming Events';
  @override
  String get dailyHabits => 'Daily Habits';
  @override
  String get upcomingReminders => 'Upcoming Reminders';
  @override
  String get noTasksToday => 'No tasks scheduled for today.';
  @override
  String get noUpcomingEvents => 'No upcoming events.';
  @override
  String get noHabitsToday => 'No habits scheduled for today.';
  @override
  String get noUpcomingReminders => 'No active upcoming reminders.';
  @override
  String get seeAll => 'See All';

  @override
  String get tasksTitle => 'Tasks';
  @override
  String get newTask => 'New Task';
  @override
  String get editTask => 'Edit Task';
  @override
  String get deleteTaskTitle => 'Delete Task';
  @override
  String get deleteTaskMessage => 'Are you sure you want to delete this task?';
  @override
  String get taskTitleLabel => 'Task title';
  @override
  String get taskTitleHint => 'e.g., Review Algorithms lecture';
  @override
  String get taskDescriptionLabel => 'Description';
  @override
  String get taskDescriptionHint => 'Add details or notes';
  @override
  String get dueDate => 'Date';
  @override
  String get dueTime => 'Time';
  @override
  String get priority => 'Priority';
  @override
  String get priorityLow => 'Low';
  @override
  String get priorityMedium => 'Medium';
  @override
  String get priorityHigh => 'High';
  @override
  String get priorityUrgent => 'Urgent';
  @override
  String get category => 'Category';
  @override
  String get noCategory => 'Uncategorized';
  @override
  String get addCustomCategory => 'New Category';
  @override
  String get filterAll => 'All';
  @override
  String get filterToday => 'Today';
  @override
  String get filterUpcoming => 'Upcoming';
  @override
  String get filterCompleted => 'Completed';
  @override
  String get filterOverdue => 'Overdue';
  @override
  String get searchTasksHint => 'Search tasks...';
  @override
  String get allCategories => 'All Categories';
  @override
  String get allPriorities => 'All Priorities';
  @override
  String get setReminder => 'Enable Reminder';
  @override
  String get reminderAtTime => 'At due time';
  @override
  String reminderMinutesBefore(int minutes) => '$minutes min before';
  @override
  String get emptyTasksTitle => 'No matching tasks';
  @override
  String get emptyTasksSubtitle =>
      'Add a new task or adjust your filters and search.';
  @override
  String get overdueBadge => 'Overdue';

  @override
  String get categoriesTitle => 'Manage Categories';
  @override
  String get newCategory => 'New Category';
  @override
  String get editCategory => 'Edit Category';
  @override
  String get deleteCategoryTitle => 'Delete Category';
  @override
  String get deleteCategoryMessage =>
      'The category will be removed while keeping its tasks uncategorized.';
  @override
  String get categoryNameLabel => 'Category name';
  @override
  String get categoryNameHint => 'e.g., University Projects';
  @override
  String get chooseColor => 'Choose Color';
  @override
  String get chooseIcon => 'Choose Icon';

  @override
  String get habitsTitle => 'Habits';
  @override
  String get newHabit => 'New Habit';
  @override
  String get editHabit => 'Edit Habit';
  @override
  String get deleteHabitTitle => 'Delete Habit';
  @override
  String get deleteHabitMessage =>
      'This will permanently delete the habit and its completion history.';
  @override
  String get habitNameLabel => 'Habit name';
  @override
  String get habitNameHint => 'e.g., Read 20 pages';
  @override
  String get repeatDays => 'Repeat Days';
  @override
  String get selectAtLeastOneDay => 'Select at least one day';
  @override
  String get everyDay => 'Every day';
  @override
  String get currentStreak => 'Current Streak';
  @override
  String get longestStreak => 'Longest Streak';
  @override
  String daysStreak(int days) => '$days d';
  @override
  String get weeklyProgress => 'Weekly Progress';
  @override
  String get completionHistory => 'Completion History (Last 28 Days)';
  @override
  String get habitReminder => 'Daily Habit Reminder';
  @override
  String get emptyHabitsTitle => 'Build lasting habits';
  @override
  String get emptyHabitsSubtitle =>
      'Create habits like studying, reading, or hydration and track your streaks.';
  @override
  String get habitCompletedToday => 'Done today';
  @override
  String get markDone => 'Complete';
  @override
  String get scheduledToday => 'Scheduled Today';
  @override
  String get allHabits => 'All Habits';
  @override
  String get habitSuggestionsLabel => 'Quick Ideas';
  @override
  List<String> get habitSuggestions => const <String>[
    'Studying',
    'Reading',
    'Exercising',
    'Drink Water',
  ];

  @override
  List<String> get weekdayShortNames => const <String>[
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  @override
  String weekdayShort(int isoWeekday) =>
      weekdayShortNames[(isoWeekday - 1).clamp(0, 6)];

  @override
  String get calendarTitle => 'Calendar';
  @override
  String get monthView => 'Month';
  @override
  String get weekView => 'Week';
  @override
  String get dayView => 'Day';
  @override
  String get agendaForDate => 'Agenda';
  @override
  String get emptyAgendaTitle => 'Clear schedule';
  @override
  String get emptyAgendaSubtitle =>
      'No tasks or events scheduled for this date.';
  @override
  String get newEvent => 'New Event';
  @override
  String get editEvent => 'Edit Event';
  @override
  String get deleteEventTitle => 'Delete Event';
  @override
  String get deleteEventMessage =>
      'Are you sure you want to delete this event?';
  @override
  String get eventTitleLabel => 'Event title';
  @override
  String get eventTitleHint => 'e.g., Project sync meeting';
  @override
  String get eventDescriptionLabel => 'Description';
  @override
  String get eventDate => 'Event Date';
  @override
  String get startTime => 'Start Time';
  @override
  String get endTime => 'End Time';
  @override
  String get invalidTimeRange => 'End time must be after start time';
  @override
  String get locationLabel => 'Location';
  @override
  String get locationHint => 'e.g., Room 3 or Online';
  @override
  String get eventBadge => 'Event';
  @override
  String get taskBadge => 'Task';

  @override
  String get statsTitle => 'Statistics';
  @override
  String get tasksCompleted => 'Tasks Completed';
  @override
  String get tasksRemaining => 'Tasks Remaining';
  @override
  String get completionRate => 'Completion Rate';
  @override
  String get habitConsistency => 'Habit Consistency';
  @override
  String get bestStreak => 'Best Streak';
  @override
  String get weeklyProductivity => 'Weekly Productivity';
  @override
  String get dailyTrend => 'Daily Completion Trend (Last 7 Days)';
  @override
  String get habitBreakdown => 'Habit Consistency';
  @override
  String get emptyStatsTitle => 'Not enough data yet';
  @override
  String get emptyStatsSubtitle =>
      'Create and complete tasks or habits to see your real productivity trends.';
  @override
  String last7DaysCompleted(int count) => '$count completed in last 7 days';

  @override
  String get settingsTitle => 'Settings';
  @override
  String get profileSection => 'Profile';
  @override
  String get userNameLabel => 'Name';
  @override
  String get editNameTitle => 'Edit Name';
  @override
  String get appearanceSection => 'Appearance & Language';
  @override
  String get languageLabel => 'Language';
  @override
  String get themeLabel => 'Theme';
  @override
  String get themeDark => 'Dark';
  @override
  String get themeLight => 'Light';
  @override
  String get themeSystem => 'System';
  @override
  String get notificationsSection => 'Notifications & Reminders';
  @override
  String get enableNotifications => 'Enable Notifications';
  @override
  String get taskRemindersToggle => 'Task Reminders';
  @override
  String get eventRemindersToggle => 'Event Reminders';
  @override
  String get habitRemindersToggle => 'Habit Reminders';
  @override
  String get notificationPermissionStatus => 'Notification Permission';
  @override
  String get permissionGranted => 'Granted';
  @override
  String get permissionMissing => 'Not Granted';
  @override
  String get requestPermission => 'Grant';
  @override
  String get exactAlarmPermission => 'Exact Alarms';
  @override
  String get rescheduleReminders => 'Reschedule All Reminders';
  @override
  String get remindersRescheduledMessage => 'Active reminders rescheduled.';
  @override
  String get dataSection => 'Data & Categories';
  @override
  String get manageCategories => 'Manage Categories';
  @override
  String get localDataSummary => 'Local Data Summary';
  @override
  String localDataCounts(int tasks, int events, int habits) =>
      '$tasks tasks • $events events • $habits habits';
  @override
  String get clearAllData => 'Clear All Local Data';
  @override
  String get clearAllDataTitle => 'Clear All Data';
  @override
  String get clearAllDataMessage =>
      'This will permanently delete all tasks, events, habits, and custom categories from this device.';
  @override
  String get dataClearedMessage => 'All local data has been cleared.';
  @override
  String get aboutSection => 'About';
  @override
  String get aboutTempoDesc =>
      'Tempo is a local-first personal time management app built for speed, clarity, and privacy.';
  @override
  String get versionLabel => 'Version';
  @override
  String get storageModeLabel => 'Storage';
  @override
  String get storageModeValue => 'Local Only (SQLite)';

  @override
  String get notifTaskChannelName => 'Task Reminders';
  @override
  String get notifTaskChannelDesc => 'Alerts for upcoming task due times';
  @override
  String get notifEventChannelName => 'Event Reminders';
  @override
  String get notifEventChannelDesc => 'Alerts for scheduled calendar events';
  @override
  String get notifHabitChannelName => 'Habit Reminders';
  @override
  String get notifHabitChannelDesc => 'Daily reminders for your scheduled habits';
  @override
  String get notifTaskReminderTitle => 'Task Reminder';
  @override
  String get notifEventReminderTitle => 'Event Reminder';
  @override
  String get notifHabitReminderTitle => 'Habit Time';
  @override
  String notifHabitReminderBody(String habitName) =>
      'Keep your streak going: $habitName';
}
