import 'package:material_ui/material_ui.dart';
import 'app/tempo_app.dart';
import 'core/localization/app_localizations.dart';
import 'data/database/database_helper.dart';
import 'data/repositories/category_repository.dart';
import 'data/repositories/event_repository.dart';
import 'data/repositories/habit_repository.dart';
import 'data/repositories/task_repository.dart';
import 'services/notification/notification_service.dart';
import 'services/storage/preferences_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferencesStore.create();
  final dbHelper = DatabaseHelper.instance;
  await dbHelper.database;

  final categoryRepository = SqliteCategoryRepository(dbHelper);
  final taskRepository = SqliteTaskRepository(dbHelper);
  final eventRepository = SqliteEventRepository(dbHelper);
  final habitRepository = SqliteHabitRepository(dbHelper);

  final notificationService = LocalNotificationService();
  try {
    await notificationService.initialize(localeCode: prefs.localeCode);
    final tasks = await taskRepository.getAllTasks();
    final events = await eventRepository.getAllEvents();
    final habits = await habitRepository.getAllHabitsWithStats();
    await notificationService.rescheduleAll(
      tasks: tasks,
      events: events,
      habits: habits.map((h) => h.habit).toList(),
      prefs: prefs,
      l10n: AppLocalizations.byCode(prefs.localeCode),
    );
  } catch (e) {
    debugPrint('Notification startup setup skipped: $e');
  }

  runApp(
    TempoApp(
      prefs: prefs,
      categoryRepository: categoryRepository,
      taskRepository: taskRepository,
      eventRepository: eventRepository,
      habitRepository: habitRepository,
      notificationService: notificationService,
      onClearDatabase: dbHelper.clearAllUserData,
    ),
  );
}
