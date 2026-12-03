import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/constants/colors.dart';
import '../../models/sleep_log_entry.dart';
import '../../providers/app_state_provider.dart';
import '../shared/widgets.dart';

class SleepLogPage extends StatefulWidget {
  const SleepLogPage({super.key});

  @override
  State<SleepLogPage> createState() => _SleepLogPageState();
}

class _SleepLogPageState extends State<SleepLogPage> {
  static const _collapsedCount = 5;
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppStateProvider>();
    final logs = appState.sleepLogs;

    return PageBody(
      title: 'Log your sleep',
      children: [
        _buildTimes(context, appState),
        const SectionTitle('How did you sleep?'),
        _buildRating(context, appState),
        const SectionTitle('The day before'),
        _buildHabits(context, appState),
        const SizedBox(height: 20),
        FilledButton(onPressed: () => _handleSave(appState), child: const Text('Save')),
        if (logs.isNotEmpty) ...[
          const SectionTitle('Earlier nights'),
          CardList(
            children: [
              for (final entry in _showAll ? logs : logs.take(_collapsedCount)) _buildEntry(context, appState, entry),
            ],
          ),
          if (logs.length > _collapsedCount)
            TextButton(
              onPressed: () => setState(() => _showAll = !_showAll),
              child: Text(_showAll ? 'Show fewer' : 'Show all ${logs.length}'),
            ),
        ],
      ],
    );
  }

  Widget _buildTimes(BuildContext context, AppStateProvider appState) {
    final text = Theme.of(context).textTheme;
    final night = appState.formNight;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: _buildTime(context, 'Went to bed', appState.bedtime, appState.setBedtime)),
              Expanded(child: _buildTime(context, 'Woke up', appState.wakeTime, appState.setWakeTime)),
            ],
          ),
          const Divider(indent: 20, endIndent: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Text(
              '${formatDuration(night.wake.difference(night.bed))} of sleep, woke up ${_formatDay(night.wake).toLowerCase()}',
              style: text.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTime(BuildContext context, String label, TimeOfDay time, ValueChanged<TimeOfDay> onPicked) {
    final text = Theme.of(context).textTheme;
    return InkWell(
      onTap: () async {
        final picked = await showTimePicker(context: context, initialTime: time, helpText: label);
        if (picked != null) onPicked(picked);
      },
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: text.bodyMedium),
            FittedBox(fit: BoxFit.scaleDown, child: Text(time.format(context), style: text.headlineMedium)),
          ],
        ),
      ),
    );
  }

  Widget _buildRating(BuildContext context, AppStateProvider appState) {
    const ratings = [
      (Icons.sentiment_dissatisfied, 'Poor'),
      (Icons.sentiment_neutral, 'Fair'),
      (Icons.sentiment_satisfied, 'Good'),
      (Icons.sentiment_satisfied_alt, 'Great'),
      (Icons.sentiment_very_satisfied, 'Best'),
    ];
    return AppCard(
      padding: const EdgeInsets.all(6),
      child: Row(
        children: [
          for (final (i, (icon, label)) in ratings.indexed)
            Expanded(child: _buildRatingOption(appState, i, icon, label)),
        ],
      ),
    );
  }

  Widget _buildRatingOption(AppStateProvider appState, int rating, IconData icon, String label) {
    final selected = appState.selectedSleepRating == rating;
    final color = selected ? AppColors.background : AppColors.textSecondary;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.accentGold : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => appState.setSleepRating(rating),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              children: [
                Icon(icon, size: 30, color: color),
                const SizedBox(height: 4),
                Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHabits(BuildContext context, AppStateProvider appState) {
    final text = Theme.of(context).textTheme;
    return CardList(
      children: [
        _buildStepper(
          context,
          label: 'Cups of coffee or tea',
          value: appState.caffeineCount,
          step: 1,
          max: 20,
          onChanged: appState.setCaffeineCount,
        ),
        _buildStepper(
          context,
          label: 'Minutes of exercise',
          value: appState.physicalActivityMinutes,
          step: 15,
          max: 300,
          onChanged: appState.setPhysicalActivityMinutes,
        ),
        SwitchListTile(
          contentPadding: const EdgeInsets.only(left: 20, right: 16),
          title: Text('Limited screen time before bed', style: text.bodyLarge),
          value: appState.limitedScreenTime,
          onChanged: appState.toggleScreenTime,
        ),
      ],
    );
  }

  Widget _buildStepper(
    BuildContext context, {
    required String label,
    required int value,
    required int step,
    required int max,
    required ValueChanged<int> onChanged,
  }) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 8, 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: text.bodyLarge)),
          IconButton(
            tooltip: 'Less: $label',
            icon: const Icon(Icons.remove),
            onPressed: value > 0 ? () => onChanged(value - step) : null,
          ),
          SizedBox(width: 36, child: Text('$value', style: text.titleMedium, textAlign: TextAlign.center)),
          IconButton(
            tooltip: 'More: $label',
            icon: const Icon(Icons.add),
            onPressed: value < max ? () => onChanged(value + step) : null,
          ),
        ],
      ),
    );
  }

  Widget _buildEntry(BuildContext context, AppStateProvider appState, SleepLogEntry entry) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 8, 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_formatDay(entry.wakeTime), style: text.bodyLarge),
                Text(entry.qualityLabel, style: text.bodyMedium),
              ],
            ),
          ),
          Text(entry.formattedDuration, style: text.titleMedium),
          IconButton(
            tooltip: 'Delete',
            icon: const Icon(Icons.delete_outline, color: AppColors.textSecondary),
            onPressed: () => _handleDelete(appState, entry),
          ),
        ],
      ),
    );
  }

  String _formatDay(DateTime time) {
    final now = DateTime.now();
    if (DateUtils.isSameDay(time, now)) return 'Today';
    if (DateUtils.isSameDay(time, DateTime(now.year, now.month, now.day - 1))) return 'Yesterday';
    return DateFormat('EEE, d MMM').format(time);
  }

  Future<void> _handleSave(AppStateProvider appState) async {
    final error = await appState.saveSleepLog();
    if (mounted) showMessage(context, error ?? 'Sleep saved');
  }

  Future<void> _handleDelete(AppStateProvider appState, SleepLogEntry entry) async {
    final confirmed = await confirm(
      context,
      title: 'Delete this night?',
      message: '${_formatDay(entry.wakeTime)}, ${entry.formattedDuration}',
      action: 'Delete',
    );
    if (confirmed) await appState.deleteSleepLog(entry.id);
  }
}
