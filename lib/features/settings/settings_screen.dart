import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../services/notification/notification_service.dart';
import '../../services/storage/preferences_service.dart';
import '../../shared/widgets/confirm_dialog.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/tempo_card.dart';
import '../calendar/calendar_viewmodel.dart';
import '../habits/habits_viewmodel.dart';
import '../tasks/tasks_viewmodel.dart';
import 'categories_management_screen.dart';
import 'settings_viewmodel.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<SettingsViewModel>().refreshPermissionStatus();
      }
    });
  }

  Future<void> _editName(SettingsViewModel settings) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController(text: settings.userName);

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.editNameTitle),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            labelText: l10n.userNameLabel,
            hintText: l10n.onboardingNameHint,
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.trim().isEmpty) return;
              await settings.updateUserName(controller.text);
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }

  Future<void> _rescheduleAll() async {
    final l10n = AppLocalizations.of(context);
    final tasks = context.read<TasksViewModel>().allTasks;
    final events = context.read<CalendarViewModel>().allEvents;
    final habits =
        context.read<HabitsViewModel>().habits.map((h) => h.habit).toList();
    final prefs = context.read<PreferencesStore>();
    final scheduler = context.read<NotificationScheduler>();

    await scheduler.rescheduleAll(
      tasks: tasks,
      events: events,
      habits: habits,
      prefs: prefs,
      l10n: l10n,
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.remindersRescheduledMessage)),
      );
    }
  }

  Future<void> _clearAllData() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.clearAllDataTitle,
      message: l10n.clearAllDataMessage,
      confirmLabel: l10n.delete,
    );
    if (!confirmed || !mounted) return;

    final settings = context.read<SettingsViewModel>();
    final tasksVm = context.read<TasksViewModel>();
    final habitsVm = context.read<HabitsViewModel>();
    final calendarVm = context.read<CalendarViewModel>();

    await settings.clearAllLocalData();
    await Future.wait(<Future<void>>[
      tasksVm.loadTasks(),
      habitsVm.loadHabits(),
      calendarVm.loadEvents(),
    ]);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.dataClearedMessage)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ext = context.tempoTheme;
    final settings = context.watch<SettingsViewModel>();
    final tasksCount = context.watch<TasksViewModel>().allTasks.length;
    final eventsCount = context.watch<CalendarViewModel>().allEvents.length;
    final habitsCount = context.watch<HabitsViewModel>().habits.length;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: <Widget>[
          SectionHeader(title: l10n.profileSection),
          const SizedBox(height: 8),
          TempoCard(
            onTap: () => _editName(settings),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: <Widget>[
                CircleAvatar(
                  backgroundColor: AppColors.primary.withValues(alpha: 0.2),
                  child: const Icon(
                    Icons.person_outline_rounded,
                    color: AppColors.primaryLight,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.userNameLabel,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      Text(
                        settings.userName.isEmpty
                            ? l10n.appName
                            : settings.userName,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.edit_outlined, size: 18),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SectionHeader(title: l10n.appearanceSection),
          const SizedBox(height: 8),
          TempoCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.languageLabel,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                SegmentedButton<String>(
                  segments: <ButtonSegment<String>>[
                    ButtonSegment<String>(
                      value: 'ar',
                      label: Text(l10n.arabicLabel),
                    ),
                    ButtonSegment<String>(
                      value: 'en',
                      label: Text(l10n.englishLabel),
                    ),
                  ],
                  selected: <String>{settings.localeCode},
                  onSelectionChanged: (set) async {
                    await settings.setLocaleCode(set.first);
                    if (mounted) await _rescheduleAll();
                  },
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.themeLabel,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                SegmentedButton<ThemeMode>(
                  segments: <ButtonSegment<ThemeMode>>[
                    ButtonSegment<ThemeMode>(
                      value: ThemeMode.dark,
                      label: Text(l10n.themeDark),
                    ),
                    ButtonSegment<ThemeMode>(
                      value: ThemeMode.light,
                      label: Text(l10n.themeLight),
                    ),
                    ButtonSegment<ThemeMode>(
                      value: ThemeMode.system,
                      label: Text(l10n.themeSystem),
                    ),
                  ],
                  selected: <ThemeMode>{settings.themeMode},
                  onSelectionChanged: (set) => settings.setThemeMode(set.first),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SectionHeader(title: l10n.notificationsSection),
          const SizedBox(height: 8),
          TempoCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Column(
              children: <Widget>[
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.enableNotifications),
                  value: settings.notificationsEnabled,
                  onChanged: (v) async {
                    await settings.setNotificationsEnabled(v);
                    if (mounted) await _rescheduleAll();
                  },
                ),
                const Divider(height: 1),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.taskRemindersToggle),
                  value: settings.taskRemindersEnabled,
                  onChanged: settings.notificationsEnabled
                      ? (v) async {
                          await settings.setTaskRemindersEnabled(v);
                          if (mounted) await _rescheduleAll();
                        }
                      : null,
                ),
                const Divider(height: 1),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.eventRemindersToggle),
                  value: settings.eventRemindersEnabled,
                  onChanged: settings.notificationsEnabled
                      ? (v) async {
                          await settings.setEventRemindersEnabled(v);
                          if (mounted) await _rescheduleAll();
                        }
                      : null,
                ),
                const Divider(height: 1),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.habitRemindersToggle),
                  value: settings.habitRemindersEnabled,
                  onChanged: settings.notificationsEnabled
                      ? (v) async {
                          await settings.setHabitRemindersEnabled(v);
                          if (mounted) await _rescheduleAll();
                        }
                      : null,
                ),
                const Divider(height: 1),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.notificationPermissionStatus),
                  subtitle: Text(
                    settings.permissionStatus.notificationsAllowed
                        ? l10n.permissionGranted
                        : l10n.permissionMissing,
                    style: TextStyle(
                      color: settings.permissionStatus.notificationsAllowed
                          ? AppColors.success
                          : AppColors.warning,
                    ),
                  ),
                  trailing: !settings.permissionStatus.notificationsAllowed
                      ? TextButton(
                          onPressed: settings.requestNotificationPermission,
                          child: Text(l10n.requestPermission),
                        )
                      : const Icon(Icons.verified_rounded,
                          color: AppColors.success),
                ),
                const Divider(height: 1),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.exactAlarmPermission),
                  subtitle: Text(
                    settings.permissionStatus.exactAlarmsAllowed
                        ? l10n.permissionGranted
                        : l10n.permissionMissing,
                    style: TextStyle(
                      color: settings.permissionStatus.exactAlarmsAllowed
                          ? AppColors.success
                          : ext.textSecondary,
                    ),
                  ),
                  trailing: !settings.permissionStatus.exactAlarmsAllowed
                      ? TextButton(
                          onPressed: settings.requestExactAlarmPermission,
                          child: Text(l10n.requestPermission),
                        )
                      : const Icon(Icons.alarm_on_rounded,
                          color: AppColors.success),
                ),
                const Divider(height: 1),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.sync_rounded),
                  title: Text(l10n.rescheduleReminders),
                  onTap: _rescheduleAll,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SectionHeader(title: l10n.dataSection),
          const SizedBox(height: 8),
          TempoCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: Column(
              children: <Widget>[
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.category_outlined),
                  title: Text(l10n.manageCategories),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const CategoriesManagementScreen(),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.storage_outlined),
                  title: Text(l10n.localDataSummary),
                  subtitle: Text(
                    l10n.localDataCounts(tasksCount, eventsCount, habitsCount),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.delete_sweep_outlined,
                    color: AppColors.danger,
                  ),
                  title: Text(
                    l10n.clearAllData,
                    style: const TextStyle(color: AppColors.danger),
                  ),
                  onTap: _clearAllData,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SectionHeader(title: l10n.aboutSection),
          const SizedBox(height: 8),
          TempoCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.aboutTempoDesc,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(l10n.versionLabel,
                        style: Theme.of(context).textTheme.bodySmall),
                    Text(AppConstants.appVersion,
                        style: Theme.of(context).textTheme.titleMedium),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(l10n.storageModeLabel,
                        style: Theme.of(context).textTheme.bodySmall),
                    Text(l10n.storageModeValue,
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
