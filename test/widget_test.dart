import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uasgemini/main.dart';
import 'package:uasgemini/models/sleep_log_entry.dart';
import 'package:uasgemini/models/user_model.dart';
import 'package:uasgemini/providers/app_state_provider.dart';

Map<String, Object> _savedData({bool withLogs = true}) {
  final now = DateTime.now();
  return {
    'registered_users': UserModel.encodeList([
      UserModel(name: 'Rina Maharani', email: 'rina@example.com', password: 'rahasia1', createdAt: now),
    ]),
    'logged_in_email': 'rina@example.com',
    if (withLogs)
      'sleep_logs': SleepLogEntry.encodeList([
        for (var i = 1; i < 7; i++)
          SleepLogEntry(
            id: '$i',
            bedtime: DateTime(now.year, now.month, now.day - i - 1, 23),
            wakeTime: DateTime(now.year, now.month, now.day - i, 6, 30),
            sleepRating: 2,
            caffeineCount: 3,
            limitedScreenTime: false,
            physicalActivityMinutes: 0,
            createdAt: now,
          ),
      ]),
  };
}

Future<void> _pumpApp(WidgetTester tester) async {
  await tester.pumpWidget(
    ChangeNotifierProvider(create: (_) => AppStateProvider()..init(), child: const SleepCycleBuddyApp()),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    // Real letter widths, so that overflow is detected correctly.
    final font = FontLoader('Figtree')..addFont(rootBundle.load('assets/fonts/Figtree-Regular.ttf'));
    await font.load();
  });

  testWidgets('creating an account opens the home page', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await _pumpApp(tester);
    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Rina');
    await tester.enterText(find.byType(TextField).at(1), 'rina@example.com');
    await tester.enterText(find.byType(TextField).at(2), 'rahasia1');
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    expect(find.textContaining(', Rina'), findsOneWidget);
  });

  testWidgets('a wrong password shows an error', (tester) async {
    SharedPreferences.setMockInitialValues(_savedData()..remove('logged_in_email'));
    await _pumpApp(tester);
    await tester.enterText(find.byType(TextField).at(0), 'rina@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'salah');
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();
    expect(find.text('Wrong email or password'), findsOneWidget);
  });

  for (final withLogs in [true, false]) {
    testWidgets('every page fits a small phone with large text (logs: $withLogs)', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      SharedPreferences.setMockInitialValues(_savedData(withLogs: withLogs));
      await _pumpApp(tester);
      for (var i = 0; i < 5; i++) {
        await tester.tap(find.byType(NavigationDestination).at(i));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'page $i');
      }
    });
  }

  test('the same night cannot be saved twice', () async {
    SharedPreferences.setMockInitialValues({});
    final appState = AppStateProvider();
    expect(await appState.saveSleepLog(), isNull);
    expect(await appState.saveSleepLog(), isNotNull);
    expect(appState.sleepLogs.single.formattedDuration, '8h 15m');
    expect(appState.sleepLogs.single.wakeTime.isAfter(DateTime.now()), isFalse);
  });

  test('sleep tracking continues after the app was closed', () async {
    final start = DateTime.now().subtract(const Duration(hours: 7));
    SharedPreferences.setMockInitialValues({'sleep_start': start.toIso8601String()});
    final appState = AppStateProvider();
    await appState.init();
    expect(appState.isSleeping, isTrue);
    expect(appState.stopSleeping(), isTrue);
    expect(appState.bedtime, TimeOfDay.fromDateTime(start));
    appState.dispose();
  });
}
