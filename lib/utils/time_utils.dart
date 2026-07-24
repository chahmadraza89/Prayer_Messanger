import 'package:prayer_message/api/model/namaz_model.dart';

class TimeUtils {
  /// Converts a "HH:mm" time string into a [DateTime] for today.
  static DateTime convertToDateTime(String timeStr, [DateTime? targetDate]) {
    final baseDate = targetDate ?? DateTime.now();
    try {
      final parts = timeStr.split(':');
      if (parts.length < 2) return baseDate;
      final hour = int.parse(parts[0].trim());
      final minute = int.parse(parts[1].trim().split(' ')[0]);
      return DateTime(
        baseDate.year,
        baseDate.month,
        baseDate.day,
        hour,
        minute,
      );
    } catch (_) {
      return baseDate;
    }
  }

  /// Determines the current prayer based on [Timings].
  static String getCurrentPrayer(Timings timings) {
    final now = DateTime.now();
    final fajrTime = convertToDateTime(timings.fajr);
    final sunriseTime = convertToDateTime(timings.sunrise);
    final dhuhrTime = convertToDateTime(timings.dhuhr);
    final asrTime = convertToDateTime(timings.asr);
    final maghribTime = convertToDateTime(timings.maghrib);
    final ishaTime = convertToDateTime(timings.isha);

    if (now.isBefore(fajrTime)) return "Isha";
    if (now.isBefore(sunriseTime)) return "Fajr";
    if (now.isBefore(dhuhrTime)) return "Sunrise";
    if (now.isBefore(asrTime)) return "Dhuhr";
    if (now.isBefore(maghribTime)) return "Asr";
    if (now.isBefore(ishaTime)) return "Maghrib";
    return "Isha";
  }

  /// Formats a [DateTime] into a standard "YYYY-MM-DD" string.
  static String formatDate(DateTime date) {
    final monthStr = date.month.toString().padLeft(2, '0');
    final dayStr = date.day.toString().padLeft(2, '0');
    return '${date.year}-$monthStr-$dayStr';
  }
}
