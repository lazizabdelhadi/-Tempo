import 'package:material_ui/material_ui.dart';
import '../../core/localization/app_localizations.dart';
import '../../data/models/task_model.dart';
import '../../data/repositories/task_repository.dart';
import '../../services/notification/notification_service.dart';
import '../../services/storage/preferences_service.dart';

enum TaskFilterTab { all, today, upcoming, completed, overdue }

class TasksViewModel extends ChangeNotifier {
  TasksViewModel({
    required TaskRepository repository,
    required NotificationScheduler notificationService,
    required PreferencesStore prefs,
  })  : _taskRepo = repository,
        _notifications = notificationService,
        _prefsStore = prefs;

  final TaskRepository _taskRepo;
  final NotificationScheduler _notifications;
  final PreferencesStore _prefsStore;

  List<TaskModel> _tasks = <TaskModel>[];
  TaskFilterTab _filterTab = TaskFilterTab.all;
  String _searchQuery = '';
  int? _categoryFilterId;
  TaskPriority? _priorityFilter;
  bool _isLoading = false;
  String? _errorMessage;

  List<TaskModel> get allTasks => List.unmodifiable(_tasks);
  TaskFilterTab get filterTab => _filterTab;
  String get searchQuery => _searchQuery;
  int? get categoryFilterId => _categoryFilterId;
  TaskPriority? get priorityFilter => _priorityFilter;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<TaskModel> filteredTasks([DateTime? nowOverride]) {
    final now = nowOverride ?? DateTime.now();
    final query = _searchQuery.trim().toLowerCase();

    return _tasks.where((task) {
      final matchesTab = switch (_filterTab) {
        TaskFilterTab.all => true,
        TaskFilterTab.today => task.isDueToday(now),
        TaskFilterTab.upcoming => task.isUpcoming(now),
        TaskFilterTab.completed => task.isCompleted,
        TaskFilterTab.overdue => task.isOverdue(now),
      };
      if (!matchesTab) return false;

      if (_categoryFilterId != null && task.categoryId != _categoryFilterId) {
        return false;
      }

      if (_priorityFilter != null && task.priority != _priorityFilter) {
        return false;
      }

      if (query.isNotEmpty) {
        final titleMatch = task.title.toLowerCase().contains(query);
        final descMatch = task.description.toLowerCase().contains(query);
        if (!titleMatch && !descMatch) return false;
      }

      return true;
    }).toList();
  }

  Future<void> loadTasks() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _tasks = await _taskRepo.getAllTasks();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setFilterTab(TaskFilterTab tab) {
    if (_filterTab == tab) return;
    _filterTab = tab;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void setCategoryFilter(int? categoryId) {
    _categoryFilterId = categoryId;
    notifyListeners();
  }

  void setPriorityFilter(TaskPriority? priority) {
    _priorityFilter = priority;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _categoryFilterId = null;
    _priorityFilter = null;
    notifyListeners();
  }

  Future<void> saveTask(TaskModel task) async {
    _errorMessage = null;
    try {
      final saved = task.id == null
          ? await _taskRepo.createTask(task)
          : await _updateAndReturn(task);

      await _syncTaskNotification(saved);
      _tasks = await _taskRepo.getAllTasks();
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<TaskModel> _updateAndReturn(TaskModel task) async {
    await _taskRepo.updateTask(task);
    return task;
  }

  Future<void> toggleTaskCompletion(TaskModel task) async {
    final id = task.id;
    if (id == null) return;
    final nextCompleted = !task.isCompleted;
    await _taskRepo.toggleTaskCompletion(id, nextCompleted);
    if (nextCompleted) {
      await _notifications.cancelTaskReminder(id);
    } else {
      await _syncTaskNotification(task.copyWith(isCompleted: false));
    }
    _tasks = await _taskRepo.getAllTasks();
    notifyListeners();
  }

  Future<void> deleteTask(int id) async {
    await _taskRepo.deleteTask(id);
    await _notifications.cancelTaskReminder(id);
    _tasks = await _taskRepo.getAllTasks();
    notifyListeners();
  }

  Future<void> _syncTaskNotification(TaskModel task) async {
    if (task.id == null) return;
    if (!_prefsStore.notificationsEnabled ||
        !_prefsStore.taskRemindersEnabled) {
      await _notifications.cancelTaskReminder(task.id!);
      return;
    }
    final l10n = AppLocalizations.byCode(_prefsStore.localeCode);
    await _notifications.scheduleTaskReminder(task, l10n);
  }
}
