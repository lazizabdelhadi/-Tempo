import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_time_utils.dart';
import '../../data/models/event_model.dart';
import '../../data/models/task_model.dart';
import '../../shared/widgets/confirm_dialog.dart';
import '../../shared/widgets/empty_state_view.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/tempo_card.dart';
import '../settings/settings_viewmodel.dart';
import '../tasks/task_form_sheet.dart';
import '../tasks/tasks_screen.dart';
import '../tasks/tasks_viewmodel.dart';
import 'calendar_viewmodel.dart';
import 'event_form_sheet.dart';

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final calendarVm = context.watch<CalendarViewModel>();
    final tasksVm = context.watch<TasksViewModel>();
    final settingsVm = context.watch<SettingsViewModel>();

    final selectedDate = calendarVm.selectedDate;
    final dayEvents = calendarVm.eventsForDate(selectedDate);
    final dayTasks = tasksVm.allTasks
        .where((t) => DateTimeUtils.isSameDay(t.dueDate, selectedDate))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.calendarTitle),
        actions: <Widget>[
          TextButton(
            onPressed: calendarVm.goToToday,
            child: Text(l10n.today),
          ),
          IconButton(
            onPressed: () => showTaskFormSheet(
              context,
              initialDate: selectedDate,
            ),
            icon: const Icon(Icons.add_task_rounded),
            tooltip: l10n.quickAddTask,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'calendar_fab',
        onPressed: () => showEventFormSheet(
          context,
          initialDate: selectedDate,
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.event_available_rounded),
        label: Text(l10n.newEvent),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 96),
        children: <Widget>[
          SegmentedButton<CalendarViewMode>(
            segments: <ButtonSegment<CalendarViewMode>>[
              ButtonSegment<CalendarViewMode>(
                value: CalendarViewMode.month,
                label: Text(l10n.monthView),
              ),
              ButtonSegment<CalendarViewMode>(
                value: CalendarViewMode.week,
                label: Text(l10n.weekView),
              ),
              ButtonSegment<CalendarViewMode>(
                value: CalendarViewMode.day,
                label: Text(l10n.dayView),
              ),
            ],
            selected: <CalendarViewMode>{calendarVm.viewMode},
            onSelectionChanged: (set) => calendarVm.setViewMode(set.first),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              IconButton(
                onPressed: calendarVm.stepPrevious,
                icon: const Icon(Icons.navigate_before_rounded),
              ),
              Expanded(
                child: Text(
                  calendarVm.viewMode == CalendarViewMode.month
                      ? DateTimeUtils.formatMonthYear(
                          calendarVm.focusedMonth,
                          l10n.localeCode,
                        )
                      : DateTimeUtils.formatFullDate(
                          selectedDate,
                          l10n.localeCode,
                        ),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                onPressed: calendarVm.stepNext,
                icon: const Icon(Icons.navigate_next_rounded),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (calendarVm.viewMode == CalendarViewMode.month)
            _MonthGrid(
              focusedMonth: calendarVm.focusedMonth,
              selectedDate: selectedDate,
              tasks: tasksVm.allTasks,
              events: calendarVm.allEvents,
              onSelectDate: calendarVm.selectDate,
            )
          else if (calendarVm.viewMode == CalendarViewMode.week)
            _WeekStrip(
              selectedDate: selectedDate,
              tasks: tasksVm.allTasks,
              events: calendarVm.allEvents,
              onSelectDate: calendarVm.selectDate,
            ),
          const SizedBox(height: 16),
          SectionHeader(
            title:
                '${l10n.agendaForDate} • ${DateTimeUtils.formatMediumDate(selectedDate, l10n.localeCode)}',
          ),
          const SizedBox(height: 10),
          if (dayEvents.isEmpty && dayTasks.isEmpty)
            EmptyStateView(
              icon: Icons.event_note_outlined,
              title: l10n.emptyAgendaTitle,
              subtitle: l10n.emptyAgendaSubtitle,
              actionLabel: l10n.newEvent,
              onAction: () => showEventFormSheet(
                context,
                initialDate: selectedDate,
              ),
            )
          else ...<Widget>[
            ...dayEvents.map(
              (event) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _EventTile(
                  event: event,
                  onEdit: () => showEventFormSheet(
                    context,
                    existingEvent: event,
                  ),
                  onDelete: () async {
                    final confirmed = await showConfirmDialog(
                      context,
                      title: l10n.deleteEventTitle,
                      message: l10n.deleteEventMessage,
                      confirmLabel: l10n.delete,
                    );
                    if (confirmed && event.id != null) {
                      await calendarVm.deleteEvent(event.id!);
                    }
                  },
                ),
              ),
            ),
            ...dayTasks.map(
              (task) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: TaskTile(
                  task: task,
                  category: settingsVm.categoryById(task.categoryId),
                  onToggle: () => tasksVm.toggleTaskCompletion(task),
                  onEdit: () => showTaskFormSheet(context, existingTask: task),
                  onDelete: () async {
                    final confirmed = await showConfirmDialog(
                      context,
                      title: l10n.deleteTaskTitle,
                      message: l10n.deleteTaskMessage,
                      confirmLabel: l10n.delete,
                    );
                    if (confirmed && task.id != null) {
                      await tasksVm.deleteTask(task.id!);
                    }
                  },
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.focusedMonth,
    required this.selectedDate,
    required this.tasks,
    required this.events,
    required this.onSelectDate,
  });

  final DateTime focusedMonth;
  final DateTime selectedDate;
  final List<TaskModel> tasks;
  final List<EventModel> events;
  final ValueChanged<DateTime> onSelectDate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ext = context.tempoTheme;
    final today = DateTimeUtils.dateOnly(DateTime.now());

    final firstOfMonth = DateTime(focusedMonth.year, focusedMonth.month, 1);
    final daysInMonth =
        DateTime(focusedMonth.year, focusedMonth.month + 1, 0).day;
    final leadingEmpty = firstOfMonth.weekday - 1;
    final totalCells = leadingEmpty + daysInMonth;
    final rowCount = (totalCells / 7).ceil();

    final taskDays = tasks.map((t) => DateTimeUtils.toIsoDate(t.dueDate)).toSet();
    final eventDays =
        events.map((e) => DateTimeUtils.toIsoDate(e.eventDate)).toSet();

    return TempoCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: <Widget>[
          Row(
            children: List<Widget>.generate(7, (i) {
              return Expanded(
                child: Text(
                  l10n.weekdayShort(i + 1),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: ext.textMuted,
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
            ),
            itemCount: rowCount * 7,
            itemBuilder: (context, index) {
              final dayNumber = index - leadingEmpty + 1;
              if (dayNumber < 1 || dayNumber > daysInMonth) {
                return const SizedBox.shrink();
              }
              final date = DateTime(
                focusedMonth.year,
                focusedMonth.month,
                dayNumber,
              );
              final iso = DateTimeUtils.toIsoDate(date);
              final isSelected = DateTimeUtils.isSameDay(date, selectedDate);
              final isToday = DateTimeUtils.isSameDay(date, today);
              final hasTask = taskDays.contains(iso);
              final hasEvent = eventDays.contains(iso);

              return InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => onSelectDate(date),
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary
                        : (isToday
                            ? AppColors.primary.withValues(alpha: 0.14)
                            : Colors.transparent),
                    borderRadius: BorderRadius.circular(12),
                    border: isToday && !isSelected
                        ? Border.all(color: AppColors.primary)
                        : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Text(
                        '$dayNumber',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: isSelected || isToday
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: isSelected ? Colors.white : null,
                        ),
                      ),
                      if (hasTask || hasEvent) ...<Widget>[
                        const SizedBox(height: 3),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            if (hasEvent)
                              Container(
                                width: 5,
                                height: 5,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.info,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            if (hasEvent && hasTask) const SizedBox(width: 3),
                            if (hasTask)
                              Container(
                                width: 5,
                                height: 5,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? Colors.white70
                                      : AppColors.warning,
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _WeekStrip extends StatelessWidget {
  const _WeekStrip({
    required this.selectedDate,
    required this.tasks,
    required this.events,
    required this.onSelectDate,
  });

  final DateTime selectedDate;
  final List<TaskModel> tasks;
  final List<EventModel> events;
  final ValueChanged<DateTime> onSelectDate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ext = context.tempoTheme;
    final weekDays = DateTimeUtils.weekDaysFor(selectedDate);
    final today = DateTimeUtils.dateOnly(DateTime.now());

    return TempoCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      child: Row(
        children: weekDays.map((day) {
          final isSelected = DateTimeUtils.isSameDay(day, selectedDate);
          final isToday = DateTimeUtils.isSameDay(day, today);
          final count = tasks
                  .where((t) => DateTimeUtils.isSameDay(t.dueDate, day))
                  .length +
              events
                  .where((e) => DateTimeUtils.isSameDay(e.eventDate, day))
                  .length;

          return Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => onSelectDate(day),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  border: isToday && !isSelected
                      ? Border.all(color: AppColors.primary)
                      : null,
                ),
                child: Column(
                  children: <Widget>[
                    Text(
                      l10n.weekdayShort(day.weekday),
                      style: TextStyle(
                        fontSize: 11,
                        color: isSelected ? Colors.white70 : ext.textMuted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${day.day}',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: isSelected ? Colors.white : null,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: count > 0
                            ? (isSelected ? Colors.white : AppColors.info)
                            : Colors.transparent,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _EventTile extends StatelessWidget {
  const _EventTile({
    required this.event,
    required this.onEdit,
    required this.onDelete,
  });

  final EventModel event;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ext = context.tempoTheme;

    return TempoCard(
      onTap: onEdit,
      padding: const EdgeInsets.all(14),
      borderColor: AppColors.info.withValues(alpha: 0.4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 4,
            height: 48,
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
                Row(
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.info.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        l10n.eventBadge,
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.info,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${DateTimeUtils.formatMinutes(event.startMinutes, l10n.localeCode)} - ${DateTimeUtils.formatMinutes(event.endMinutes, l10n.localeCode)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  event.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontSize: 15,
                      ),
                ),
                if (event.location.trim().isNotEmpty) ...<Widget>[
                  const SizedBox(height: 4),
                  Row(
                    children: <Widget>[
                      Icon(
                        Icons.location_on_outlined,
                        size: 14,
                        color: ext.textMuted,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          event.location,
                          style: Theme.of(context).textTheme.bodySmall,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            onPressed: onDelete,
            icon: Icon(
              Icons.delete_outline_rounded,
              size: 20,
              color: ext.textMuted,
            ),
            tooltip: l10n.delete,
          ),
        ],
      ),
    );
  }
}
