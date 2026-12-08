import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../core/localization/app_localizations.dart';
import '../core/theme/app_theme.dart';
import '../data/repositories/category_repository.dart';
import '../data/repositories/event_repository.dart';
import '../data/repositories/habit_repository.dart';
import '../data/repositories/task_repository.dart';
import '../features/calendar/calendar_viewmodel.dart';
import '../features/dashboard/dashboard_viewmodel.dart';
import '../features/habits/habits_viewmodel.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/settings/settings_viewmodel.dart';
import '../features/statistics/statistics_viewmodel.dart';
import '../features/tasks/tasks_viewmodel.dart';
import '../services/notification/notification_service.dart';
import '../services/storage/preferences_service.dart';
import 'main_shell_screen.dart';

class TempoApp extends StatelessWidget {
  const TempoApp({
    super.key,
    required this.prefs,
    required this.categoryRepository,
    required this.taskRepository,
    required this.eventRepository,
    required this.habitRepository,
    required this.notificationService,
    this.onClearDatabase,
    this.autoLoad = true,
  });

  final PreferencesStore prefs;
  final CategoryRepository categoryRepository;
  final TaskRepository taskRepository;
  final EventRepository eventRepository;
  final HabitRepository habitRepository;
  final NotificationScheduler notificationService;
  final Future<void> Function()? onClearDatabase;
  final bool autoLoad;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<PreferencesStore>.value(value: prefs),
        Provider<NotificationScheduler>.value(value: notificationService),
        ChangeNotifierProvider<SettingsViewModel>(
          create: (_) {
            final vm = SettingsViewModel(
              prefs: prefs,
              categoryRepository: categoryRepository,
              notificationService: notificationService,
              onClearDatabase: onClearDatabase,
            );
            if (autoLoad) {
              vm.load();
            }
            return vm;
          },
        ),
        ChangeNotifierProvider<TasksViewModel>(
          create: (_) {
            final vm = TasksViewModel(
              repository: taskRepository,
              notificationService: notificationService,
              prefs: prefs,
            );
            if (autoLoad) {
              vm.loadTasks();
            }
            return vm;
          },
        ),
        ChangeNotifierProvider<HabitsViewModel>(
          create: (_) {
            final vm = HabitsViewModel(
              repository: habitRepository,
              notificationService: notificationService,
              prefs: prefs,
            );
            if (autoLoad) {
              vm.loadHabits();
            }
            return vm;
          },
        ),
        ChangeNotifierProvider<CalendarViewModel>(
          create: (_) {
            final vm = CalendarViewModel(
              repository: eventRepository,
              notificationService: notificationService,
              prefs: prefs,
            );
            if (autoLoad) {
              vm.loadEvents();
            }
            return vm;
          },
        ),
        ChangeNotifierProxyProvider3<TasksViewModel, CalendarViewModel,
            HabitsViewModel, DashboardViewModel>(
          create: (_) => DashboardViewModel(),
          update: (_, tasks, calendar, habits, dashboard) {
            final vm = dashboard ?? DashboardViewModel();
            vm.updateFromData(
              tasks: tasks.allTasks,
              events: calendar.allEvents,
              habits: habits.habits,
            );
            return vm;
          },
        ),
        ChangeNotifierProxyProvider3<TasksViewModel, CalendarViewModel,
            HabitsViewModel, StatisticsViewModel>(
          create: (_) => StatisticsViewModel(),
          update: (_, tasks, calendar, habits, stats) {
            final vm = stats ?? StatisticsViewModel();
            vm.updateFromData(
              tasks: tasks.allTasks,
              events: calendar.allEvents,
              habits: habits.habits,
            );
            return vm;
          },
        ),
      ],
      child: Consumer<SettingsViewModel>(
        builder: (context, settings, _) {
          return MaterialApp(
            title: 'Tempo',
            debugShowCheckedModeBanner: false,
            locale: settings.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            theme: AppTheme.lightTheme(),
            darkTheme: AppTheme.darkTheme(),
            themeMode: settings.themeMode,
            home: settings.onboardingCompleted
                ? const MainShellScreen()
                : const OnboardingScreen(),
          );
        },
      ),
    );
  }
}
