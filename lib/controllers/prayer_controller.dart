import 'dart:developer';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:prayer_message/api/apis/api.dart';
import 'package:prayer_message/api/model/namaz_model.dart';
import 'package:prayer_message/firebase/service/prayer_history.dart';
import 'package:prayer_message/screen/user/notification/notification_service.dart';
import 'package:prayer_message/utils/constants.dart';
import 'package:prayer_message/utils/time_utils.dart';

class PrayerController extends GetxController {
  final _isLoading = true.obs;
  final _hasError = false.obs;
  final _errorMessage = ''.obs;
  final _prayerTimeResponse = Rxn<PrayerTimesResponse>();

  final _currentLocation = Rxn<Position>();
  final _currentCity = RxnString();
  final _isLocationLoading = true.obs;
  final _locationError = false.obs;
  final _locationErrorMessage = ''.obs;

  final _prayerCheckStates = <String, RxBool>{}.obs;

  final double defaultLatitude = 29.3956;
  final double defaultLongitude = 71.6836;
  final int method = 2;
  final String sect = 'h';

  final DataApi _dataApi = DataApi();
  final NotificationService _notificationService =
      Get.find<NotificationService>();

  bool get isLoading => _isLoading.value;
  bool get hasError => _hasError.value;
  String get errorMessage => _errorMessage.value;
  PrayerTimesResponse? get prayerTimeResponse => _prayerTimeResponse.value;
  Position? get currentLocation => _currentLocation.value;
  String? get currentCity => _currentCity.value;
  bool get isLocationLoading => _isLocationLoading.value;
  bool get locationError => _locationError.value;
  String get locationErrorMessage => _locationErrorMessage.value;
  Map<String, RxBool> get prayerCheckStates => _prayerCheckStates;

  @override
  void onInit() {
    super.onInit();
    getCurrentLocation();
    loadTodaysPrayerStates();
  }

  @override
  void onClose() {
    _prayerCheckStates.clear();
    super.onClose();
  }

  void initPrayerState(String name) {
    if (!_prayerCheckStates.containsKey(name)) {
      _prayerCheckStates[name] = false.obs;
      _loadPrayerStateFromDatabase(name);
    }
  }

  Future<void> _loadPrayerStateFromDatabase(String prayerName) async {
    try {
      bool completed = await PrayerHistoryService.isPrayerCompletedToday(
        prayerName,
      );
      _prayerCheckStates[prayerName]?.value = completed;
    } catch (e) {
      log('Error loading prayer state for $prayerName: $e');
      _prayerCheckStates[prayerName]?.value = false;
    }
  }

  Future<void> loadTodaysPrayerStates() async {
    try {
      final actualPrayers = ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];

      for (String prayerName in actualPrayers) {
        if (!_prayerCheckStates.containsKey(prayerName)) {
          _prayerCheckStates[prayerName] = false.obs;
        }
        bool recordExists = await PrayerHistoryService.isPrayerRecordExists(
          prayerName,
        );
        if (recordExists) {
          bool completed = await PrayerHistoryService.isPrayerCompletedToday(
            prayerName,
          );
          _prayerCheckStates[prayerName]?.value = completed;
        }
      }
    } catch (e) {
      log('Error loading today\'s prayer states: $e');
    }
  }

  void updatePrayerState(String prayerName, bool completed) {
    if (!_prayerCheckStates.containsKey(prayerName)) {
      _prayerCheckStates[prayerName] = false.obs;
    }
    _prayerCheckStates[prayerName]?.value = completed;
    log("Updated prayer state for $prayerName to $completed");
  }

  Future<void> savePrayerRecord(
    String prayerName,
    DateTime prayerTime,
    bool completed,
  ) async {
    try {
      await PrayerHistoryService.savePrayerRecord(
        prayerName: prayerName,
        prayerTime: prayerTime,
        completed: completed,
      );
      updatePrayerState(prayerName, completed);
      log("Saved prayer record for $prayerName with completed: $completed");
    } catch (e) {
      log('Error saving prayer record for $prayerName: $e');
    }
  }

  Future<void> handlePrayerStatus(
    String prayerName,
    DateTime prayerTime,
    bool isChecked,
  ) async {
    try {
      final now = DateTime.now();
      if (now.isAfter(prayerTime)) {
        await savePrayerRecord(prayerName, prayerTime, isChecked);
      }
    } catch (e) {
      log('Error handling prayer status for $prayerName: $e');
    }
  }

  Future<bool> isPrayerCompletedToday(String prayerName) async {
    try {
      return await PrayerHistoryService.isPrayerCompletedToday(prayerName);
    } catch (e) {
      log('Error checking if prayer completed today for $prayerName: $e');
      return false;
    }
  }

  Future<void> getCurrentLocation() async {
    _isLocationLoading.value = true;
    _locationError.value = false;
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _locationError.value = true;
        _locationErrorMessage.value = 'Location services are disabled.';
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _locationError.value = true;
          _locationErrorMessage.value = 'Location permissions are denied.';
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _locationError.value = true;
        _locationErrorMessage.value =
            'Location permissions are permanently denied.';
        return;
      }

      _currentLocation.value = await Geolocator.getCurrentPosition();
      await _updateCityName();
      await fetchPrayerTimes(
        _currentLocation.value!.latitude,
        _currentLocation.value!.longitude,
      );
    } catch (e) {
      _locationError.value = true;
      _locationErrorMessage.value = 'Error getting location: $e';
    } finally {
      _isLocationLoading.value = false;
    }
  }

  Future<void> _updateCityName() async {
    try {
      if (_currentLocation.value == null) return;
      List<Placemark> placemarks = await placemarkFromCoordinates(
        _currentLocation.value!.latitude,
        _currentLocation.value!.longitude,
      );
      final place = placemarks.first;
      _currentCity.value =
          place.locality ??
          place.subAdministrativeArea ??
          place.administrativeArea ??
          'Unknown';
    } catch (e) {
      _currentCity.value = 'Error: ${e.toString()}';
    }
  }

  Future<void> fetchPrayerTimes(double latitude, double longitude) async {
    _isLoading.value = true;
    _hasError.value = false;

    try {
      final response = await _dataApi.getPrayerTimes(
        latitude: latitude,
        longitude: longitude,
        method: method,
        sect: sect,
      );

      if (response != null) {
        _prayerTimeResponse.value = response;
        _isLoading.value = false;
        _hasError.value = false;

        final timings = response.data.timings;
        final prayerTimes = {
          'fajr': timings.fajr,
          'sunrise': timings.sunrise,
          'dhuhr': timings.dhuhr,
          'asr': timings.asr,
          'maghrib': timings.maghrib,
          'isha': timings.isha,
        };

        await autoMarkMissedPrayers(prayerTimes);
        await loadTodaysPrayerStates();
        await _schedulePrayerReminders(
          response.data.timings,
        ); // Schedule reminders
      } else {
        _hasError.value = true;
        _errorMessage.value =
            _dataApi.errorMessage ?? 'Failed to fetch prayer times';
        _isLoading.value = false;
      }
    } catch (e) {
      log('Error fetching prayer times: $e');
      _hasError.value = true;
      _errorMessage.value = 'Failed to load prayer times: ${e.toString()}';
      _isLoading.value = false;
    }
  }

  Future<void> autoMarkMissedPrayers(Map<String, String> prayerTimes) async {
    final now = DateTime.now();
    for (var entry in prayerTimes.entries) {
      final prayerName =
          AppConstants.prayerNameMap[entry.key] ?? entry.key;
      final prayerTimeStr = entry.value;
      final prayerTime = TimeUtils.convertToDateTime(prayerTimeStr);
      if (now.isAfter(prayerTime)) {
        final isCompleted = await isPrayerCompletedToday(prayerName);
        if (!isCompleted) {
          await savePrayerRecord(prayerName, prayerTime, false);
        }
      }
    }
  }

  Future<void> _schedulePrayerReminders(Timings timings) async {
    final prayerSchedule = [
      {'name': 'Fajr', 'time': timings.fajr},
      {'name': 'Sunrise', 'time': timings.sunrise},
      {'name': 'Dhuhr', 'time': timings.dhuhr},
      {'name': 'Asr', 'time': timings.asr},
      {'name': 'Maghrib', 'time': timings.maghrib},
      {'name': 'Isha', 'time': timings.isha},
    ];

    for (var prayer in prayerSchedule) {
      try {
        final prayerName = prayer['name'] as String;
        final timeStr = prayer['time'] as String;
        await _notificationService.schedulePrayerNotification(
          prayerName,
          timeStr,
        );
      } catch (error) {
        log("Error scheduling prayer reminder: $error");
      }
    }
  }
}

