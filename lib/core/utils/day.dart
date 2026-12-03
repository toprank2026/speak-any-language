/// Calendar-day helpers (local dates, DST-safe).
abstract final class Day {
  static int index(DateTime d) => DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;

  static int get today => index(DateTime.now());

  static String key(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static String get todayKey => key(DateTime.now());

  static String keyDaysAgo(int n) => key(DateTime.now().subtract(Duration(days: n)));
}
