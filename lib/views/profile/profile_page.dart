import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/constants/colors.dart';
import '../../providers/app_state_provider.dart';
import '../shared/widgets.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppStateProvider>();
    final user = appState.currentUser;

    return PageBody(
      title: 'Profile',
      children: [
        CardList(
          children: [
            _buildRow(context, 'Name', appState.userName),
            _buildRow(context, 'Email', appState.userEmail),
            if (user != null) _buildRow(context, 'Member since', DateFormat('MMMM yyyy').format(user.createdAt)),
            _buildRow(context, 'Nights logged', '${appState.sleepLogs.length}'),
          ],
        ),
        const SizedBox(height: 20),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: AppColors.danger),
          onPressed: () async {
            final confirmed = await confirm(
              context,
              title: 'Log out?',
              message: 'Your sleep logs stay on this device.',
              action: 'Log out',
            );
            if (confirmed) appState.logout();
          },
          child: const Text('Log out'),
        ),
      ],
    );
  }

  Widget _buildRow(BuildContext context, String label, String value) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          Text(label, style: text.bodyMedium),
          const SizedBox(width: 16),
          Expanded(child: Text(value, style: text.bodyLarge, textAlign: TextAlign.end)),
        ],
      ),
    );
  }
}
