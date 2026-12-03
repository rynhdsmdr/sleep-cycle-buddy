import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/colors.dart';
import '../../models/relax_sound.dart';
import '../../providers/app_state_provider.dart';
import '../shared/widgets.dart';

class RelaxPage extends StatelessWidget {
  const RelaxPage({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppStateProvider>();

    return PageBody(
      title: 'Relax',
      children: [
        CardList(children: [for (final sound in RelaxSound.values) _buildSound(context, appState, sound)]),
        const SectionTitle('When to go to bed'),
        _buildPlanner(context, appState),
      ],
    );
  }

  Widget _buildSound(BuildContext context, AppStateProvider appState, RelaxSound sound) {
    final text = Theme.of(context).textTheme;
    final isPlaying = appState.isPlaying(sound);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 12, 14),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(sound.title, style: text.titleMedium),
                    Text(sound.subtitle, style: text.bodyMedium),
                  ],
                ),
              ),
              IconButton.filled(
                tooltip: '${isPlaying ? 'Pause' : 'Play'} ${sound.title.toLowerCase()}',
                constraints: const BoxConstraints.tightFor(width: 48, height: 48),
                icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow),
                onPressed: () async {
                  final played = await appState.toggleSound(sound);
                  if (!played && context.mounted) showMessage(context, 'This sound could not be played.');
                },
              ),
            ],
          ),
          if (isPlaying)
            Row(
              children: [
                const Icon(Icons.volume_up_outlined, color: AppColors.textSecondary, size: 20),
                Expanded(
                  child: Slider(
                    value: appState.volumeOf(sound),
                    semanticFormatterCallback: (v) => '${sound.title} volume ${(v * 100).round()}%',
                    onChanged: (v) => appState.setVolume(sound, v),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildPlanner(BuildContext context, AppStateProvider appState) {
    final text = Theme.of(context).textTheme;
    final goal = appState.wakeGoal;
    return CardList(
      children: [
        InkWell(
          onTap: () async {
            final picked = await showTimePicker(context: context, initialTime: goal);
            if (picked != null) appState.setWakeGoal(picked);
          },
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('To wake up at', style: text.bodyMedium),
                      Text(goal.format(context), style: text.headlineMedium),
                    ],
                  ),
                ),
                const Icon(Icons.edit_outlined, color: AppColors.textSecondary),
              ],
            ),
          ),
        ),
        for (final cycles in const [6, 5, 4])
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Row(
              children: [
                Expanded(child: Text(_bedtimeFor(goal, cycles).format(context), style: text.titleMedium)),
                Text('$cycles cycles, ${cycles * 1.5} hours'.replaceAll('.0', ''), style: text.bodyMedium),
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Text(
            'Includes 15 minutes to fall asleep. Set the alarm itself in your clock app.',
            style: text.bodyMedium,
          ),
        ),
      ],
    );
  }

  /// A sleep cycle takes about 90 minutes.
  static TimeOfDay _bedtimeFor(TimeOfDay wake, int cycles) {
    final minutes = (wake.hour * 60 + wake.minute - cycles * 90 - 15) % (24 * 60);
    return TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
  }
}
