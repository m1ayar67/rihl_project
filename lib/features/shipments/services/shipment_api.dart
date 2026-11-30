import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:rihl/features/shipments/models/shipment_details.dart';

class ShipmentApi {
  static String get baseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }

    return 'http://127.0.0.1:8000';
  }

  static Future<Map<String, dynamic>> create(
    ShipmentDetails details,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/shipments'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode(details.toJson()),
    );

    if (response.statusCode != 201) {
      throw Exception(
        'Shipment creation failed '
        '(${response.statusCode}): ${response.body}',
      );
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }
}