import 'package:material_ui/material_ui.dart';
import '../../core/localization/app_localizations.dart';
import '../../data/models/category_model.dart';
import '../../data/repositories/category_repository.dart';
import '../../services/notification/notification_service.dart';
import '../../services/storage/preferences_service.dart';

class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel({
    required this._prefs,
    required CategoryRepository categoryRepository,
    required NotificationScheduler notificationService,
    Future<void> Function()? onClearDatabase,
  })  : _categoryRepo = categoryRepository,
        _notifications = notificationService,
        _clearDatabaseCallback = onClearDatabase;

  final PreferencesStore _prefs;
  final CategoryRepository _categoryRepo;
  final NotificationScheduler _notifications;
  final Future<void> Function()? _clearDatabaseCallback;

  List<CategoryModel> _categories = <CategoryModel>[];
  NotificationPermissionStatus _permissionStatus =
      const NotificationPermissionStatus(
    notificationsAllowed: false,
    exactAlarmsAllowed: false,
  );
  bool _isLoading = false;
  String? _errorMessage;

  String get userName => _prefs.userName;
  bool get onboardingCompleted => _prefs.onboardingCompleted;
  String get localeCode => _prefs.localeCode;
  Locale get locale => Locale(_prefs.localeCode);
  ThemeMode get themeMode => _prefs.themeMode;
  bool get notificationsEnabled => _prefs.notificationsEnabled;
  bool get taskRemindersEnabled => _prefs.taskRemindersEnabled;
  bool get eventRemindersEnabled => _prefs.eventRemindersEnabled;
  bool get habitRemindersEnabled => _prefs.habitRemindersEnabled;
  List<CategoryModel> get categories => List.unmodifiable(_categories);
  NotificationPermissionStatus get permissionStatus => _permissionStatus;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  AppLocalizations get l10n => AppLocalizations.byCode(localeCode);

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _categories = await _categoryRepo.getAllCategories();
      _permissionStatus = await _notifications.getPermissionStatus();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshPermissionStatus() async {
    try {
      _permissionStatus = await _notifications.getPermissionStatus();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> completeOnboarding({
    required String name,
    required String languageCode,
  }) async {
    await _prefs.setUserName(name.trim());
    await _prefs.setLocaleCode(languageCode);
    await _prefs.setOnboardingCompleted(true);
    await _notifications.initialize(localeCode: languageCode);
    notifyListeners();
  }

  Future<void> updateUserName(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    await _prefs.setUserName(trimmed);
    notifyListeners();
  }

  Future<void> setLocaleCode(String code) async {
    await _prefs.setLocaleCode(code);
    await _notifications.initialize(localeCode: code);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _prefs.setThemeMode(mode);
    notifyListeners();
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    await _prefs.setNotificationsEnabled(enabled);
    if (enabled) {
      await requestNotificationPermission();
    }
    notifyListeners();
  }

  Future<void> setTaskRemindersEnabled(bool enabled) async {
    await _prefs.setTaskRemindersEnabled(enabled);
    notifyListeners();
  }

  Future<void> setEventRemindersEnabled(bool enabled) async {
    await _prefs.setEventRemindersEnabled(enabled);
    notifyListeners();
  }

  Future<void> setHabitRemindersEnabled(bool enabled) async {
    await _prefs.setHabitRemindersEnabled(enabled);
    notifyListeners();
  }

  Future<bool> requestNotificationPermission() async {
    final granted = await _notifications.requestNotificationPermission();
    await refreshPermissionStatus();
    return granted;
  }

  Future<bool> requestExactAlarmPermission() async {
    final granted = await _notifications.requestExactAlarmPermission();
    await refreshPermissionStatus();
    return granted;
  }

  Future<CategoryModel> addCategory({
    required String name,
    required int colorValue,
    required int iconCode,
  }) async {
    final created = await _categoryRepo.createCategory(
      CategoryModel(
        name: name.trim(),
        colorValue: colorValue,
        iconCode: iconCode,
        isDefault: false,
        createdAt: DateTime.now(),
      ),
    );
    _categories = await _categoryRepo.getAllCategories();
    notifyListeners();
    return created;
  }

  Future<void> updateCategory(CategoryModel category) async {
    await _categoryRepo.updateCategory(category);
    _categories = await _categoryRepo.getAllCategories();
    notifyListeners();
  }

  Future<void> deleteCategory(int id) async {
    await _categoryRepo.deleteCategory(id);
    _categories = await _categoryRepo.getAllCategories();
    notifyListeners();
  }

  CategoryModel? categoryById(int? id) {
    if (id == null) return null;
    for (final c in _categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  Future<void> clearAllLocalData() async {
    await _notifications.cancelAll();
    if (_clearDatabaseCallback != null) {
      await _clearDatabaseCallback();
    }
    await _prefs.resetAllKeepingDefaults();
    _categories = await _categoryRepo.getAllCategories();
    notifyListeners();
  }
}
