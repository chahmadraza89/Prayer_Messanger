import 'dart:convert';
import 'package:http/http.dart';
import 'package:http/http.dart' as http;
import 'package:prayer_message/api/model/namaz_model.dart';
import 'package:prayer_message/utils/constants.dart';

abstract class Api {
  String get baseUrl => AppConstants.aladhanBaseUrl;
  String get endPoint => "";
  String get apiKey => "";
  
  Future<dynamic> fetchResponse({
    required double latitude, 
    required double longitude,    
    int method = 2, 
    String sect = 'h',
    DateTime? date, // Made optional with default to today
  }) async {
    // Use provided date or default to today
    final targetDate = date ?? DateTime.now();
    final timestamp = targetDate.millisecondsSinceEpoch ~/ 1000;
    
    final url = '$baseUrl/timings/$timestamp?latitude=$latitude&longitude=$longitude&method=$method&sect=$sect';
    
    try {
      Response response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to load data: HTTP ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load data: $e');
    }
  }
}

class DataApi extends Api {
  bool isLoading = false;
  bool hasError = false;
  String? errorMessage;
  
  // Method that matches what PrayerController expects
  Future<PrayerTimesResponse?> getPrayerTimes({
    required double latitude,
    required double longitude,
    int method = 2,
    String sect = 'h',
    DateTime? date,
  }) async {
    return await fetchData(
      latitude: latitude,
      longitude: longitude,
      method: method,
      sect: sect,
      date: date ?? DateTime.now(),
    );
  }
  
  Future<PrayerTimesResponse?> fetchData({
    required double latitude,
    required double longitude,
    int method = 2,
    String sect = 'h',
    required DateTime date,
  }) async {
    isLoading = true;
    hasError = false;
    errorMessage = null;
    
    try {
      final data = await fetchResponse(
        latitude: latitude,
        longitude: longitude,
        method: method,
        sect: sect,
        date: date, // Now properly passing the date
      );
      
      isLoading = false;
      
      if (data != null) {
        return PrayerTimesResponse.fromJson(data);
      } else {
        hasError = true;
        errorMessage = 'No data received';
        return null; // Return null instead of throwing
      }
    } catch (e) {
      isLoading = false;
      hasError = true;
      errorMessage = e.toString();
      return null; // Return null instead of throwing, let caller handle
    }
  }
}