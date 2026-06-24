import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../core/constants/colors.dart';
import '../../providers/app_state_provider.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppStateProvider>(context);
    final greeting = _getGreeting();
    final lastEntry = appState.lastNightEntry;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const CircleAvatar(radius: 20, backgroundColor: Colors.amber, child: Icon(Icons.person, color: Colors.black)),
                  const SizedBox(width: 12),
                  Text('$greeting, ${appState.userName}', style: const TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 24),
              const Text('Weekly Rest', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              _buildWeeklyChart(appState),
              const SizedBox(height: 24),
              const Text('Last Night', style: TextStyle(color: AppColors.textPrimary, fontSize: 14)),
              const SizedBox(height: 12),
              _buildLastNightCard(lastEntry),
              const SizedBox(height: 32),
              _buildSleepActionCard(context, appState),
            ],
          ),
        ),
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  Widget _buildWeeklyChart(AppStateProvider appState) {
    final chartData = appState.weeklyChartData;
    final hasData = chartData.any((e) => e.value > 0);

    return Container(
      height: 200,
      padding: const EdgeInsets.fromLTRB(8, 24, 16, 8),
      decoration: BoxDecoration(color: AppColors.cardBg, borderRadius: BorderRadius.circular(16)),
      child: hasData
          ? LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 2,
                  getDrawingHorizontalLine: (value) => const FlLine(
                    color: AppColors.dividerColor,
                    strokeWidth: 0.5,
                  ),
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      interval: 2,
                      getTitlesWidget: (value, meta) => Text(
                        '${value.toInt()}h',
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 10),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 24,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= chartData.length) return const SizedBox.shrink();
                        final day = DateFormat('E').format(chartData[index].key);
                        return Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(day, style: const TextStyle(color: AppColors.textSecondary, fontSize: 10)),
                        );
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                minX: 0,
                maxX: 6,
                minY: 0,
                maxY: 12,
                lineBarsData: [
                  LineChartBarData(
                    spots: List.generate(chartData.length, (i) => FlSpot(i.toDouble(), chartData[i].value)),
                    isCurved: true,
                    curveSmoothness: 0.3,
                    color: AppColors.accentGold,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
                        radius: 4,
                        color: spot.y > 0 ? AppColors.accentGold : Colors.transparent,
                        strokeWidth: 2,
                        strokeColor: spot.y > 0 ? Colors.white : Colors.transparent,
                      ),
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [
                          AppColors.accentGold.withAlpha(80),
                          AppColors.accentGold.withAlpha(10),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipColor: (spot) => AppColors.cardBg,
                    getTooltipItems: (spots) => spots.map((spot) {
                      return LineTooltipItem(
                        '${spot.y.toStringAsFixed(1)}h',
                        const TextStyle(color: AppColors.accentGold, fontWeight: FontWeight.bold),
                      );
                    }).toList(),
                  ),
                ),
              ),
            )
          : Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.bar_chart, color: AppColors.textSecondary.withAlpha(80), size: 40),
                  const SizedBox(height: 8),
                  const Text(
                    'No sleep data yet.\nStart logging your sleep to see charts!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildLastNightCard(dynamic lastEntry) {
    if (lastEntry == null) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: _cardDecor(),
        child: const Row(
          children: [
            Icon(Icons.nights_stay, color: AppColors.textSecondary, size: 28),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'No sleep data recorded yet. Log your first night!',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecor(),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(lastEntry.formattedDuration, style: const TextStyle(color: AppColors.textPrimary, fontSize: 24, fontWeight: FontWeight.bold)),
              Text(lastEntry.qualityLabel, style: const TextStyle(color: AppColors.accentGold)),
            ],
          ),
          Row(
            children: [
              _buildSubStat('Rest', lastEntry.formattedDuration),
              const SizedBox(width: 16),
              _buildSubStat('Deep', lastEntry.formattedDeepSleep),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildSleepActionCard(BuildContext context, AppStateProvider appState) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecor(),
      child: Column(
        children: [
          if (appState.isSleeping) ...[
            const Icon(Icons.nightlight_round, color: AppColors.accentGold, size: 36),
            const SizedBox(height: 12),
            const Text('Sweet Dreams...', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
              appState.formattedElapsedTime,
              style: const TextStyle(color: AppColors.accentGold, fontSize: 36, fontWeight: FontWeight.bold, fontFeatures: [FontFeature.tabularFigures()]),
            ),
            const SizedBox(height: 4),
            const Text('Time sleeping', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent.shade200,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              ),
              onPressed: () {
                appState.stopSleeping();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Sleep stopped at ${appState.formattedElapsedTime}. Go to Log tab to save.'),
                    backgroundColor: AppColors.cardBg,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    margin: const EdgeInsets.all(16),
                  ),
                );
              },
              child: const Text('Wake Up', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ] else ...[
            const Text('Ready for restoration?', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Prepare your environment for a deeper, more restorative rest cycle tonight.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accentGold,
                foregroundColor: AppColors.background,
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              ),
              onPressed: () {
                appState.startSleeping();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('🌙 Sleep tracking started. Sweet dreams!'),
                    backgroundColor: AppColors.cardBg,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    margin: const EdgeInsets.all(16),
                  ),
                );
              },
              child: const Text('Start Sleeping', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ],
      ),
    );
  }

  BoxDecoration _cardDecor() => BoxDecoration(color: AppColors.cardBg, borderRadius: BorderRadius.circular(16));

  Widget _buildSubStat(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        Text(value, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
      ],
    );
  }
}