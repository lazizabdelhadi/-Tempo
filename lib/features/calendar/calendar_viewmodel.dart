import 'package:material_ui/material_ui.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/utils/date_time_utils.dart';
import '../../data/models/event_model.dart';
import '../../data/repositories/event_repository.dart';
import '../../services/notification/notification_service.dart';
import '../../services/storage/preferences_service.dart';

enum CalendarViewMode { month, week, day }

class CalendarViewModel extends ChangeNotifier {
  CalendarViewModel({
    required EventRepository repository,
    required NotificationScheduler notificationService,
    required PreferencesStore prefs,
  })  : _eventRepo = repository,
        _notifications = notificationService,
        _prefsStore = prefs;

  final EventRepository _eventRepo;
  final NotificationScheduler _notifications;
  final PreferencesStore _prefsStore;

  List<EventModel> _events = <EventModel>[];
  CalendarViewMode _viewMode = CalendarViewMode.month;
  DateTime _selectedDate = DateTimeUtils.dateOnly(DateTime.now());
  DateTime _focusedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  bool _isLoading = false;
  String? _errorMessage;

  List<EventModel> get allEvents => List.unmodifiable(_events);
  CalendarViewMode get viewMode => _viewMode;
  DateTime get selectedDate => _selectedDate;
  DateTime get focusedMonth => _focusedMonth;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<EventModel> eventsForDate(DateTime date) {
    return _events
        .where((e) => DateTimeUtils.isSameDay(e.eventDate, date))
        .toList();
  }

  Future<void> loadEvents() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _events = await _eventRepo.getAllEvents();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setViewMode(CalendarViewMode mode) {
    if (_viewMode == mode) return;
    _viewMode = mode;
    notifyListeners();
  }

  void selectDate(DateTime date) {
    _selectedDate = DateTimeUtils.dateOnly(date);
    _focusedMonth = DateTime(date.year, date.month);
    notifyListeners();
  }

  void goToToday() {
    selectDate(DateTime.now());
  }

  void stepPrevious() {
    switch (_viewMode) {
      case CalendarViewMode.month:
        _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month - 1);
        _selectedDate = DateTime(_focusedMonth.year, _focusedMonth.month, 1);
        break;
      case CalendarViewMode.week:
        selectDate(_selectedDate.subtract(const Duration(days: 7)));
        break;
      case CalendarViewMode.day:
        selectDate(_selectedDate.subtract(const Duration(days: 1)));
        break;
    }
    notifyListeners();
  }

  void stepNext() {
    switch (_viewMode) {
      case CalendarViewMode.month:
        _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + 1);
        _selectedDate = DateTime(_focusedMonth.year, _focusedMonth.month, 1);
        break;
      case CalendarViewMode.week:
        selectDate(_selectedDate.add(const Duration(days: 7)));
        break;
      case CalendarViewMode.day:
        selectDate(_selectedDate.add(const Duration(days: 1)));
        break;
    }
    notifyListeners();
  }

  Future<void> saveEvent(EventModel event) async {
    _errorMessage = null;
    try {
      final saved = event.id == null
          ? await _eventRepo.createEvent(event)
          : await _updateAndReturn(event);

      await _syncEventNotification(saved);
      _events = await _eventRepo.getAllEvents();
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<EventModel> _updateAndReturn(EventModel event) async {
    await _eventRepo.updateEvent(event);
    return event;
  }

  Future<void> deleteEvent(int id) async {
    await _eventRepo.deleteEvent(id);
    await _notifications.cancelEventReminder(id);
    _events = await _eventRepo.getAllEvents();
    notifyListeners();
  }

  Future<void> _syncEventNotification(EventModel event) async {
    if (event.id == null) return;
    if (!_prefsStore.notificationsEnabled ||
        !_prefsStore.eventRemindersEnabled) {
      await _notifications.cancelEventReminder(event.id!);
      return;
    }
    final l10n = AppLocalizations.byCode(_prefsStore.localeCode);
    await _notifications.scheduleEventReminder(event, l10n);
  }
}
