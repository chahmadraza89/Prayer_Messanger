import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:prayer_message/api/model/dwa_model.dart';

abstract class DwaApiService {
  final String baseUrl = 'http://10.0.2.2:3000';  // Android emulator
  http.Client get client => http.Client();

  Future<Dua> fetchDua() async {
    final response = await client.get(
      Uri.parse('$baseUrl/dua/random'),
    );
    if (response.statusCode == 200) {
      return Dua.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to load Dua: ${response.statusCode}');
    }
  }
}

class DwaApi extends DwaApiService {}
