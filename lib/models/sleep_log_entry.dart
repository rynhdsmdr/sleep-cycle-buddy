// lib/models/sleep_log_entry.dart
import 'dart:convert';

class SleepLogEntry {
  final String id;
  final DateTime bedtime;
  final DateTime wakeTime;
  final int sleepRating; // 0-4 (Poor to Best)
  final int caffeineCount;
  final bool limitedScreenTime;
  final int physicalActivityMinutes;
  final DateTime createdAt;

  SleepLogEntry({
    required this.id,
    required this.bedtime,
    required this.wakeTime,
    required this.sleepRating,
    required this.caffeineCount,
    required this.limitedScreenTime,
    required this.physicalActivityMinutes,
    required this.createdAt,
  });

  /// Duration of sleep
  Duration get sleepDuration => wakeTime.difference(bedtime);

  /// Formatted sleep duration
  String get formattedDuration {
    final hours = sleepDuration.inHours;
    final minutes = sleepDuration.inMinutes % 60;
    return '${hours}h ${minutes}m';
  }

  /// Estimated deep sleep (roughly 20-25% of total sleep for good quality)
  Duration get estimatedDeepSleep {
    final factor = 0.15 + (sleepRating * 0.04); // 15%-31% based on quality
    return Duration(minutes: (sleepDuration.inMinutes * factor).round());
  }

  String get formattedDeepSleep {
    final d = estimatedDeepSleep;
    return '${d.inHours}h ${d.inMinutes % 60}m';
  }

  /// Quality label based on rating
  String get qualityLabel {
    const labels = ['Poor quality', 'Fair quality', 'Good quality', 'Great quality', 'Excellent quality'];
    return labels[sleepRating.clamp(0, 4)];
  }

  /// Sleep score (0-100) based on duration, rating, and habits
  double get sleepScore {
    // Ideal sleep: 7-9 hours
    final hours = sleepDuration.inMinutes / 60.0;
    double durationScore;
    if (hours >= 7 && hours <= 9) {
      durationScore = 40;
    } else if (hours >= 6 && hours < 7) {
      durationScore = 30;
    } else if (hours > 9 && hours <= 10) {
      durationScore = 35;
    } else {
      durationScore = 20;
    }

    double ratingScore = (sleepRating / 4.0) * 30;
    double habitScore = 0;
    if (limitedScreenTime) { habitScore += 15; }
    if (caffeineCount <= 1) {
      habitScore += 15;
    } else if (caffeineCount <= 2) {
      habitScore += 10;
    } else {
      habitScore += 5;
    }

    return (durationScore + ratingScore + habitScore).clamp(0, 100);
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'bedtime': bedtime.toIso8601String(),
    'wakeTime': wakeTime.toIso8601String(),
    'sleepRating': sleepRating,
    'caffeineCount': caffeineCount,
    'limitedScreenTime': limitedScreenTime,
    'physicalActivityMinutes': physicalActivityMinutes,
    'createdAt': createdAt.toIso8601String(),
  };

  factory SleepLogEntry.fromJson(Map<String, dynamic> json) => SleepLogEntry(
    id: json['id'],
    bedtime: DateTime.parse(json['bedtime']),
    wakeTime: DateTime.parse(json['wakeTime']),
    sleepRating: json['sleepRating'],
    caffeineCount: json['caffeineCount'],
    limitedScreenTime: json['limitedScreenTime'],
    physicalActivityMinutes: json['physicalActivityMinutes'],
    createdAt: DateTime.parse(json['createdAt']),
  );

  static String encodeList(List<SleepLogEntry> entries) =>
      jsonEncode(entries.map((e) => e.toJson()).toList());

  static List<SleepLogEntry> decodeList(String jsonStr) {
    final list = jsonDecode(jsonStr) as List;
    return list.map((e) => SleepLogEntry.fromJson(e)).toList();
  }
}
