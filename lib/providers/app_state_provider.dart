import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/relax_sound.dart';
import '../models/sleep_insight.dart';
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
  /// False until the saved data is loaded.
  bool _isReady = false;
  bool get isReady => _isReady;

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

    final sleepStart = DateTime.tryParse(prefs.getString('sleep_start') ?? '');
    if (sleepStart != null) _trackFrom(sleepStart);

    final wakeGoal = prefs.getInt('wake_goal');
    if (wakeGoal != null) _wakeGoal = TimeOfDay(hour: wakeGoal ~/ 60, minute: wakeGoal % 60);

    _isReady = true;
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
      return 'Wrong email or password';
    }
  }

  Future<void> logout() async {
    _isLoggedIn = false;
    _currentUser = null;
    _currentNavIndex = 0;
    _playing.clear();
    for (final player in _players.values) {
      player.pause();
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('logged_in_email');

    notifyListeners();
  }

  // ───────────── SLEEP TRACKING ─────────────
  DateTime? _sleepStartTime;
  Timer? _sleepTimer;

  bool get isSleeping => _sleepStartTime != null;

  String get formattedElapsedTime {
    final start = _sleepStartTime;
    final elapsed = start == null ? Duration.zero : DateTime.now().difference(start);
    final minutes = (elapsed.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (elapsed.inSeconds % 60).toString().padLeft(2, '0');
    return '${elapsed.inHours}:$minutes:$seconds';
  }

  void _trackFrom(DateTime start) {
    _sleepStartTime = start;
    _sleepTimer?.cancel();
    _sleepTimer = Timer.periodic(const Duration(seconds: 1), (_) => notifyListeners());
  }

  /// The start time is stored, so tracking survives the app being closed overnight.
  Future<void> startSleeping() async {
    final start = DateTime.now();
    _trackFrom(start);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('sleep_start', start.toIso8601String());
  }

  /// Stops tracking and puts the tracked times in the log form.
  /// Returns false when less than a minute was tracked.
  bool stopSleeping() {
    final start = _sleepStartTime;
    if (start == null) return false;
    final now = DateTime.now();
    final worthLogging = now.difference(start).inMinutes > 0;
    if (worthLogging) {
      _bedtime = TimeOfDay.fromDateTime(start);
      _wakeTime = TimeOfDay.fromDateTime(now);
    }
    _sleepStartTime = null;
    _sleepTimer?.cancel();
    SharedPreferences.getInstance().then((prefs) => prefs.remove('sleep_start'));
    notifyListeners();
    return worthLogging;
  }

  // ───────────── SLEEP LOG ─────────────
  List<SleepLogEntry> _sleepLogs = [];

  /// All entries, latest night first.
  List<SleepLogEntry> get sleepLogs =>
      List.of(_sleepLogs)..sort((a, b) => b.wakeTime.compareTo(a.wakeTime));

  // Sleep Log Form State
  TimeOfDay _bedtime = const TimeOfDay(hour: 22, minute: 30);
  TimeOfDay get bedtime => _bedtime;
  void setBedtime(TimeOfDay time) { _bedtime = time; notifyListeners(); }

  TimeOfDay _wakeTime = const TimeOfDay(hour: 6, minute: 45);
  TimeOfDay get wakeTime => _wakeTime;
  void setWakeTime(TimeOfDay time) { _wakeTime = time; notifyListeners(); }

  int _caffeineCount = 0;
  int get caffeineCount => _caffeineCount;
  void setCaffeineCount(int cups) { _caffeineCount = cups; notifyListeners(); }

  bool _limitedScreenTime = false;
  bool get limitedScreenTime => _limitedScreenTime;
  void toggleScreenTime(bool value) { _limitedScreenTime = value; notifyListeners(); }

  int _selectedSleepRating = 2; // Index 0-4 (Poor to Best)
  int get selectedSleepRating => _selectedSleepRating;
  void setSleepRating(int rating) { _selectedSleepRating = rating; notifyListeners(); }

  int _physicalActivityMinutes = 0;
  int get physicalActivityMinutes => _physicalActivityMinutes;
  void setPhysicalActivityMinutes(int mins) { _physicalActivityMinutes = mins; notifyListeners(); }

  /// The most recent night that fits the times in the form.
  ({DateTime bed, DateTime wake}) get formNight {
    final now = DateTime.now();
    DateTime at(DateTime day, TimeOfDay t, [int daysBack = 0]) =>
        DateTime(day.year, day.month, day.day - daysBack, t.hour, t.minute);

    var wake = at(now, _wakeTime);
    if (wake.isAfter(now)) wake = at(now, _wakeTime, 1);
    var bed = at(wake, _bedtime);
    if (!bed.isBefore(wake)) bed = at(wake, _bedtime, 1);
    return (bed: bed, wake: wake);
  }

  /// Save a sleep log entry. Returns an error message, or null on success.
  Future<String?> saveSleepLog() async {
    final now = DateTime.now();
    final night = formNight;
    final overlaps = _sleepLogs.any(
      (e) => night.bed.isBefore(e.wakeTime) && night.wake.isAfter(e.bedtime),
    );
    if (overlaps) {
      return 'You already logged sleep at these times. Change the times, or delete the earlier log.';
    }

    _sleepLogs.add(SleepLogEntry(
      id: '${now.millisecondsSinceEpoch}',
      bedtime: night.bed,
      wakeTime: night.wake,
      sleepRating: _selectedSleepRating,
      caffeineCount: _caffeineCount,
      limitedScreenTime: _limitedScreenTime,
      physicalActivityMinutes: _physicalActivityMinutes,
      createdAt: now,
    ));
    notifyListeners();
    await _persistLogs();
    return null;
  }

  /// Delete a sleep log entry
  Future<void> deleteSleepLog(String id) async {
    _sleepLogs.removeWhere((e) => e.id == id);
    notifyListeners();
    await _persistLogs();
  }

  Future<void> _persistLogs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('sleep_logs', SleepLogEntry.encodeList(_sleepLogs));
  }

  // ───────────── LAST 7 DAYS ─────────────

  /// The last 7 days, oldest first, each with the sleep that ended on that day.
  List<({DateTime day, List<SleepLogEntry> logs})> get week {
    final now = DateTime.now();
    return List.generate(7, (i) {
      final day = DateTime(now.year, now.month, now.day - 6 + i);
      return (day: day, logs: _sleepLogs.where((e) => DateUtils.isSameDay(e.wakeTime, day)).toList());
    });
  }

  List<SleepLogEntry> get weeklyLogs => week.expand((d) => d.logs).toList();

  double _weeklyAverage(num Function(SleepLogEntry) value) {
    final logs = weeklyLogs;
    if (logs.isEmpty) return 0;
    return logs.fold<double>(0, (sum, e) => sum + value(e)) / logs.length;
  }

  Duration get weeklyAverageSleep =>
      Duration(minutes: _weeklyAverage((e) => e.sleepDuration.inMinutes).round());

  double get weeklyAverageSleepScore => _weeklyAverage((e) => e.sleepScore);

  // ───────────── INSIGHTS ─────────────

  List<SleepInsight> get insights {
    final logs = weeklyLogs;
    if (logs.isEmpty) return const [];

    final sleep = weeklyAverageSleep;
    final (sleepLevel, sleepAdvice) = switch (sleep.inMinutes) {
      < 6 * 60 => (InsightLevel.poor, 'Well below the recommended 7 to 9 hours.'),
      < 7 * 60 => (InsightLevel.fair, 'A little short. Going to bed 30 minutes earlier would help.'),
      <= 9 * 60 => (InsightLevel.good, 'Within the recommended 7 to 9 hours.'),
      _ => (InsightLevel.fair, 'Longer than the recommended 7 to 9 hours.'),
    };

    final cups = _weeklyAverage((e) => e.caffeineCount);
    final (cupsLevel, cupsAdvice) = switch (cups) {
      <= 1 => (InsightLevel.good, 'Low enough that it should rarely disturb your sleep.'),
      <= 2 => (InsightLevel.fair, 'Moderate. Try to have the last cup before noon.'),
      _ => (InsightLevel.poor, 'High. Caffeine late in the day makes sleep lighter.'),
    };

    final limited = logs.where((e) => e.limitedScreenTime).length;
    final (screenLevel, screenAdvice) = switch (limited / logs.length) {
      >= 0.8 => (InsightLevel.good, 'You put screens away before bed on most nights.'),
      >= 0.5 => (InsightLevel.fair, 'A good start. Aim for every night.'),
      _ => (InsightLevel.poor, 'Screens before bed can make it harder to fall asleep.'),
    };

    return [
      SleepInsight(title: 'Sleep duration', value: formatDuration(sleep), advice: sleepAdvice, level: sleepLevel),
      SleepInsight(title: 'Caffeine', value: '${cups.toStringAsFixed(1)} cups a day', advice: cupsAdvice, level: cupsLevel),
      SleepInsight(title: 'Limited screen time', value: '$limited of ${logs.length} nights', advice: screenAdvice, level: screenLevel),
    ];
  }

  /// Recommendations based on the last 7 days
  List<Recommendation> get recommendations {
    final hasLogs = weeklyLogs.isNotEmpty;
    final limitedShare = _weeklyAverage((e) => e.limitedScreenTime ? 1 : 0);
    return [
      if (_weeklyAverage((e) => e.caffeineCount) > 2)
        const Recommendation('Skip caffeine after 2 PM', 'It stays in your body for hours.'),
      if (hasLogs && limitedShare < 0.7)
        const Recommendation('Put screens away', '30 minutes before bed.'),
      if (hasLogs && weeklyAverageSleep.inHours < 7)
        const Recommendation('Go to bed earlier', 'Start with 30 minutes.'),
      const Recommendation('Read a paper book', '15 minutes in dim light.'),
      if (weeklyAverageSleepScore < 70)
        const Recommendation('Take a warm shower', '10 minutes, about an hour before bed.'),
      const Recommendation('Breathe slowly', 'In for 4 seconds, hold for 7, out for 8.'),
    ];
  }

  // ───────────── RELAX ─────────────
  TimeOfDay _wakeGoal = const TimeOfDay(hour: 6, minute: 30);
  TimeOfDay get wakeGoal => _wakeGoal;

  Future<void> setWakeGoal(TimeOfDay time) async {
    _wakeGoal = time;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('wake_goal', time.hour * 60 + time.minute);
  }

  final Map<RelaxSound, AudioPlayer> _players = {};
  final Set<RelaxSound> _playing = {};
  final Map<RelaxSound, double> _volumes = {};

  bool isPlaying(RelaxSound sound) => _playing.contains(sound);
  double volumeOf(RelaxSound sound) => _volumes[sound] ?? 0.6;

  /// Returns false when the sound could not be played.
  Future<bool> toggleSound(RelaxSound sound) async {
    if (_playing.remove(sound)) {
      notifyListeners();
      await _players[sound]?.pause();
      return true;
    }
    _playing.add(sound);
    notifyListeners();
    try {
      var player = _players[sound];
      if (player == null) {
        player = _players[sound] = AudioPlayer();
        // Lets rain and ocean play together.
        await player.setAudioContext(
          AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers).build(),
        );
        await player.setReleaseMode(ReleaseMode.loop);
      }
      await player.play(AssetSource(sound.asset), volume: volumeOf(sound));
      // Paused again while it was still loading.
      if (!_playing.contains(sound)) await player.pause();
      return true;
    } catch (_) {
      _playing.remove(sound);
      notifyListeners();
      return false;
    }
  }

  void setVolume(RelaxSound sound, double volume) {
    _volumes[sound] = volume;
    _players[sound]?.setVolume(volume);
    notifyListeners();
  }

  @override
  void dispose() {
    _sleepTimer?.cancel();
    for (final player in _players.values) {
      player.dispose();
    }
    super.dispose();
  }
}
