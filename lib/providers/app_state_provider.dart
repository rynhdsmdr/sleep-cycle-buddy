import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/sleep_log_entry.dart';
import '../models/user_model.dart';

class AppStateProvider extends ChangeNotifier {
  // ───────────── NAVIGATION ─────────────
  int _currentNavIndex = 0;
  int get currentNavIndex => _currentNavIndex;

  void setNavIndex(int index) {
    _currentNavIndex = index;
    notifyListeners();
  }

  // ───────────── AUTH ─────────────
  bool _isLoggedIn = false;
  bool get isLoggedIn => _isLoggedIn;

  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;
  List<UserModel> _registeredUsers = [];

  String get userName => _currentUser?.name ?? 'User';
  String get userEmail => _currentUser?.email ?? '';

  /// Initialize provider - load persisted data
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();

    // Load registered users
    final usersJson = prefs.getString('registered_users');
    if (usersJson != null && usersJson.isNotEmpty) {
      _registeredUsers = UserModel.decodeList(usersJson);
    }

    // Load sleep logs
    final logsJson = prefs.getString('sleep_logs');
    if (logsJson != null && logsJson.isNotEmpty) {
      _sleepLogs = SleepLogEntry.decodeList(logsJson);
    }

    // Check if user was logged in
    final loggedInEmail = prefs.getString('logged_in_email');
    if (loggedInEmail != null) {
      try {
        _currentUser = _registeredUsers.firstWhere((u) => u.email == loggedInEmail);
        _isLoggedIn = true;
      } catch (_) {
        _isLoggedIn = false;
      }
    }

    notifyListeners();
  }

  /// Register a new user
  Future<String?> register(String name, String email, String password) async {
    if (name.trim().isEmpty) return 'Name cannot be empty';
    if (email.trim().isEmpty || !email.contains('@')) return 'Enter a valid email';
    if (password.length < 6) return 'Password must be at least 6 characters';

    final emailLower = email.trim().toLowerCase();
    final exists = _registeredUsers.any((u) => u.email == emailLower);
    if (exists) return 'Email already registered';

    final user = UserModel(
      name: name.trim(),
      email: emailLower,
      password: password,
      createdAt: DateTime.now(),
    );
    _registeredUsers.add(user);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('registered_users', UserModel.encodeList(_registeredUsers));

    return null; // success
  }

  /// Login with email and password
  Future<String?> login(String email, String password) async {
    if (email.trim().isEmpty) return 'Enter your email';
    if (password.isEmpty) return 'Enter your password';

    final emailLower = email.trim().toLowerCase();
    try {
      final user = _registeredUsers.firstWhere(
        (u) => u.email == emailLower && u.password == password,
      );
      _currentUser = user;
      _isLoggedIn = true;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('logged_in_email', emailLower);

      notifyListeners();
      return null; // success
    } catch (_) {
      return 'Invalid email or password';
    }
  }

  Future<void> logout() async {
    _isLoggedIn = false;
    _currentUser = null;
    _currentNavIndex = 0;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('logged_in_email');

    notifyListeners();
  }

  // ───────────── SLEEP TRACKING ─────────────
  bool _isSleeping = false;
  bool get isSleeping => _isSleeping;

  DateTime? _sleepStartTime;
  DateTime? get sleepStartTime => _sleepStartTime;

  Timer? _sleepTimer;
  Duration _elapsedSleepTime = Duration.zero;
  Duration get elapsedSleepTime => _elapsedSleepTime;

  String get formattedElapsedTime {
    final hours = _elapsedSleepTime.inHours;
    final minutes = (_elapsedSleepTime.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (_elapsedSleepTime.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  void startSleeping() {
    _isSleeping = true;
    _sleepStartTime = DateTime.now();
    _elapsedSleepTime = Duration.zero;
    _sleepTimer?.cancel();
    _sleepTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _elapsedSleepTime = DateTime.now().difference(_sleepStartTime!);
      notifyListeners();
    });
    notifyListeners();
  }

  void stopSleeping() {
    _isSleeping = false;
    _sleepTimer?.cancel();
    _sleepTimer = null;
    notifyListeners();
  }

  // ───────────── SLEEP LOG ─────────────
  List<SleepLogEntry> _sleepLogs = [];
  List<SleepLogEntry> get sleepLogs => List.unmodifiable(_sleepLogs);

  // Sleep Log Form State
  TimeOfDay _bedtime = const TimeOfDay(hour: 22, minute: 30);
  TimeOfDay get bedtime => _bedtime;
  void setBedtime(TimeOfDay time) { _bedtime = time; notifyListeners(); }

  TimeOfDay _wakeTime = const TimeOfDay(hour: 6, minute: 45);
  TimeOfDay get wakeTime => _wakeTime;
  void setWakeTime(TimeOfDay time) { _wakeTime = time; notifyListeners(); }

  int _caffeineCount = 2;
  int get caffeineCount => _caffeineCount;
  void incrementCaffeine() { _caffeineCount++; notifyListeners(); }
  void decrementCaffeine() { if (_caffeineCount > 0) _caffeineCount--; notifyListeners(); }

  bool _limitedScreenTime = true;
  bool get limitedScreenTime => _limitedScreenTime;
  void toggleScreenTime(bool value) { _limitedScreenTime = value; notifyListeners(); }

  int _selectedSleepRating = 2; // Index 0-4 (Poor to Best)
  int get selectedSleepRating => _selectedSleepRating;
  void setSleepRating(int rating) { _selectedSleepRating = rating; notifyListeners(); }

  int _physicalActivityMinutes = 45;
  int get physicalActivityMinutes => _physicalActivityMinutes;
  void setPhysicalActivityMinutes(int mins) { _physicalActivityMinutes = mins; notifyListeners(); }

  /// Save a sleep log entry
  Future<void> saveSleepLog() async {
    final now = DateTime.now();
    // Construct bedtime and wake time as DateTimes
    DateTime bedDt = DateTime(now.year, now.month, now.day, _bedtime.hour, _bedtime.minute);
    DateTime wakeDt = DateTime(now.year, now.month, now.day, _wakeTime.hour, _wakeTime.minute);

    // If wake time is before bedtime, bedtime was yesterday
    if (wakeDt.isBefore(bedDt) || wakeDt.isAtSameMomentAs(bedDt)) {
      bedDt = bedDt.subtract(const Duration(days: 1));
    }

    // If sleep tracking was active, use actual times
    if (_sleepStartTime != null && _elapsedSleepTime.inMinutes > 0) {
      bedDt = _sleepStartTime!;
      wakeDt = bedDt.add(_elapsedSleepTime);
    }

    final entry = SleepLogEntry(
      id: '${now.millisecondsSinceEpoch}',
      bedtime: bedDt,
      wakeTime: wakeDt,
      sleepRating: _selectedSleepRating,
      caffeineCount: _caffeineCount,
      limitedScreenTime: _limitedScreenTime,
      physicalActivityMinutes: _physicalActivityMinutes,
      createdAt: now,
    );

    _sleepLogs.add(entry);

    // Persist
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('sleep_logs', SleepLogEntry.encodeList(_sleepLogs));

    // Reset sleep tracking
    _isSleeping = false;
    _sleepTimer?.cancel();
    _sleepTimer = null;
    _sleepStartTime = null;
    _elapsedSleepTime = Duration.zero;

    notifyListeners();
  }

  /// Get the last night's entry
  SleepLogEntry? get lastNightEntry {
    if (_sleepLogs.isEmpty) return null;
    final sorted = List<SleepLogEntry>.from(_sleepLogs)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted.first;
  }

  /// Get last 7 days of sleep data for chart
  List<SleepLogEntry> get weeklyLogs {
    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 7));
    return _sleepLogs
        .where((e) => e.createdAt.isAfter(weekAgo))
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  /// Average sleep hours for the week
  double get weeklyAverageSleepHours {
    final logs = weeklyLogs;
    if (logs.isEmpty) return 0;
    final total = logs.fold<int>(0, (sum, e) => sum + e.sleepDuration.inMinutes);
    return total / logs.length / 60.0;
  }

  /// Average sleep score for the week
  double get weeklyAverageSleepScore {
    final logs = weeklyLogs;
    if (logs.isEmpty) return 0;
    final total = logs.fold<double>(0, (sum, e) => sum + e.sleepScore);
    return total / logs.length;
  }

  /// Get chart data points (hours slept per day, last 7 days)
  List<MapEntry<DateTime, double>> get weeklyChartData {
    final now = DateTime.now();
    final result = <MapEntry<DateTime, double>>[];

    for (int i = 6; i >= 0; i--) {
      final day = DateTime(now.year, now.month, now.day).subtract(Duration(days: i));
      final dayLogs = _sleepLogs.where((e) {
        final logDay = DateTime(e.createdAt.year, e.createdAt.month, e.createdAt.day);
        return logDay.isAtSameMomentAs(day);
      }).toList();

      double hours = 0;
      if (dayLogs.isNotEmpty) {
        hours = dayLogs.fold<int>(0, (sum, e) => sum + e.sleepDuration.inMinutes) / 60.0;
      }
      result.add(MapEntry(day, hours));
    }

    return result;
  }

  // ───────────── INSIGHTS ─────────────

  /// Caffeine impact insight
  String get caffeineInsightStatus {
    final logs = weeklyLogs;
    if (logs.isEmpty) return 'No data';
    final avgCaffeine = logs.fold<int>(0, (sum, e) => sum + e.caffeineCount) / logs.length;
    if (avgCaffeine > 3) return '-20% Quality';
    if (avgCaffeine > 2) return '-15% Quality';
    if (avgCaffeine > 1) return '-5% Quality';
    return '+5% Quality';
  }

  String get caffeineInsightDesc {
    final logs = weeklyLogs;
    if (logs.isEmpty) return 'Start logging to see caffeine impact.';
    final avgCaffeine = logs.fold<int>(0, (sum, e) => sum + e.caffeineCount) / logs.length;
    if (avgCaffeine > 3) return 'High caffeine intake detected. Consider reducing to under 2 cups.';
    if (avgCaffeine > 2) return 'Caffeine after 4 PM reduces deep sleep cycles.';
    if (avgCaffeine > 1) return 'Moderate caffeine level. Try cutting back after noon.';
    return 'Great caffeine control! Your deep sleep benefits.';
  }

  /// Screen time insight
  String get screenTimeInsightStatus {
    final logs = weeklyLogs;
    if (logs.isEmpty) return 'No data';
    final limited = logs.where((e) => e.limitedScreenTime).length;
    final pct = (limited / logs.length * 100).round();
    return '$pct% Compliance';
  }

  String get screenTimeInsightDesc {
    final logs = weeklyLogs;
    if (logs.isEmpty) return 'Start logging to see screen time impact.';
    final limited = logs.where((e) => e.limitedScreenTime).length;
    final pct = limited / logs.length;
    if (pct >= 0.8) return 'Excellent screen time management. Your REM cycles are improving.';
    if (pct >= 0.5) return 'Consistent screen limiting helps. Aim for every night.';
    return 'Reducing screen time before bed could significantly improve sleep quality.';
  }

  /// Sleep duration insight
  String get durationInsightStatus {
    if (weeklyLogs.isEmpty) return 'No data';
    final avg = weeklyAverageSleepHours;
    return '${avg.toStringAsFixed(1)}h Avg';
  }

  String get durationInsightDesc {
    if (weeklyLogs.isEmpty) return 'Start logging to see duration insights.';
    final avg = weeklyAverageSleepHours;
    if (avg >= 7 && avg <= 9) return 'Perfect! You\'re within the optimal 7-9 hour range.';
    if (avg >= 6) return 'Close to optimal. Try adding 30 more minutes for better recovery.';
    return 'Below recommended hours. Aim for at least 7 hours each night.';
  }

  /// Dynamic recommendations based on data
  List<Map<String, String>> get dynamicRecommendations {
    final recs = <Map<String, String>>[];
    final logs = weeklyLogs;

    if (logs.isEmpty) {
      return [
        {'duration': '15 Min', 'title': 'Physical Reading', 'desc': 'Neutralizes dopamine, avoid blue light.'},
        {'duration': '10 Min', 'title': 'Warm Shower', 'desc': 'Signals your body it\'s time for rest.'},
        {'duration': '20 Min', 'title': 'Breathwork', 'desc': 'Guided 4-7-8 deep relaxation.'},
      ];
    }

    final avgCaffeine = logs.fold<int>(0, (sum, e) => sum + e.caffeineCount) / logs.length;
    final limitedPct = logs.where((e) => e.limitedScreenTime).length / logs.length;
    final avgHours = weeklyAverageSleepHours;
    final avgScore = weeklyAverageSleepScore;

    if (avgCaffeine > 2) {
      recs.add({'duration': '🚫 All Day', 'title': 'Cut Caffeine After 2 PM', 'desc': 'Your avg ${avgCaffeine.toStringAsFixed(1)} cups/day affects deep sleep.'});
    }

    if (limitedPct < 0.7) {
      recs.add({'duration': '30 Min', 'title': 'Screen-Free Wind Down', 'desc': 'Try reading or journaling before bed instead.'});
    }

    if (avgHours < 7) {
      recs.add({'duration': '⏰ Nightly', 'title': 'Earlier Bedtime', 'desc': 'Move bedtime 30 min earlier to reach 7+ hours.'});
    }

    recs.add({'duration': '15 Min', 'title': 'Physical Reading', 'desc': 'Neutralizes dopamine, avoid blue light.'});

    if (avgScore < 70) {
      recs.add({'duration': '10 Min', 'title': 'Warm Shower', 'desc': 'Signals your body it\'s time for rest.'});
    }

    recs.add({'duration': '20 Min', 'title': 'Breathwork', 'desc': 'Guided 4-7-8 deep relaxation.'});

    return recs;
  }

  // ───────────── RELAX AUDIO ─────────────
  double _rainVolume = 0.6;
  double get rainVolume => _rainVolume;
  void setRainVolume(double vol) { _rainVolume = vol; notifyListeners(); }

  bool _isRainPlaying = true;
  bool get isRainPlaying => _isRainPlaying;
  void toggleRainPlay() { _isRainPlaying = !_isRainPlaying; notifyListeners(); }

  // ───────────── NOTIFICATIONS ─────────────
  bool _notificationEnabled = true;
  bool get notificationEnabled => _notificationEnabled;
  void toggleNotifications(bool val) { _notificationEnabled = val; notifyListeners(); }

  /// Delete a sleep log entry
  Future<void> deleteSleepLog(String id) async {
    _sleepLogs.removeWhere((e) => e.id == id);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('sleep_logs', SleepLogEntry.encodeList(_sleepLogs));
    notifyListeners();
  }

  @override
  void dispose() {
    _sleepTimer?.cancel();
    super.dispose();
  }
}