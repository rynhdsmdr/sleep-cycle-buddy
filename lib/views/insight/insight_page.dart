import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/colors.dart';
import '../../models/sleep_insight.dart';
import '../../providers/app_state_provider.dart';
import '../shared/widgets.dart';

class InsightPage extends StatelessWidget {
  const InsightPage({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppStateProvider>();
    final text = Theme.of(context).textTheme;
    final insights = appState.insights;

    return PageBody(
      title: 'Insights',
      children: [
        if (insights.isEmpty)
          EmptyState(
            title: 'Nothing logged in the last 7 days',
            message: 'Log a night to see how your habits compare.',
            onLog: () => appState.setNavIndex(1),
          )
        else ...[
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Sleep score, last 7 days', style: text.bodyMedium),
                const SizedBox(height: 4),
                Text.rich(
                  TextSpan(
                    text: appState.weeklyAverageSleepScore.toStringAsFixed(0),
                    style: text.displayMedium,
                    children: [TextSpan(text: ' out of 100', style: text.bodyLarge!.copyWith(letterSpacing: 0))],
                  ),
                ),
                const SizedBox(height: 8),
                Text('Based on your sleep duration, ratings and habits.', style: text.bodyMedium),
              ],
            ),
          ),
          const SectionTitle('What affects your sleep'),
          CardList(children: [for (final insight in insights) _buildInsight(context, insight)]),
        ],
        const SectionTitle('Try tonight'),
        CardList(
          children: [
            for (final rec in appState.recommendations)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(rec.title, style: text.bodyLarge),
                    Text(rec.detail, style: text.bodyMedium),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildInsight(BuildContext context, SleepInsight insight) {
    final text = Theme.of(context).textTheme;
    final (icon, color, label) = switch (insight.level) {
      InsightLevel.good => (Icons.check_circle_outline, AppColors.good, 'Good'),
      InsightLevel.fair => (Icons.remove_circle_outline, AppColors.accentGold, 'Fair'),
      InsightLevel.poor => (Icons.error_outline, AppColors.danger, 'Needs work'),
    };
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(insight.title, style: text.bodyMedium)),
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 6),
              Text(label, style: text.bodyMedium),
            ],
          ),
          const SizedBox(height: 2),
          Text(insight.value, style: text.titleMedium),
          const SizedBox(height: 4),
          Text(insight.advice, style: text.bodyMedium),
        ],
      ),
    );
  }
}
