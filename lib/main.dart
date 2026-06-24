import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/constants/colors.dart';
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
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.background,
        fontFamily: 'Sans-Serif',
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: AppColors.textPrimary),
          bodyMedium: TextStyle(color: AppColors.textSecondary),
        ),
      ),
      home: Consumer<AppStateProvider>(
        builder: (context, appState, _) {
          return appState.isLoggedIn ? const MainShell() : const LoginPage();
        },
      ),
    );
  }
}