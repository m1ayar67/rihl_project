
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:rihl/features/shipments/models/shipment_details.dart';

class ShipmentApi {
  static Future<Map<String, dynamic>> create(
    ShipmentDetails details,
  ) async {
    final response = await http.post(
      Uri.parse('http://127.0.0.1:8000/shipments'),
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
