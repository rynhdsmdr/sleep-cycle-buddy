// lib/views/profile/profile_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/constants/colors.dart';
import '../../providers/app_state_provider.dart';
import 'personal_info_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppStateProvider>(context);
    final user = appState.currentUser;
    final memberSince = user != null ? DateFormat('MMM yyyy').format(user.createdAt) : 'N/A';

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(child: Text('Profile', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold))),
              const SizedBox(height: 24),
              Center(
                child: Column(
                  children: [
                    const CircleAvatar(radius: 40, backgroundColor: Colors.amber, child: Icon(Icons.person, size: 40, color: Colors.black)),
                    const SizedBox(height: 12),
                    Text(appState.userName, style: const TextStyle(color: AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.bold)),
                    Text('Dreamer since $memberSince', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              const Text('ACCOUNT SETTINGS', style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
              Material(
                color: Colors.transparent,
                child: ListTile(
                  title: const Text('Personal Information', style: TextStyle(color: AppColors.textPrimary)),
                  trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PersonalInfoPage())),
                ),
              ),
              const SizedBox(height: 16),
              const Text('PREFERENCES', style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
              Material(
                color: Colors.transparent,
                child: SwitchListTile(
                  title: const Text('Notification Settings', style: TextStyle(color: AppColors.textPrimary)),
                  value: appState.notificationEnabled,
                  activeThumbColor: AppColors.accentGold,
                  onChanged: (val) => appState.toggleNotifications(val),
                ),
              ),
              const Material(
                color: Colors.transparent,
                child: ListTile(
                  title: Text('Theme', style: TextStyle(color: AppColors.textPrimary)),
                  subtitle: Text('Midnight Comfort', style: TextStyle(color: AppColors.accentGold, fontSize: 12)),
                  trailing: Icon(Icons.chevron_right, color: AppColors.textSecondary),
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => _confirmLogout(context, appState),
                style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
                child: const Text('Log Out', style: TextStyle(fontWeight: FontWeight.bold)),
              )
            ],
          ),
        ),
      ),
    );
  }

  void _confirmLogout(BuildContext context, AppStateProvider appState) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Log Out', style: TextStyle(color: AppColors.textPrimary)),
        content: const Text('Are you sure you want to log out?', style: TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              appState.logout();
            },
            child: const Text('Log Out', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }
}