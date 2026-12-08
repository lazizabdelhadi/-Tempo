import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_time_utils.dart';
import '../../data/models/habit_model.dart';
import '../../shared/widgets/confirm_dialog.dart';
import '../../shared/widgets/tempo_card.dart';
import 'habit_form_sheet.dart';
import 'habits_viewmodel.dart';

Future<void> showHabitDetailSheet(
  BuildContext context, {
  required int habitId,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => HabitDetailSheet(habitId: habitId),
  );
}

class HabitDetailSheet extends StatelessWidget {
  const HabitDetailSheet({super.key, required this.habitId});

  final int habitId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ext = context.tempoTheme;
    final vm = context.watch<HabitsViewModel>();
    final item = vm.habits.cast<HabitWithStats?>().firstWhere(
          (h) => h?.habit.id == habitId,
          orElse: () => null,
        );

    if (item == null) {
      return const SizedBox.shrink();
    }

    final habit = item.habit;
    final color = Color(habit.colorValue);
    final today = DateTimeUtils.dateOnly(DateTime.now());
    final last28Days = List<DateTime>.generate(
      28,
      (i) => today.subtract(Duration(days: 27 - i)),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: ext.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: <Widget>[
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    AppConstants.iconFromCode(habit.iconCode),
                    color: color,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        habit.name,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        habit.weekdays.length == 7
                            ? l10n.everyDay
                            : (habit.weekdays.toList()..sort())
                                .map(l10n.weekdayShort)
                                .join(' • '),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    showHabitFormSheet(context, existingHabit: habit);
                  },
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: l10n.edit,
                ),
                IconButton(
                  onPressed: () async {
                    final confirmed = await showConfirmDialog(
                      context,
                      title: l10n.deleteHabitTitle,
                      message: l10n.deleteHabitMessage,
                      confirmLabel: l10n.delete,
                    );
                    if (confirmed && habit.id != null && context.mounted) {
                      Navigator.of(context).pop();
                      await vm.deleteHabit(habit.id!);
                    }
                  },
                  icon: const Icon(Icons.delete_outline_rounded),
                  tooltip: l10n.delete,
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: <Widget>[
                Expanded(
                  child: TempoCard(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          l10n.currentStreak,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.daysStreak(item.currentStreak),
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TempoCard(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          l10n.longestStreak,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.daysStreak(item.longestStreak),
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TempoCard(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          l10n.weeklyProgress,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${item.weeklyCompletedCount}/${item.weeklyScheduledCount}',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              l10n.completionHistory,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
              ),
              itemCount: last28Days.length,
              itemBuilder: (context, index) {
                final day = last28Days[index];
                final done = item.isCompletedOn(day);
                final scheduled = habit.isScheduledOn(day);
                return InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => vm.toggleHabitOnDate(item, day),
                  child: Container(
                    decoration: BoxDecoration(
                      color: done
                          ? color
                          : (scheduled
                              ? ext.surfaceElevated
                              : Colors.transparent),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: DateTimeUtils.isSameDay(day, today)
                            ? AppColors.primary
                            : (done ? color : ext.border),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${day.day}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: done
                            ? Colors.white
                            : (scheduled ? null : ext.textMuted),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
