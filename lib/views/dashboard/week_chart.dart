import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/constants/colors.dart';
import '../../models/sleep_log_entry.dart';
import '../shared/widgets.dart';

/// One bar per night, running from bedtime down to wake time.
/// Days without a log stay empty.
class WeekChart extends StatelessWidget {
  final List<({DateTime day, List<SleepLogEntry> logs})> week;

  const WeekChart({super.key, required this.week});

  /// Hours since noon the day before, negated because later times are drawn lower.
  static double _y(DateTime day, DateTime time) =>
      -time.difference(DateTime(day.year, day.month, day.day - 1, 12)).inMinutes / 60;

  static String _hour(BuildContext context, double y) {
    final time = DateTime(2000, 1, 1, 12 - y.round());
    return MediaQuery.alwaysUse24HourFormatOf(context)
        ? DateFormat('HH:00').format(time)
        : DateFormat('h a').format(time);
  }

  @override
  Widget build(BuildContext context) {
    final axisStyle = Theme.of(context).textTheme.bodyMedium!.copyWith(fontSize: 13);
    final last = week.lastIndexWhere((d) => d.logs.isNotEmpty);
    final edges = [
      for (final d in week)
        for (final e in d.logs) ...[_y(d.day, e.bedtime), _y(d.day, e.wakeTime)],
    ]..sort();
    // Whole steps of 4 hours, so the grid falls on round times.
    final minY = (edges.first / 4).floor() * 4.0;
    final maxY = (edges.last / 4).ceil() * 4.0;

    return Semantics(
      label: [
        for (final d in week)
          '${DateFormat('EEEE').format(d.day)}: '
              '${d.logs.isEmpty ? 'not logged' : d.logs.map((e) => e.formattedDuration).join(', ')}',
      ].join('. '),
      child: ExcludeSemantics(
        child: SizedBox(
          height: 210,
          child: BarChart(
            BarChartData(
              minY: minY,
              maxY: maxY,
              alignment: BarChartAlignment.spaceAround,
              borderData: FlBorderData(show: false),
              gridData: FlGridData(
                drawVerticalLine: false,
                horizontalInterval: 4,
                getDrawingHorizontalLine: (_) => const FlLine(color: AppColors.dividerColor, strokeWidth: 1),
              ),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(),
                rightTitles: const AxisTitles(),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 48,
                    interval: 4,
                    getTitlesWidget: (y, _) => Text(_hour(context, y), style: axisStyle),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 28,
                    getTitlesWidget: (x, _) => Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        DateFormat('E').format(week[x.toInt()].day),
                        style: x.toInt() == last ? axisStyle.copyWith(color: AppColors.textPrimary) : axisStyle,
                      ),
                    ),
                  ),
                ),
              ),
              barTouchData: BarTouchData(
                touchExtraThreshold: const EdgeInsets.all(12),
                touchTooltipData: BarTouchTooltipData(
                  fitInsideHorizontally: true,
                  fitInsideVertically: true,
                  getTooltipColor: (_) => AppColors.dividerColor,
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    if (week[group.x].logs.isEmpty) return null;
                    final entry = week[group.x].logs[rodIndex];
                    return BarTooltipItem(
                      '${entry.formattedDuration}\n',
                      const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600),
                      children: [
                        TextSpan(
                          text: '${formatTime(context, entry.bedtime)} to ${formatTime(context, entry.wakeTime)}',
                          style: axisStyle.copyWith(fontWeight: FontWeight.w400),
                        ),
                      ],
                    );
                  },
                ),
              ),
              barGroups: [
                for (final (x, d) in week.indexed)
                  BarChartGroupData(
                    x: x,
                    groupVertically: true,
                    barRods: [
                      // Keeps the place of a day without a log.
                      if (d.logs.isEmpty) BarChartRodData(fromY: minY, toY: minY, width: 16, color: Colors.transparent),
                      for (final e in d.logs)
                        BarChartRodData(
                          fromY: _y(d.day, e.wakeTime),
                          toY: _y(d.day, e.bedtime),
                          width: 16,
                          borderRadius: BorderRadius.circular(4),
                          color: x == last ? AppColors.accentGold : AppColors.night,
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
