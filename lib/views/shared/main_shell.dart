// lib/views/shared/main_shell.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/colors.dart';
import '../../providers/app_state_provider.dart';
import '../dashboard/dashboard_page.dart';
import '../log/sleep_log_page.dart';
import '../insight/insight_page.dart';
import '../relax/relax_alarm_page.dart';
import '../profile/profile_page.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key});

  final List<Widget> _screens = const [
    DashboardPage(),
    SleepLogPage(),
    InsightPage(),
    RelaxAlarmPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppStateProvider>(context);

    return Scaffold(
      body: _screens[appState.currentNavIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppColors.background,
        selectedItemColor: AppColors.accentGold,
        unselectedItemColor: AppColors.textSecondary,
        currentIndex: appState.currentNavIndex,
        onTap: (index) => appState.setNavIndex(index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.edit_calendar), label: 'Log'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Insights'),
          BottomNavigationBarItem(icon: Icon(Icons.notifications_active), label: 'Relax'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}