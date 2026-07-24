import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:prayer_message/firebase/model/prayer_history.dart';
import 'package:intl/intl.dart';
import 'package:prayer_message/utils/constants.dart';
import 'package:prayer_message/utils/time_utils.dart';

class PrayerHistoryService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get the current user's UID
  static String get _currentUserId => _auth.currentUser!.uid;

  // Reference to the user's prayer history subcollection
  static CollectionReference<PrayerHistoryModel> _getPrayerHistoryCollection() {
    return _firestore
        .collection('users')
        .doc(_currentUserId)
        .collection('prayerHistory')
        .withConverter<PrayerHistoryModel>(
          fromFirestore:
              (snapshot, _) => PrayerHistoryModel.fromJson(snapshot.data()!),
          toFirestore: (model, _) => model.toJson(),
        );
  }

  // Initialize Firestore (no setup needed beyond Firebase initialization)
  static Future<void> init() async {
    try {
      // Ensure Firebase is initialized (handled in main.dart)
      log("Firestore initialized successfully");
    } catch (e) {
      log("Error initializing Firestore: $e");
      rethrow;
    }
  }

  // Save or update a prayer record
  static Future<void> savePrayerRecord({
    required String prayerName,
    required DateTime prayerTime,
    required bool completed,
  }) async {
    final standardizedPrayerName =
        AppConstants.prayerNameMap[prayerName.toLowerCase()] ??
        prayerName; // Standardize name
    try {
      final collection = _getPrayerHistoryCollection();
      final record = PrayerHistoryModel.fromPrayer(
        prayerName: standardizedPrayerName, // Use standardized name
        prayerTime: prayerTime,
        completed: completed,
      );
      final key =
          "${standardizedPrayerName}_${record.date}"; // Use standardized name in key

      await _firestore.runTransaction((transaction) async {
        final docRef = collection.doc(key);
        final docSnapshot = await transaction.get(docRef);

        if (docSnapshot.exists) {
          // If record exists, only update if the new record is more recent
          final existingRecord = docSnapshot.data();
          if (existingRecord != null &&
              record.recordedTime.isAfter(existingRecord.recordedTime)) {
            transaction.set(docRef, record);
          }
        } else {
          // If no record exists, create new one
          transaction.set(docRef, record);
        }
      });

      log("Saved/Updated record: $key -> $record");
    } catch (e) {
      log("Error saving prayer record: $e");
      rethrow;
    }
  }

  // Handle prayer status when time passes
  static Future<void> handlePrayerStatus({
    required String prayerName,
    required DateTime prayerTime,
    required bool isChecked,
  }) async {
    // Standardize name
    try {
      final now = DateTime.now();
      if (now.isAfter(prayerTime)) {
        await savePrayerRecord(
          // saveRecord internally standardizes again, but this is fine
          prayerName: prayerName,
          prayerTime: prayerTime,
          completed: isChecked,
        );
      }
    } catch (e) {
      log("Error handling prayer status: $e");
      rethrow;
    }
  }

  // Get history for a specific date
  static Future<List<PrayerHistoryModel>> getHistoryForDate(DateTime date) {
    final collection = _getPrayerHistoryCollection();
    final dateStr =
        "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
    return collection
        .where('date', isEqualTo: dateStr)
        .get()
        .then((snapshot) => snapshot.docs.map((doc) => doc.data()).toList())
        .catchError((e) {
          log("Error fetching history for $dateStr: $e");
          return <PrayerHistoryModel>[];
        });
  }

  // Get the most recent prayers for a date
  static Future<Map<String, PrayerHistoryModel>> getMostRecentPrayersForDate(
    DateTime date,
  ) async {
    try {
      final allPrayers = await getHistoryForDate(date);
      Map<String, PrayerHistoryModel> mostRecent = {};
      for (var prayer in allPrayers) {
        mostRecent[prayer.prayerName] =
            prayer; // Overwrites with the latest due to unique key
      }
      return mostRecent;
    } catch (e) {
      log("Error getting most recent prayers for date: $e");
      return {};
    }
  }

  // Check if a prayer is completed today
  static Future<bool> isPrayerCompletedToday(String prayerName) async {
    try {
      final standardizedPrayerName =
          AppConstants.prayerNameMap[prayerName.toLowerCase()] ??
          prayerName; // Standardize name
      final today = DateTime.now();
      final dateStr =
          "${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}";
      final collection = _getPrayerHistoryCollection();
      final querySnapshot =
          await collection
              .where(
                'prayerName',
                isEqualTo: standardizedPrayerName,
              ) // Query with standardized name
              .where('date', isEqualTo: dateStr)
              .get();

      if (querySnapshot.docs.isEmpty) return false;

      // Return the most recent record's completion status
      final records = querySnapshot.docs.map((doc) => doc.data()).toList();
      records.sort((a, b) => b.recordedTime.compareTo(a.recordedTime));
      return records.first.completed;
    } catch (e) {
      log("Error checking if prayer completed today: $e");
      return false;
    }
  }

  // Check if a prayer record exists for today
  static Future<bool> isPrayerRecordExists(String prayerName) async {
    try {
      final standardizedPrayerName =
          AppConstants.prayerNameMap[prayerName.toLowerCase()] ??
          prayerName; // Standardize name
      final today = DateTime.now();
      final dateStr =
          "${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}";
      final collection = _getPrayerHistoryCollection();
      final querySnapshot =
          await collection
              .where(
                'prayerName',
                isEqualTo: standardizedPrayerName,
              ) // Query with standardized name
              .where('date', isEqualTo: dateStr)
              .get();

      return querySnapshot.docs.isNotEmpty;
    } catch (e) {
      log("Error checking if prayer record exists: $e");
      return false;
    }
  }

  // Get all prayer records for today
  static Future<List<PrayerHistoryModel>> getTodaysPrayerRecords() async {
    try {
      final today = DateTime.now();
      return await getHistoryForDate(today);
    } catch (e) {
      log("Error getting today's prayer records: $e");
      return [];
    }
  }

  // Get prayer statistics for a date range
  static Future<Map<String, int>> getPrayerStatistics({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      Map<String, int> stats = {
        'Fajr': 0,
        'Sunrise': 0,
        'Dhuhr': 0,
        'Asr': 0,
        'Maghrib': 0,
        'Isha': 0,
      };

      final collection = _getPrayerHistoryCollection();
      final startDateStr =
          "${startDate.year}-${startDate.month.toString().padLeft(2, '0')}-${startDate.day.toString().padLeft(2, '0')}";
      final endDateStr =
          "${endDate.year}-${endDate.month.toString().padLeft(2, '0')}-${endDate.day.toString().padLeft(2, '0')}";

      final querySnapshot =
          await collection
              .where('date', isGreaterThanOrEqualTo: startDateStr)
              .where('date', isLessThanOrEqualTo: endDateStr)
              .where('completed', isEqualTo: true)
              .get();

      for (var doc in querySnapshot.docs) {
        final prayer = doc.data();
        if (stats.containsKey(prayer.prayerName)) {
          stats[prayer.prayerName] =
              stats[prayer.prayerName]! + 1; // Stats map uses capitalized names
        }
      }

      return stats;
    } catch (e) {
      log("Error getting prayer statistics: $e");
      return {};
    }
  }

  // Delete a prayer record
  static Future<void> deletePrayerRecord({
    required String prayerName,
    required DateTime date,
  }) async {
    final standardizedPrayerName =
        AppConstants.prayerNameMap[prayerName.toLowerCase()] ??
        prayerName; // Standardize name
    try {
      final dateStr =
          "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
      final key =
          "${standardizedPrayerName}_$dateStr"; // Use standardized name in key
      final collection = _getPrayerHistoryCollection();
      await collection.doc(key).delete();
      log("Deleted prayer record: $key");
    } catch (e) {
      log("Error deleting prayer record: $e");
      rethrow;
    }
  }

  // Clear all prayer history for the current user
  static Future<void> clearAllHistory() async {
    try {
      final collection = _getPrayerHistoryCollection();
      final querySnapshot = await collection.get();

      for (var doc in querySnapshot.docs) {
        await doc.reference.delete();
      }

      log("Cleared all prayer history for user: $_currentUserId");
    } catch (e) {
      log("Error clearing prayer history: $e");
      rethrow;
    }
  }

  // Fixed: Made this method static and added convertToDateTime implementation
  static Future<void> autoMarkMissedPrayers(Map<String, String> prayerTimes) async {
    final now = DateTime.now();
    for (var entry in prayerTimes.entries) {
      final prayerName =
          AppConstants.prayerNameMap[entry.key] ?? entry.key; // Uses capitalized name
      final prayerTimeStr = entry.value;
      final prayerTime = TimeUtils.convertToDateTime(prayerTimeStr);

      if (now.isAfter(prayerTime)) {
        // If prayer time has passed
        final bool alreadyCompleted =
            await isPrayerCompletedToday(prayerName);

        if (!alreadyCompleted) {
          // If not marked as 'completed: true' by any previous action (user or auto),
          // then proceed to save it as 'completed: false'.
          // PrayerHistoryService.savePrayerRecord will handle creating or updating
          // the single record for this prayer-date combination.
          await savePrayerRecord(
            prayerName: prayerName,
            prayerTime: prayerTime,
            completed: false,
          );
          log(
            "AutoMark: Called savePrayerRecord for $prayerName as missed (completed: false). User had not marked it complete.",
          );
        } else {
          log(
            "AutoMark: Skipped $prayerName as it was already marked completed by the user.",
          );
        }
      }
    }
  }

  // --- Methods for Admin Use ---

  static CollectionReference<PrayerHistoryModel>
  _getPrayerHistoryCollectionForUser(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('prayerHistory')
        .withConverter<PrayerHistoryModel>(
          fromFirestore:
              (snapshot, _) => PrayerHistoryModel.fromJson(snapshot.data()!),
          toFirestore: (model, _) => model.toJson(),
        );
  }

  static Future<List<PrayerHistoryModel>> getHistoryForUserAndDate(
    String userId,
    DateTime date,
  ) {
    final collection = _getPrayerHistoryCollectionForUser(userId);
    final dateStr =
        "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
    return collection
        .where('date', isEqualTo: dateStr)
        .get()
        .then((snapshot) => snapshot.docs.map((doc) => doc.data()).toList())
        .catchError((e) {
          log("Error fetching history for user $userId on $dateStr: $e");
          return <PrayerHistoryModel>[];
        });
  }

  static Future<Map<String, PrayerHistoryModel>>
  getMostRecentPrayersForUserAndDate(String userId, DateTime date) async {
    try {
      final allPrayers = await getHistoryForUserAndDate(userId, date);
      Map<String, PrayerHistoryModel> mostRecent = {};
      for (var prayer in allPrayers) {
        mostRecent[prayer.prayerName] = prayer;
      }
      return mostRecent;
    } catch (e) {
      log(
        "Error getting most recent prayers for user $userId on date $date: $e",
      );
      return {};
    }
  }

  static Future<Map<String, int>> getPrayerStatisticsForUser({
    required String userId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      Map<String, int> stats = {
        'Fajr': 0,
        'Sunrise': 0,
        'Dhuhr': 0,
        'Asr': 0,
        'Maghrib': 0,
        'Isha': 0,
      };
      final collection = _getPrayerHistoryCollectionForUser(userId);
      final startDateStr =
          "${startDate.year}-${startDate.month.toString().padLeft(2, '0')}-${startDate.day.toString().padLeft(2, '0')}";
      final endDateStr =
          "${endDate.year}-${endDate.month.toString().padLeft(2, '0')}-${endDate.day.toString().padLeft(2, '0')}";

      final querySnapshot =
          await collection
              .where('date', isGreaterThanOrEqualTo: startDateStr)
              .where('date', isLessThanOrEqualTo: endDateStr)
              .where('completed', isEqualTo: true)
              .get();

      for (var doc in querySnapshot.docs) {
        final prayer = doc.data();
        if (stats.containsKey(prayer.prayerName)) {
          stats[prayer.prayerName] = stats[prayer.prayerName]! + 1;
        }
      }
      return stats;
    } catch (e) {
      log("Error getting prayer statistics for user $userId: $e");
      return {};
    }
  }

  static Future<bool> getDuaReadStatusForUser(
    String userId,
    DateTime date,
  ) async {
    final dateStr = DateFormat('yyyy-MM-dd').format(date);
    final docSnapshot =
        await _firestore
            .collection("Dua")
            .doc(userId)
            .collection("dua_history")
            .doc(dateStr)
            .get();
    if (docSnapshot.exists) {
      return docSnapshot.data()?['read'] == true;
    }
    return false;
  }
}