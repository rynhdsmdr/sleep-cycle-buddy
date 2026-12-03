import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/constants/colors.dart';
import '../../models/sleep_log_entry.dart';
import '../../providers/app_state_provider.dart';
import '../shared/widgets.dart';
import 'week_chart.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppStateProvider>();
    final text = Theme.of(context).textTheme;
    final latest = appState.sleepLogs.firstOrNull;

    return PageBody(
      title: '${_greeting()}, ${appState.userName.split(' ').first}',
      children: [
        if (appState.isSleeping)
          _buildTracker(context, appState)
        else if (latest == null)
          EmptyState(
            title: 'No sleep logged yet',
            message: 'Log a night and it shows up here.',
            onLog: () => appState.setNavIndex(1),
          )
        else
          _buildLatest(context, latest),
        if (appState.weeklyLogs.isNotEmpty) ...[
          const SectionTitle('Last 7 days'),
          AppCard(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('${formatDuration(appState.weeklyAverageSleep)} on average', style: text.bodyLarge),
                const SizedBox(height: 20),
                WeekChart(week: appState.week),
              ],
            ),
          ),
        ],
        if (!appState.isSleeping) ...[
          const SizedBox(height: 20),
          if (latest == null)
            TextButton(onPressed: appState.startSleeping, child: const Text('Start sleep tracking'))
          else
            FilledButton(onPressed: appState.startSleeping, child: const Text('Start sleep tracking')),
        ],
      ],
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  Widget _buildLatest(BuildContext context, SleepLogEntry entry) {
    final text = Theme.of(context).textTheme;
    final isLastNight = DateUtils.isSameDay(entry.wakeTime, DateTime.now());
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(isLastNight ? 'Last night' : DateFormat('EEEE, d MMMM').format(entry.wakeTime), style: text.bodyMedium),
          const SizedBox(height: 4),
          Text(entry.formattedDuration, style: text.displayMedium),
          const SizedBox(height: 8),
          Text(
            '${formatTime(context, entry.bedtime)} to ${formatTime(context, entry.wakeTime)}',
            style: text.bodyLarge,
          ),
          const SizedBox(height: 4),
          Text('${entry.qualityLabel}, about ${entry.formattedDeepSleep} of deep sleep', style: text.bodyMedium),
        ],
      ),
    );
  }

  Widget _buildTracker(BuildContext context, AppStateProvider appState) {
    final text = Theme.of(context).textTheme;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Tracking your sleep', style: text.bodyMedium),
          const SizedBox(height: 4),
          Text(
            appState.formattedElapsedTime,
            style: text.displayMedium!.copyWith(
              color: AppColors.accentGold,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () {
              if (appState.stopSleeping()) {
                appState.setNavIndex(1);
                showMessage(context, 'Your times are filled in. Rate the night and save it.');
              } else {
                showMessage(context, 'That was less than a minute, so there is nothing to log.');
              }
            },
            child: const Text('Wake up'),
          ),
        ],
      ),
    );
  }
}
