import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:rihl/features/trips/models/trip_details.dart';

class TripApi {
  static Future<void> publish(TripDetails details) async {
    final response = await http.post(
      Uri.parse('http://127.0.0.1:8000/trips'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(details.toJson()),
    );

    if (response.statusCode != 201) {
      throw Exception('Publish failed (${response.statusCode}): ${response.body}');
    }
  }
}