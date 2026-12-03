import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_state_provider.dart';
import '../dashboard/dashboard_page.dart';
import '../log/sleep_log_page.dart';
import '../insight/insight_page.dart';
import '../relax/relax_page.dart';
import '../profile/profile_page.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key});

  static const List<Widget> _screens = [
    DashboardPage(),
    SleepLogPage(),
    InsightPage(),
    RelaxPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppStateProvider>();

    return Scaffold(
      body: _screens[appState.currentNavIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: appState.currentNavIndex,
        onDestinationSelected: appState.setNavIndex,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.edit_calendar_outlined), selectedIcon: Icon(Icons.edit_calendar), label: 'Log'),
          NavigationDestination(icon: Icon(Icons.insights), label: 'Insights'),
          NavigationDestination(icon: Icon(Icons.spa_outlined), selectedIcon: Icon(Icons.spa), label: 'Relax'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
