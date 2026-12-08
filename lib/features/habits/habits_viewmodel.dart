import 'package:material_ui/material_ui.dart';
import '../../core/localization/app_localizations.dart';
import '../../data/models/habit_model.dart';
import '../../data/repositories/habit_repository.dart';
import '../../services/notification/notification_service.dart';
import '../../services/storage/preferences_service.dart';

class HabitsViewModel extends ChangeNotifier {
  HabitsViewModel({
    required HabitRepository repository,
    required NotificationScheduler notificationService,
    required PreferencesStore prefs,
  })  : _habitRepo = repository,
        _notifications = notificationService,
        _prefsStore = prefs;

  final HabitRepository _habitRepo;
  final NotificationScheduler _notifications;
  final PreferencesStore _prefsStore;

  List<HabitWithStats> _habits = <HabitWithStats>[];
  bool _isLoading = false;
  String? _errorMessage;

  List<HabitWithStats> get habits => List.unmodifiable(_habits);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<HabitWithStats> scheduledForDate(DateTime date) {
    return _habits.where((h) => h.habit.isScheduledOn(date)).toList();
  }

  Future<void> loadHabits() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _habits = await _habitRepo.getAllHabitsWithStats();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> saveHabit(HabitModel habit) async {
    _errorMessage = null;
    try {
      final saved = habit.id == null
          ? await _habitRepo.createHabit(habit)
          : await _updateAndReturn(habit);

      await _syncHabitNotifications(saved);
      _habits = await _habitRepo.getAllHabitsWithStats();
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<HabitModel> _updateAndReturn(HabitModel habit) async {
    await _habitRepo.updateHabit(habit);
    return habit;
  }

  Future<void> toggleHabitOnDate(HabitWithStats item, DateTime date) async {
    final habitId = item.habit.id;
    if (habitId == null) return;
    final next = !item.isCompletedOn(date);
    await _habitRepo.setHabitCompletedOn(habitId, date, next);
    _habits = await _habitRepo.getAllHabitsWithStats();
    notifyListeners();
  }

  Future<void> deleteHabit(int id) async {
    await _habitRepo.deleteHabit(id);
    await _notifications.cancelHabitReminders(id);
    _habits = await _habitRepo.getAllHabitsWithStats();
    notifyListeners();
  }

  Future<void> _syncHabitNotifications(HabitModel habit) async {
    if (habit.id == null) return;
    if (!_prefsStore.notificationsEnabled ||
        !_prefsStore.habitRemindersEnabled) {
      await _notifications.cancelHabitReminders(habit.id!);
      return;
    }
    final l10n = AppLocalizations.byCode(_prefsStore.localeCode);
    await _notifications.scheduleHabitReminders(habit, l10n);
  }
}
