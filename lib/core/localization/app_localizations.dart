import 'package:material_ui/material_ui.dart';
import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

abstract class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  static AppLocalizations of(BuildContext context) {
    final instance = Localizations.of<AppLocalizations>(context, AppLocalizations);
    assert(instance != null, 'No AppLocalizations found in context');
    return instance!;
  }

  static AppLocalizations byCode(String code) {
    return code == 'en' ? AppLocalizationsEn() : AppLocalizationsAr();
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  bool get isArabic => locale.languageCode == 'ar';
  String get localeCode => locale.languageCode;

  // General
  String get appName;
  String get ok;
  String get cancel;
  String get save;
  String get delete;
  String get edit;
  String get add;
  String get close;
  String get confirm;
  String get retry;
  String get search;
  String get clear;
  String get today;
  String get tomorrow;
  String get yesterday;
  String get none;
  String get optional;
  String get requiredField;
  String get errorGeneric;

  // Navigation
  String get navDashboard;
  String get navTasks;
  String get navHabits;
  String get navCalendar;
  String get navStats;
  String get settings;

  // Onboarding
  String get onboardingWelcomeTitle;
  String get onboardingWelcomeSubtitle;
  String get onboardingNameLabel;
  String get onboardingNameHint;
  String get onboardingNameError;
  String get onboardingLanguageTitle;
  String get onboardingFeatureTasksTitle;
  String get onboardingFeatureTasksDesc;
  String get onboardingFeatureHabitsTitle;
  String get onboardingFeatureHabitsDesc;
  String get onboardingFeatureCalendarTitle;
  String get onboardingFeatureCalendarDesc;
  String get onboardingGetStarted;
  String get arabicLabel;
  String get englishLabel;

  // Greetings
  String greetingMorning(String name);
  String greetingAfternoon(String name);
  String greetingEvening(String name);

  // Dashboard
  String get dailyOverview;
  String get dailyProgress;
  String tasksCompletedCount(int done, int total);
  String habitsCompletedCount(int done, int total);
  String get quickAddTask;
  String get quickAddHabit;
  String get quickAddEvent;
  String get todaysTasks;
  String get upcomingEvents;
  String get dailyHabits;
  String get upcomingReminders;
  String get noTasksToday;
  String get noUpcomingEvents;
  String get noHabitsToday;
  String get noUpcomingReminders;
  String get seeAll;

  // Tasks
  String get tasksTitle;
  String get newTask;
  String get editTask;
  String get deleteTaskTitle;
  String get deleteTaskMessage;
  String get taskTitleLabel;
  String get taskTitleHint;
  String get taskDescriptionLabel;
  String get taskDescriptionHint;
  String get dueDate;
  String get dueTime;
  String get priority;
  String get priorityLow;
  String get priorityMedium;
  String get priorityHigh;
  String get priorityUrgent;
  String get category;
  String get noCategory;
  String get addCustomCategory;
  String get filterAll;
  String get filterToday;
  String get filterUpcoming;
  String get filterCompleted;
  String get filterOverdue;
  String get searchTasksHint;
  String get allCategories;
  String get allPriorities;
  String get setReminder;
  String get reminderAtTime;
  String reminderMinutesBefore(int minutes);
  String get emptyTasksTitle;
  String get emptyTasksSubtitle;
  String get overdueBadge;

  // Categories
  String get categoriesTitle;
  String get newCategory;
  String get editCategory;
  String get deleteCategoryTitle;
  String get deleteCategoryMessage;
  String get categoryNameLabel;
  String get categoryNameHint;
  String get chooseColor;
  String get chooseIcon;

  // Habits
  String get habitsTitle;
  String get newHabit;
  String get editHabit;
  String get deleteHabitTitle;
  String get deleteHabitMessage;
  String get habitNameLabel;
  String get habitNameHint;
  String get repeatDays;
  String get selectAtLeastOneDay;
  String get everyDay;
  String get currentStreak;
  String get longestStreak;
  String daysStreak(int days);
  String get weeklyProgress;
  String get completionHistory;
  String get habitReminder;
  String get emptyHabitsTitle;
  String get emptyHabitsSubtitle;
  String get habitCompletedToday;
  String get markDone;
  String get scheduledToday;
  String get allHabits;
  String get habitSuggestionsLabel;
  List<String> get habitSuggestions;

  // Weekdays short (Mon..Sun)
  List<String> get weekdayShortNames;
  String weekdayShort(int isoWeekday);

  // Calendar & Events
  String get calendarTitle;
  String get monthView;
  String get weekView;
  String get dayView;
  String get agendaForDate;
  String get emptyAgendaTitle;
  String get emptyAgendaSubtitle;
  String get newEvent;
  String get editEvent;
  String get deleteEventTitle;
  String get deleteEventMessage;
  String get eventTitleLabel;
  String get eventTitleHint;
  String get eventDescriptionLabel;
  String get eventDate;
  String get startTime;
  String get endTime;
  String get invalidTimeRange;
  String get locationLabel;
  String get locationHint;
  String get eventBadge;
  String get taskBadge;

  // Statistics
  String get statsTitle;
  String get tasksCompleted;
  String get tasksRemaining;
  String get completionRate;
  String get habitConsistency;
  String get bestStreak;
  String get weeklyProductivity;
  String get dailyTrend;
  String get habitBreakdown;
  String get emptyStatsTitle;
  String get emptyStatsSubtitle;
  String last7DaysCompleted(int count);

  // Settings
  String get settingsTitle;
  String get profileSection;
  String get userNameLabel;
  String get editNameTitle;
  String get appearanceSection;
  String get languageLabel;
  String get themeLabel;
  String get themeDark;
  String get themeLight;
  String get themeSystem;
  String get notificationsSection;
  String get enableNotifications;
  String get taskRemindersToggle;
  String get eventRemindersToggle;
  String get habitRemindersToggle;
  String get notificationPermissionStatus;
  String get permissionGranted;
  String get permissionMissing;
  String get requestPermission;
  String get exactAlarmPermission;
  String get rescheduleReminders;
  String get remindersRescheduledMessage;
  String get dataSection;
  String get manageCategories;
  String get localDataSummary;
  String localDataCounts(int tasks, int events, int habits);
  String get clearAllData;
  String get clearAllDataTitle;
  String get clearAllDataMessage;
  String get dataClearedMessage;
  String get aboutSection;
  String get aboutTempoDesc;
  String get versionLabel;
  String get storageModeLabel;
  String get storageModeValue;

  // Notifications text
  String get notifTaskChannelName;
  String get notifTaskChannelDesc;
  String get notifEventChannelName;
  String get notifEventChannelDesc;
  String get notifHabitChannelName;
  String get notifHabitChannelDesc;
  String get notifTaskReminderTitle;
  String get notifEventReminderTitle;
  String get notifHabitReminderTitle;
  String notifHabitReminderBody(String habitName);
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      locale.languageCode == 'ar' || locale.languageCode == 'en';

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations.byCode(locale.languageCode);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
