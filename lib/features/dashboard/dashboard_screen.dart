import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_time_utils.dart';
import '../../shared/widgets/priority_badge.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/tempo_card.dart';
import '../calendar/calendar_viewmodel.dart';
import '../calendar/event_form_sheet.dart';
import '../habits/habit_form_sheet.dart';
import '../habits/habits_viewmodel.dart';
import '../settings/settings_screen.dart';
import '../settings/settings_viewmodel.dart';
import '../tasks/task_form_sheet.dart';
import '../tasks/tasks_viewmodel.dart';
import 'dashboard_viewmodel.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.onNavigateTab,
  });

  final ValueChanged<int> onNavigateTab;

  String _greeting(AppLocalizations l10n, String name) {
    final hour = DateTime.now().hour;
    final displayName = name.isEmpty ? l10n.appName : name;
    if (hour < 12) return l10n.greetingMorning(displayName);
    if (hour < 18) return l10n.greetingAfternoon(displayName);
    return l10n.greetingEvening(displayName);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ext = context.tempoTheme;
    final settings = context.watch<SettingsViewModel>();
    final dashboard = context.watch<DashboardViewModel>();
    final tasksVm = context.read<TasksViewModel>();
    final habitsVm = context.read<HabitsViewModel>();
    final today = DateTimeUtils.dateOnly(DateTime.now());
    final percent = (dashboard.dailyProgress * 100).round();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              _greeting(l10n, settings.userName),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text(
              DateTimeUtils.formatFullDate(today, l10n.localeCode),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        actions: <Widget>[
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const SettingsScreen(),
                ),
              );
            },
            icon: const Icon(Icons.settings_outlined),
            tooltip: l10n.settings,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
        children: <Widget>[
          TempoCard(
            gradient: ext.heroGradient,
            borderColor: AppColors.primary.withValues(alpha: 0.45),
            padding: const EdgeInsets.all(18),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.dailyOverview,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l10n.dailyProgress,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        l10n.tasksCompletedCount(
                          dashboard.tasksDoneToday,
                          dashboard.tasksTotalToday,
                        ),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.habitsCompletedCount(
                          dashboard.habitsDoneToday,
                          dashboard.habitsTotalToday,
                        ),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 78,
                  height: 78,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: dashboard.dailyProgress),
                    duration: const Duration(milliseconds: 450),
                    builder: (context, value, _) {
                      return Stack(
                        alignment: Alignment.center,
                        children: <Widget>[
                          SizedBox(
                            width: 74,
                            height: 74,
                            child: CircularProgressIndicator(
                              value: value,
                              strokeWidth: 7,
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.18),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                              strokeCap: StrokeCap.round,
                            ),
                          ),
                          Text(
                            '$percent%',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: _QuickActionButton(
                  icon: Icons.add_task_rounded,
                  label: l10n.quickAddTask,
                  color: AppColors.primary,
                  onTap: () => showTaskFormSheet(context),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickActionButton(
                  icon: Icons.repeat_rounded,
                  label: l10n.quickAddHabit,
                  color: AppColors.success,
                  onTap: () => showHabitFormSheet(context),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickActionButton(
                  icon: Icons.event_outlined,
                  label: l10n.quickAddEvent,
                  color: AppColors.info,
                  onTap: () => showEventFormSheet(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SectionHeader(
            title: l10n.todaysTasks,
            actionLabel: l10n.seeAll,
            onAction: () => onNavigateTab(1),
          ),
          const SizedBox(height: 8),
          if (dashboard.todayTasks.isEmpty)
            TempoCard(
              padding: const EdgeInsets.all(16),
              child: Text(
                l10n.noTasksToday,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            )
          else
            ...dashboard.todayTasks.take(4).map(
                  (task) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: TempoCard(
                      onTap: () => showTaskFormSheet(context, existingTask: task),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      child: Row(
                        children: <Widget>[
                          Checkbox(
                            value: task.isCompleted,
                            onChanged: (_) => tasksVm.toggleTaskCompletion(task),
                            activeColor: AppColors.primary,
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  task.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    decoration: task.isCompleted
                                        ? TextDecoration.lineThrough
                                        : null,
                                    color:
                                        task.isCompleted ? ext.textMuted : null,
                                  ),
                                ),
                                if (task.dueTimeMinutes != null)
                                  Text(
                                    DateTimeUtils.formatMinutes(
                                      task.dueTimeMinutes!,
                                      l10n.localeCode,
                                    ),
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                              ],
                            ),
                          ),
                          PriorityBadge(priority: task.priority),
                        ],
                      ),
                    ),
                  ),
                ),
          const SizedBox(height: 18),
          SectionHeader(
            title: l10n.dailyHabits,
            actionLabel: l10n.seeAll,
            onAction: () => onNavigateTab(2),
          ),
          const SizedBox(height: 8),
          if (dashboard.todayHabits.isEmpty)
            TempoCard(
              padding: const EdgeInsets.all(16),
              child: Text(
                l10n.noHabitsToday,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            )
          else
            ...dashboard.todayHabits.take(4).map((item) {
              final done = item.isCompletedOn(today);
              final color = Color(item.habit.colorValue);
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: TempoCard(
                  onTap: () => habitsVm.toggleHabitOnDate(item, today),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          AppConstants.iconFromCode(item.habit.iconCode),
                          color: color,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              item.habit.name,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            Text(
                              '${l10n.currentStreak}: ${l10n.daysStreak(item.currentStreak)}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        done
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        color: done ? color : ext.textMuted,
                      ),
                    ],
                  ),
                ),
              );
            }),
          const SizedBox(height: 18),
          SectionHeader(
            title: l10n.upcomingEvents,
            actionLabel: l10n.seeAll,
            onAction: () => onNavigateTab(3),
          ),
          const SizedBox(height: 8),
          if (dashboard.upcomingEvents.isEmpty)
            TempoCard(
              padding: const EdgeInsets.all(16),
              child: Text(
                l10n.noUpcomingEvents,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            )
          else
            ...dashboard.upcomingEvents.map(
              (event) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: TempoCard(
                  onTap: () {
                    context.read<CalendarViewModel>().selectDate(event.eventDate);
                    onNavigateTab(3);
                  },
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 4,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppColors.info,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              event.title,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            Text(
                              '${DateTimeUtils.formatMediumDate(event.eventDate, l10n.localeCode)} • ${DateTimeUtils.formatMinutes(event.startMinutes, l10n.localeCode)}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 18),
          SectionHeader(title: l10n.upcomingReminders),
          const SizedBox(height: 8),
          if (dashboard.upcomingReminders.isEmpty)
            TempoCard(
              padding: const EdgeInsets.all(16),
              child: Text(
                l10n.noUpcomingReminders,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            )
          else
            ...dashboard.upcomingReminders.map(
              (rem) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: TempoCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.notifications_active_outlined,
                        size: 18,
                        color: rem.isEvent
                            ? AppColors.info
                            : AppColors.primaryLight,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          rem.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${DateTimeUtils.formatShortDate(rem.scheduledAt, l10n.localeCode)} ${DateTimeUtils.formatMinutes(rem.scheduledAt.hour * 60 + rem.scheduledAt.minute, l10n.localeCode)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TempoCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      child: Column(
        children: <Widget>[
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
