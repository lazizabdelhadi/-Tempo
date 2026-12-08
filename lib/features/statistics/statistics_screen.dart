import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_time_utils.dart';
import '../../data/models/statistics_model.dart';
import '../../shared/widgets/empty_state_view.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/tempo_card.dart';
import 'statistics_viewmodel.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ext = context.tempoTheme;
    final stats = context.watch<StatisticsViewModel>().stats;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.statsTitle)),
      body: !stats.hasAnyData
          ? EmptyStateView(
              icon: Icons.bar_chart_rounded,
              title: l10n.emptyStatsTitle,
              subtitle: l10n.emptyStatsSubtitle,
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _StatMetricCard(
                        title: l10n.tasksCompleted,
                        value: '${stats.completedTasks}',
                        icon: Icons.check_circle_outline_rounded,
                        color: AppColors.success,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StatMetricCard(
                        title: l10n.tasksRemaining,
                        value: '${stats.remainingTasks}',
                        icon: Icons.pending_actions_rounded,
                        color: AppColors.warning,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _StatMetricCard(
                        title: l10n.completionRate,
                        value: '${(stats.taskCompletionRate * 100).round()}%',
                        icon: Icons.donut_large_rounded,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StatMetricCard(
                        title: l10n.habitConsistency,
                        value:
                            '${(stats.habitConsistencyRate * 100).round()}%',
                        icon: Icons.local_fire_department_rounded,
                        color: AppColors.info,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                TempoCard(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: <Widget>[
                      SizedBox(
                        width: 72,
                        height: 72,
                        child: CustomPaint(
                          painter: _CompletionRingPainter(
                            progress: stats.taskCompletionRate,
                            trackColor: ext.surfaceElevated,
                            fillColor: AppColors.primary,
                          ),
                          child: Center(
                            child: Text(
                              '${(stats.taskCompletionRate * 100).round()}%',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              l10n.weeklyProductivity,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${l10n.bestStreak}: ${l10n.daysStreak(stats.bestLongestStreak)}',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${l10n.currentStreak}: ${l10n.daysStreak(stats.bestCurrentStreak)}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                SectionHeader(title: l10n.dailyTrend),
                const SizedBox(height: 10),
                TempoCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: <Widget>[
                      SizedBox(
                        height: 150,
                        width: double.infinity,
                        child: CustomPaint(
                          painter: _WeeklyBarChartPainter(
                            points: stats.last7Days,
                            taskColor: AppColors.primary,
                            habitColor: AppColors.success,
                            gridColor: ext.border,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: stats.last7Days.map((point) {
                          return Expanded(
                            child: Text(
                              DateTimeUtils.formatWeekdayShort(
                                point.date,
                                l10n.localeCode,
                              ),
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          _LegendDot(
                            color: AppColors.primary,
                            label: l10n.navTasks,
                          ),
                          const SizedBox(width: 18),
                          _LegendDot(
                            color: AppColors.success,
                            label: l10n.navHabits,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (stats.habitItems.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 18),
                  SectionHeader(title: l10n.habitBreakdown),
                  const SizedBox(height: 10),
                  ...stats.habitItems.map((item) {
                    final color = Color(item.colorValue);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: TempoCard(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    item.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${(item.consistencyRate * 100).round()}%',
                                  style: TextStyle(
                                    color: color,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: item.consistencyRate,
                                minHeight: 8,
                                backgroundColor: ext.surfaceElevated,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(color),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${l10n.last7DaysCompleted(item.completedLast7Days)} • ${l10n.longestStreak}: ${l10n.daysStreak(item.longestStreak)}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ],
            ),
    );
  }
}

class _StatMetricCard extends StatelessWidget {
  const _StatMetricCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return TempoCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _CompletionRingPainter extends CustomPainter {
  _CompletionRingPainter({
    required this.progress,
    required this.trackColor,
    required this.fillColor,
  });

  final double progress;
  final Color trackColor;
  final Color fillColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 5;
    const strokeWidth = 7.0;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final fillPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);
    final sweep = 2 * math.pi * progress.clamp(0.0, 1.0);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweep,
      false,
      fillPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _CompletionRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.fillColor != fillColor;
  }
}

class _WeeklyBarChartPainter extends CustomPainter {
  _WeeklyBarChartPainter({
    required this.points,
    required this.taskColor,
    required this.habitColor,
    required this.gridColor,
  });

  final List<DailyProductivityPoint> points;
  final Color taskColor;
  final Color habitColor;
  final Color gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    final gridPaint = Paint()
      ..color = gridColor.withValues(alpha: 0.5)
      ..strokeWidth = 1;

    for (int i = 0; i < 3; i++) {
      final y = size.height * (i / 2);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    int maxVal = 1;
    for (final p in points) {
      if (p.totalCompleted > maxVal) maxVal = p.totalCompleted;
    }

    final slotWidth = size.width / points.length;
    final barWidth = math.min(18.0, slotWidth * 0.42);
    final taskPaint = Paint()..color = taskColor;
    final habitPaint = Paint()..color = habitColor;

    for (int i = 0; i < points.length; i++) {
      final point = points[i];
      final centerX = slotWidth * i + slotWidth / 2;
      final left = centerX - barWidth / 2;

      final taskHeight =
          (point.tasksCompleted / maxVal) * (size.height - 10);
      final habitHeight =
          (point.habitsCompleted / maxVal) * (size.height - 10);

      double bottom = size.height;
      if (taskHeight > 0) {
        final rect = RRect.fromRectAndCorners(
          Rect.fromLTWH(left, bottom - taskHeight, barWidth, taskHeight),
          bottomLeft: const Radius.circular(4),
          bottomRight: const Radius.circular(4),
          topLeft: habitHeight == 0 ? const Radius.circular(4) : Radius.zero,
          topRight: habitHeight == 0 ? const Radius.circular(4) : Radius.zero,
        );
        canvas.drawRRect(rect, taskPaint);
        bottom -= taskHeight;
      }

      if (habitHeight > 0) {
        final rect = RRect.fromRectAndCorners(
          Rect.fromLTWH(left, bottom - habitHeight, barWidth, habitHeight),
          topLeft: const Radius.circular(4),
          topRight: const Radius.circular(4),
          bottomLeft:
              taskHeight == 0 ? const Radius.circular(4) : Radius.zero,
          bottomRight:
              taskHeight == 0 ? const Radius.circular(4) : Radius.zero,
        );
        canvas.drawRRect(rect, habitPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _WeeklyBarChartPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.taskColor != taskColor ||
        oldDelegate.habitColor != habitColor;
  }
}
