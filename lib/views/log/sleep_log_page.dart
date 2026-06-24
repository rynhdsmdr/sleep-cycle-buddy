import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/colors.dart';
import '../../providers/app_state_provider.dart';

class SleepLogPage extends StatelessWidget {
  const SleepLogPage({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppStateProvider>(context);
    final greeting = _getGreeting();

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('$greeting, ${appState.userName}', style: const TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              const Text('Rest Schedule', style: TextStyle(color: AppColors.textPrimary, fontSize: 14)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _buildTimeCard(context, appState, 'Bedtime', appState.bedtime, true)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildTimeCard(context, appState, 'Wake Time', appState.wakeTime, false)),
                ],
              ),
              if (appState.isSleeping) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.accentGold.withAlpha(20),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.accentGold.withAlpha(60)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.nightlight_round, color: AppColors.accentGold, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Tracking active: ${appState.formattedElapsedTime}',
                          style: const TextStyle(color: AppColors.accentGold, fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),
              const Text('How did you sleep?', style: TextStyle(color: AppColors.textPrimary, fontSize: 14)),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(5, (index) {
                  final emojis = ['😢', '😐', '🙂', '😀', '🤩'];
                  final labels = ['Poor', 'Fair', 'Good', 'Great', 'Best'];
                  bool isSelected = appState.selectedSleepRating == index;
                  return GestureDetector(
                    onTap: () => appState.setSleepRating(index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.accentGold.withAlpha(30) : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? AppColors.accentGold : Colors.transparent,
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(emojis[index], style: TextStyle(fontSize: 28, color: Colors.white.withAlpha(isSelected ? 255 : 100))),
                          const SizedBox(height: 4),
                          Text(labels[index], style: TextStyle(color: isSelected ? AppColors.accentGold : AppColors.textSecondary, fontSize: 11, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                        ],
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 24),
              const Text('Daily Influencers', style: TextStyle(color: AppColors.textPrimary, fontSize: 14)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppColors.cardBg, borderRadius: BorderRadius.circular(16)),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('☕ Caffeine', style: TextStyle(color: AppColors.textPrimary)),
                        Row(
                          children: [
                            _buildCircleButton(Icons.remove, () => appState.decrementCaffeine()),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              child: Text('${appState.caffeineCount}', style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 16)),
                            ),
                            _buildCircleButton(Icons.add, () => appState.incrementCaffeine()),
                          ],
                        )
                      ],
                    ),
                    const Divider(color: AppColors.dividerColor),
                    Material(
                      color: Colors.transparent,
                      child: SwitchListTile(
                        title: const Text('📱 Limited Screen Time', style: TextStyle(color: AppColors.textPrimary, fontSize: 14)),
                        value: appState.limitedScreenTime,
                        activeThumbColor: AppColors.accentGold,
                        activeTrackColor: AppColors.accentGold.withAlpha(80),
                        onChanged: (val) => appState.toggleScreenTime(val),
                      ),
                    ),
                    const Divider(color: AppColors.dividerColor),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('🏃 Physical Activity', style: TextStyle(color: AppColors.textPrimary)),
                        GestureDetector(
                          onTap: () => _showActivityPicker(context, appState),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text('${appState.physicalActivityMinutes} m', style: const TextStyle(color: AppColors.accentGold, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Recent sleep logs
              if (appState.sleepLogs.isNotEmpty) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Recent Logs', style: TextStyle(color: AppColors.textPrimary, fontSize: 14)),
                    Text('${appState.sleepLogs.length} entries', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 12),
                ...appState.sleepLogs.reversed.take(5).map((entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: AppColors.cardBg, borderRadius: BorderRadius.circular(12)),
                    child: Row(
                      children: [
                        const Icon(Icons.nights_stay, color: AppColors.accentGold, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(entry.formattedDuration, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
                              Text(entry.qualityLabel, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                            ],
                          ),
                        ),
                        Text(
                          _formatDate(entry.createdAt),
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => _confirmDelete(context, appState, entry.id),
                          child: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 18),
                        ),
                      ],
                    ),
                  ),
                )),
              ],
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accentGold,
                  foregroundColor: AppColors.background,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                ),
                onPressed: () => _handleSave(context, appState),
                child: const Text('Save', style: TextStyle(fontWeight: FontWeight.bold)),
              )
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

  String _formatDate(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final logDay = DateTime(dt.year, dt.month, dt.day);
    final diff = today.difference(logDay).inDays;

    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return '${dt.day}/${dt.month}';
  }

  Widget _buildTimeCard(BuildContext context, AppStateProvider appState, String title, TimeOfDay time, bool isBedtime) {
    final formattedTime = '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')} ${time.period == DayPeriod.am ? 'AM' : 'PM'}';

    return GestureDetector(
      onTap: () async {
        final picked = await showTimePicker(
          context: context,
          initialTime: time,
          builder: (context, child) {
            return Theme(
              data: ThemeData.dark().copyWith(
                colorScheme: const ColorScheme.dark(
                  primary: AppColors.accentGold,
                  surface: AppColors.cardBg,
                ),
              ),
              child: child!,
            );
          },
        );
        if (picked != null) {
          if (isBedtime) {
            appState.setBedtime(picked);
          } else {
            appState.setWakeTime(picked);
          }
        }
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: AppColors.cardBg, borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                const Icon(Icons.edit, color: AppColors.textSecondary, size: 14),
              ],
            ),
            const SizedBox(height: 4),
            Text(formattedTime, style: const TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildCircleButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: AppColors.background,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.dividerColor),
        ),
        child: Icon(icon, color: Colors.white, size: 16),
      ),
    );
  }

  void _showActivityPicker(BuildContext context, AppStateProvider appState) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        int selectedMins = appState.physicalActivityMinutes;
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Physical Activity Duration', style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Slider(
                    value: selectedMins.toDouble(),
                    min: 0,
                    max: 180,
                    divisions: 36,
                    activeColor: AppColors.accentGold,
                    label: '$selectedMins min',
                    onChanged: (val) {
                      setModalState(() => selectedMins = val.round());
                    },
                  ),
                  Text('$selectedMins minutes', style: const TextStyle(color: AppColors.accentGold, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accentGold,
                      foregroundColor: AppColors.background,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                    ),
                    onPressed: () {
                      appState.setPhysicalActivityMinutes(selectedMins);
                      Navigator.pop(context);
                    },
                    child: const Text('Confirm'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _handleSave(BuildContext context, AppStateProvider appState) async {
    await appState.saveSleepLog();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('✅ Sleep log saved successfully!'),
          backgroundColor: Colors.green.shade700,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ),
      );
    }
  }

  void _confirmDelete(BuildContext context, AppStateProvider appState, String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Log', style: TextStyle(color: AppColors.textPrimary)),
        content: const Text('Are you sure you want to delete this sleep log entry?', style: TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              appState.deleteSleepLog(id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Sleep log deleted'),
                  backgroundColor: AppColors.cardBg,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  margin: const EdgeInsets.all(16),
                ),
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }
}