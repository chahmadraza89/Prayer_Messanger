import 'package:get/get.dart';
import 'package:prayer_message/firebase/model/prayer_history.dart';
import 'package:prayer_message/firebase/service/prayer_history.dart';

class PrayerHistoryController extends GetxController {
  final _history = <PrayerHistoryModel>[].obs;
  final _isLoading = false.obs;
  final _errorMessage = RxnString();
  final _selectedDayPrayers = <PrayerHistoryModel>[].obs;

  List<PrayerHistoryModel> get history => _history;
  bool get isLoading => _isLoading.value;
  String? get errorMessage => _errorMessage.value;
  List<PrayerHistoryModel> get selectedDayPrayers => _selectedDayPrayers;

  @override
  void onInit() {
    super.onInit();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    await _refreshHistory(DateTime.now());
  }

  Future<void> _refreshHistory(DateTime date) async {
    try {
      _isLoading.value = true;
      _history.value = await PrayerHistoryService.getHistoryForDate(date);
      _errorMessage.value = null;
    } catch (e) {
      _errorMessage.value = 'Error loading history: $e';
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> savePrayerRecord({
    required String prayerName,
    required DateTime prayerTime,
    required bool completed,
  }) async {
    try {
      _isLoading.value = true;
      await PrayerHistoryService.savePrayerRecord(
        prayerName: prayerName,
        prayerTime: prayerTime,
        completed: completed,
      );
      await _refreshHistory(DateTime.now()); // Refresh with current date
    } catch (e) {
      _errorMessage.value = 'Error saving record: $e';
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> handlePrayerStatus({
    required String prayerName,
    required DateTime prayerTime,
    required bool isChecked,
  }) async {
    await savePrayerRecord(
      prayerName: prayerName,
      prayerTime: prayerTime,
      completed: isChecked,
    );
  }

  Future<Map<String, PrayerHistoryModel>> getMostRecentPrayersForDate(DateTime date) async {
    try {
      return await PrayerHistoryService.getMostRecentPrayersForDate(date);
    } catch (e) {
      _errorMessage.value = 'Error fetching recent prayers: $e';
      return {};
    }
  }

  Future<bool> isPrayerCompletedToday(String prayerName) async {
    try {
      return await PrayerHistoryService.isPrayerCompletedToday(prayerName);
    } catch (e) {
      _errorMessage.value = 'Error checking completion: $e';
      return false;
    }
  }

  void updateSelectedDayPrayers(List<PrayerHistoryModel> prayers) {
    _selectedDayPrayers.value = prayers;
  }

  Future<List<PrayerHistoryModel>> getHistoryForDate(DateTime day) async {
    try {
      _isLoading.value = true;
      _errorMessage.value = null;
      List<PrayerHistoryModel> prayers = await PrayerHistoryService.getHistoryForDate(day);
      // Optionally, you might want to update _selectedDayPrayers here as well,
      // or let the UI call updateSelectedDayPrayers after getting the result.
      // For now, just returning the fetched list.
      return prayers;
    } catch (e) {
      _errorMessage.value = 'Error fetching history for $day: $e';
      return []; // Return an empty list in case of error
    } finally {
      _isLoading.value = false;
    }
  }

  // Add this getter to provide prayer times for the selected day
  dynamic get selectedDayPrayerTimes {
    // You should replace this with your actual logic to get timings for the selected day
    // For now, return null or a mock object
    // Example: return PrayerTimes for the selected day if you have it
    return null;
  }
} 