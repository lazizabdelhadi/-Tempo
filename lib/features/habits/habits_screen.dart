import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_time_utils.dart';
import '../../data/models/habit_model.dart';
import '../../shared/widgets/empty_state_view.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/tempo_card.dart';
import 'habit_detail_sheet.dart';
import 'habit_form_sheet.dart';
import 'habits_viewmodel.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final vm = context.watch<HabitsViewModel>();
    final today = DateTimeUtils.dateOnly(DateTime.now());
    final scheduledToday = vm.scheduledForDate(today);
    final allHabits = vm.habits;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.habitsTitle)),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'habits_fab',
        onPressed: () => showHabitFormSheet(context),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.newHabit),
      ),
      body: vm.isLoading
          ? const Center(child: CircularProgressIndicator())
          : vm.errorMessage != null
              ? EmptyStateView(
                  icon: Icons.error_outline_rounded,
                  title: l10n.errorGeneric,
                  subtitle: vm.errorMessage!,
                  actionLabel: l10n.retry,
                  onAction: vm.loadHabits,
                )
              : allHabits.isEmpty
                  ? EmptyStateView(
                      icon: Icons.repeat_rounded,
                      title: l10n.emptyHabitsTitle,
                      subtitle: l10n.emptyHabitsSubtitle,
                      actionLabel: l10n.newHabit,
                      onAction: () => showHabitFormSheet(context),
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                      children: <Widget>[
                        if (scheduledToday.isNotEmpty) ...<Widget>[
                          SectionHeader(title: l10n.scheduledToday),
                          const SizedBox(height: 10),
                          ...scheduledToday.map(
                            (item) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _HabitCard(
                                item: item,
                                today: today,
                                onToggleToday: () =>
                                    vm.toggleHabitOnDate(item, today),
                                onOpenDetail: () {
                                  if (item.habit.id != null) {
                                    showHabitDetailSheet(
                                      context,
                                      habitId: item.habit.id!,
                                    );
                                  }
                                },
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                        ],
                        SectionHeader(title: l10n.allHabits),
                        const SizedBox(height: 10),
                        ...allHabits.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _HabitCard(
                              item: item,
                              today: today,
                              onToggleToday: () =>
                                  vm.toggleHabitOnDate(item, today),
                              onOpenDetail: () {
                                if (item.habit.id != null) {
                                  showHabitDetailSheet(
                                    context,
                                    habitId: item.habit.id!,
                                  );
                                }
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
    );
  }
}

class _HabitCard extends StatelessWidget {
  const _HabitCard({
    required this.item,
    required this.today,
    required this.onToggleToday,
    required this.onOpenDetail,
  });

  final HabitWithStats item;
  final DateTime today;
  final VoidCallback onToggleToday;
  final VoidCallback onOpenDetail;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ext = context.tempoTheme;
    final habit = item.habit;
    final color = Color(habit.colorValue);
    final doneToday = item.isCompletedOn(today);
    final weekDays = DateTimeUtils.weekDaysFor(today);

    return TempoCard(
      onTap: onOpenDetail,
      padding: const EdgeInsets.all(14),
      borderColor: doneToday ? color.withValues(alpha: 0.5) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  AppConstants.iconFromCode(habit.iconCode),
                  color: color,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      habit.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontSize: 15,
                          ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: <Widget>[
                        Icon(
                          Icons.local_fire_department_rounded,
                          size: 14,
                          color: item.currentStreak > 0
                              ? AppColors.warning
                              : ext.textMuted,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${l10n.currentStreak}: ${l10n.daysStreak(item.currentStreak)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '${item.weeklyCompletedCount}/${item.weeklyScheduledCount}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: color,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              FilledButton.tonal(
                onPressed: onToggleToday,
                style: FilledButton.styleFrom(
                  backgroundColor: doneToday
                      ? color
                      : color.withValues(alpha: 0.14),
                  foregroundColor: doneToday ? Colors.white : color,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  minimumSize: Size.zero,
                ),
                child: Icon(
                  doneToday ? Icons.check_rounded : Icons.circle_outlined,
                  size: 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: weekDays.map((day) {
              final scheduled = habit.isScheduledOn(day);
              final done = item.isCompletedOn(day);
              return Expanded(
                child: Column(
                  children: <Widget>[
                    Text(
                      l10n.weekdayShort(day.weekday),
                      style: TextStyle(
                        fontSize: 10,
                        color: DateTimeUtils.isSameDay(day, today)
                            ? AppColors.primaryLight
                            : ext.textMuted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: 24,
                      height: 8,
                      decoration: BoxDecoration(
                        color: done
                            ? color
                            : (scheduled
                                ? ext.surfaceElevated
                                : Colors.transparent),
                        borderRadius: BorderRadius.circular(4),
                        border: scheduled && !done
                            ? Border.all(color: ext.border)
                            : null,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
