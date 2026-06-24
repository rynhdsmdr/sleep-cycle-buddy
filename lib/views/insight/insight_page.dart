import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/colors.dart';
import '../../providers/app_state_provider.dart';

class InsightPage extends StatelessWidget {
  const InsightPage({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppStateProvider>(context);
    final greeting = _getGreeting();
    final hasData = appState.weeklyLogs.isNotEmpty;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$greeting, ${appState.userName}', style: const TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),

              // ─── Weekly Summary ───
              if (hasData) ...[
                const Text('Weekly Summary', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _buildStatCard(
                      'Avg Sleep',
                      '${appState.weeklyAverageSleepHours.toStringAsFixed(1)}h',
                      Icons.bedtime,
                      AppColors.accentGold,
                    )),
                    const SizedBox(width: 12),
                    Expanded(child: _buildStatCard(
                      'Avg Score',
                      '${appState.weeklyAverageSleepScore.toStringAsFixed(0)}%',
                      Icons.star,
                      _getScoreColor(appState.weeklyAverageSleepScore),
                    )),
                    const SizedBox(width: 12),
                    Expanded(child: _buildStatCard(
                      'Logs',
                      '${appState.weeklyLogs.length}',
                      Icons.calendar_today,
                      Colors.blueAccent,
                    )),
                  ],
                ),
                const SizedBox(height: 24),
              ],

              // ─── Sleep Insights ───
              const Text('Sleep Insights', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),

              _buildInsightCard(
                'Caffeine Impact',
                appState.caffeineInsightStatus,
                appState.caffeineInsightDesc,
                _getCaffeineColor(appState.caffeineInsightStatus),
                Icons.coffee,
              ),
              const SizedBox(height: 12),

              _buildInsightCard(
                'Screen Time',
                appState.screenTimeInsightStatus,
                appState.screenTimeInsightDesc,
                _getScreenTimeColor(appState.screenTimeInsightStatus),
                Icons.phone_android,
              ),
              const SizedBox(height: 12),

              _buildInsightCard(
                'Sleep Duration',
                appState.durationInsightStatus,
                appState.durationInsightDesc,
                _getDurationColor(appState.weeklyAverageSleepHours),
                Icons.access_time,
              ),
              const SizedBox(height: 24),

              // ─── Recommendation Routine ───
              const Text('Recommendation Routine', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(
                hasData ? 'Personalized based on your sleep data' : 'Default recommendations — log sleep for personalized tips',
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
              const SizedBox(height: 12),
              ...appState.dynamicRecommendations.map((rec) =>
                _buildRoutineItem(rec['duration']!, rec['title']!, rec['desc']!),
              ),

              if (!hasData) ...[
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.accentGold.withAlpha(15),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.accentGold.withAlpha(40)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.lightbulb_outline, color: AppColors.accentGold),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Start logging your sleep to unlock personalized insights and recommendations!',
                          style: TextStyle(color: AppColors.accentGold, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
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

  Color _getScoreColor(double score) {
    if (score >= 80) return Colors.greenAccent;
    if (score >= 60) return AppColors.accentGold;
    return Colors.orangeAccent;
  }

  Color _getCaffeineColor(String status) {
    if (status.contains('+')) return Colors.greenAccent;
    if (status.contains('-5')) return AppColors.accentGold;
    if (status.contains('-15')) return Colors.orangeAccent;
    if (status.contains('-20')) return Colors.redAccent;
    return AppColors.textSecondary;
  }

  Color _getScreenTimeColor(String status) {
    if (status == 'No data') return AppColors.textSecondary;
    final pctStr = status.replaceAll(RegExp(r'[^0-9]'), '');
    final pct = int.tryParse(pctStr) ?? 0;
    if (pct >= 80) return Colors.greenAccent;
    if (pct >= 50) return AppColors.accentGold;
    return Colors.orangeAccent;
  }

  Color _getDurationColor(double avgHours) {
    if (avgHours == 0) return AppColors.textSecondary;
    if (avgHours >= 7 && avgHours <= 9) return Colors.greenAccent;
    if (avgHours >= 6) return AppColors.accentGold;
    return Colors.orangeAccent;
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.cardBg, borderRadius: BorderRadius.circular(14)),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _buildInsightCard(String title, String status, String desc, Color indicatorColor, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.cardBg, borderRadius: BorderRadius.circular(16)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(backgroundColor: indicatorColor.withAlpha(40), child: Icon(icon, color: indicatorColor)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(child: Text(title, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold))),
                    const SizedBox(width: 8),
                    Text(status, style: TextStyle(color: indicatorColor, fontWeight: FontWeight.bold, fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(desc, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildRoutineItem(String duration, String title, String desc) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: AppColors.cardBg, borderRadius: BorderRadius.circular(12)),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(8)),
              child: Text(duration, style: const TextStyle(color: AppColors.accentGold, fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
                  Text(desc, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}