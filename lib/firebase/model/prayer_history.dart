// lib/data/prayer_history.dart
class PrayerHistoryModel {
  final String prayerName;
  final DateTime prayerTime;
  final DateTime recordedTime;
  final bool completed;
  final String date;

  PrayerHistoryModel({
    required this.prayerName,
    required this.prayerTime,
    required this.recordedTime,
    required this.completed,
    required this.date,
  });

  factory PrayerHistoryModel.fromPrayer({
    required String prayerName,
    required DateTime prayerTime,
    required bool completed,
  }) {
    final now = DateTime.now();
    final date = "${prayerTime.year}-${prayerTime.month.toString().padLeft(2, '0')}-${prayerTime.day.toString().padLeft(2, '0')}";
    return PrayerHistoryModel(
      prayerName: prayerName,
      prayerTime: prayerTime,
      recordedTime: now,
      completed: completed,
      date: date,
    );
  }

  // Convert to JSON for Firestore
  Map<String, dynamic> toJson() => {
    'prayerName': prayerName,
    'prayerTime': prayerTime.toIso8601String(),
    'recordedTime': recordedTime.toIso8601String(),
    'completed': completed,
    'date': date,
  };

  // Create from Firestore snapshot
  factory PrayerHistoryModel.fromJson(Map<String, dynamic> json) {
    return PrayerHistoryModel(
      prayerName: json['prayerName'] as String,
      prayerTime: DateTime.parse(json['prayerTime'] as String),
      recordedTime: DateTime.parse(json['recordedTime'] as String),
      completed: json['completed'] as bool,
      date: json['date'] as String,
    );
  }
}