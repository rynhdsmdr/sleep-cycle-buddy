import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme.dart';
import 'providers/app_state_provider.dart';
import 'views/auth/login_page.dart';
import 'views/shared/main_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppStateProvider()..init(),
      child: const SleepCycleBuddyApp(),
    ),
  );
}

class SleepCycleBuddyApp extends StatelessWidget {
  const SleepCycleBuddyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SleepCycle Buddy',
      debugShowCheckedModeBanner: false,
      theme: appTheme,
      home: Consumer<AppStateProvider>(
        builder: (context, appState, _) {
          if (!appState.isReady) return const Scaffold();
          return appState.isLoggedIn ? const MainShell() : const LoginPage();
        },
      ),
    );
  }
}
