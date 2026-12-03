enum InsightLevel { good, fair, poor }

class SleepInsight {
  final String title;
  final String value;
  final String advice;
  final InsightLevel level;

  const SleepInsight({
    required this.title,
    required this.value,
    required this.advice,
    required this.level,
  });
}

class Recommendation {
  final String title;
  final String detail;

  const Recommendation(this.title, this.detail);
}
