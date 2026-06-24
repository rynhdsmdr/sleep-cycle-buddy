import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/colors.dart';
import '../../providers/app_state_provider.dart';

class RelaxAlarmPage extends StatelessWidget {
  const RelaxAlarmPage({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppStateProvider>(context);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Gentle Wake Alarm', style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(color: AppColors.cardBg, borderRadius: BorderRadius.circular(16)),
                child: const Column(
                  children: [
                    Text('07:30', style: TextStyle(color: AppColors.textPrimary, fontSize: 48, fontWeight: FontWeight.bold)),
                    Text('Tomorrow Morning', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                    SizedBox(height: 12),
                    Chip(
                      backgroundColor: AppColors.background,
                      label: Text('🎵 Birds & Morning Dew', style: TextStyle(color: AppColors.accentGold, fontSize: 12)),
                    )
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Text('Relaxation Sounds', style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              _buildAudioCard(
                title: 'Rain',
                subtitle: 'Soft patter on window',
                isPlaying: appState.isRainPlaying,
                volume: appState.rainVolume,
                onPlayToggle: () => appState.toggleRainPlay(),
                onVolumeChanged: (val) => appState.setRainVolume(val),
              ),
              const SizedBox(height: 12),
              _buildAudioCard(
                title: 'Ocean',
                subtitle: 'Distant rolling tides',
                isPlaying: false,
                volume: 0.3,
                onPlayToggle: () {},
                onVolumeChanged: (val) {},
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAudioCard({
    required String title,
    required String subtitle,
    required bool isPlaying,
    required double volume,
    required VoidCallback onPlayToggle,
    required ValueChanged<double> onVolumeChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.cardBg, borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 16)),
                  Text(subtitle, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                ],
              ),
              IconButton(
                icon: Icon(isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled, color: AppColors.accentGold, size: 36),
                onPressed: onPlayToggle,
              )
            ],
          ),
          if (isPlaying) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.volume_down, color: AppColors.textSecondary, size: 16),
                Expanded(
                  child: Slider(
                    value: volume,
                    activeColor: AppColors.accentGold,
                    onChanged: onVolumeChanged,
                  ),
                ),
                const Icon(Icons.volume_up, color: AppColors.textSecondary, size: 16),
              ],
            )
          ]
        ],
      ),
    );
  }
}