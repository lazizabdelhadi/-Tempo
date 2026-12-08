import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class PreferencesStore {
  String get userName;
  bool get onboardingCompleted;
  String get localeCode;
  ThemeMode get themeMode;
  bool get notificationsEnabled;
  bool get taskRemindersEnabled;
  bool get eventRemindersEnabled;
  bool get habitRemindersEnabled;

  Future<void> setUserName(String value);
  Future<void> setOnboardingCompleted(bool value);
  Future<void> setLocaleCode(String value);
  Future<void> setThemeMode(ThemeMode value);
  Future<void> setNotificationsEnabled(bool value);
  Future<void> setTaskRemindersEnabled(bool value);
  Future<void> setEventRemindersEnabled(bool value);
  Future<void> setHabitRemindersEnabled(bool value);
  Future<void> resetAllKeepingDefaults();
}

class SharedPreferencesStore implements PreferencesStore {
  SharedPreferencesStore(this._prefs);

  final SharedPreferences _prefs;

  static const String _keyUserName = 'tempo_user_name';
  static const String _keyOnboarding = 'tempo_onboarding_completed';
  static const String _keyLocale = 'tempo_locale_code';
  static const String _keyThemeMode = 'tempo_theme_mode';
  static const String _keyNotificationsEnabled = 'tempo_notif_enabled';
  static const String _keyTaskReminders = 'tempo_task_reminders';
  static const String _keyEventReminders = 'tempo_event_reminders';
  static const String _keyHabitReminders = 'tempo_habit_reminders';

  static Future<SharedPreferencesStore> create() async {
    final prefs = await SharedPreferences.getInstance();
    return SharedPreferencesStore(prefs);
  }

  @override
  String get userName => _prefs.getString(_keyUserName) ?? '';

  @override
  bool get onboardingCompleted => _prefs.getBool(_keyOnboarding) ?? false;

  @override
  String get localeCode => _prefs.getString(_keyLocale) ?? 'ar';

  @override
  ThemeMode get themeMode {
    final raw = _prefs.getString(_keyThemeMode) ?? 'dark';
    return switch (raw) {
      'light' => ThemeMode.light,
      'system' => ThemeMode.system,
      _ => ThemeMode.dark,
    };
  }

  @override
  bool get notificationsEnabled =>
      _prefs.getBool(_keyNotificationsEnabled) ?? true;

  @override
  bool get taskRemindersEnabled => _prefs.getBool(_keyTaskReminders) ?? true;

  @override
  bool get eventRemindersEnabled => _prefs.getBool(_keyEventReminders) ?? true;

  @override
  bool get habitRemindersEnabled => _prefs.getBool(_keyHabitReminders) ?? true;

  @override
  Future<void> setUserName(String value) async {
    await _prefs.setString(_keyUserName, value.trim());
  }

  @override
  Future<void> setOnboardingCompleted(bool value) async {
    await _prefs.setBool(_keyOnboarding, value);
  }

  @override
  Future<void> setLocaleCode(String value) async {
    await _prefs.setString(_keyLocale, value == 'en' ? 'en' : 'ar');
  }

  @override
  Future<void> setThemeMode(ThemeMode value) async {
    final raw = switch (value) {
      ThemeMode.light => 'light',
      ThemeMode.system => 'system',
      ThemeMode.dark => 'dark',
    };
    await _prefs.setString(_keyThemeMode, raw);
  }

  @override
  Future<void> setNotificationsEnabled(bool value) async {
    await _prefs.setBool(_keyNotificationsEnabled, value);
  }

  @override
  Future<void> setTaskRemindersEnabled(bool value) async {
    await _prefs.setBool(_keyTaskReminders, value);
  }

  @override
  Future<void> setEventRemindersEnabled(bool value) async {
    await _prefs.setBool(_keyEventReminders, value);
  }

  @override
  Future<void> setHabitRemindersEnabled(bool value) async {
    await _prefs.setBool(_keyHabitReminders, value);
  }

  @override
  Future<void> resetAllKeepingDefaults() async {
    // Keep user profile, language, and theme; no extra task prefs to wipe.
  }
}
