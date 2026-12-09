import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:rihl/features/shipments/models/shipment_details.dart';

/// Why submitting a shipment failed, so the screen can show a clear message.
enum ShipmentSubmitError {
  /// The server could not be reached (backend offline, no internet, timeout).
  connection,

  /// The server answered, but did not accept the shipment.
  server,
}

/// Thrown by [ShipmentApi.create]. The technical details stay in [details]
/// for logging and are never shown to the user.
class ShipmentSubmitException implements Exception {
  const ShipmentSubmitException(this.error, [this.details]);

  final ShipmentSubmitError error;
  final Object? details;

  @override
  String toString() => 'ShipmentSubmitException($error): $details';
}

class ShipmentApi {
  static const Duration _timeout = Duration(seconds: 10);

  /// Optional HTTP client. Tests set it to a `MockClient`; the app leaves it
  /// null and uses the default client.
  static http.Client? client;

  static String get baseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }

    return 'http://127.0.0.1:8000';
  }

  static Future<Map<String, dynamic>> create(
    ShipmentDetails details,
  ) async {
    final http.Response response;

    try {
      final post = client?.post ?? http.post;
      response = await post(
        Uri.parse('$baseUrl/shipments'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(details.toJson()),
      ).timeout(_timeout);
    } on http.ClientException catch (error) {
      // Backend not running or no connection (wraps SocketException).
      throw ShipmentSubmitException(ShipmentSubmitError.connection, error);
    } on TimeoutException catch (error) {
      throw ShipmentSubmitException(ShipmentSubmitError.connection, error);
    }

    if (response.statusCode != 201) {
      throw ShipmentSubmitException(
        ShipmentSubmitError.server,
        'Shipment creation failed (${response.statusCode}): ${response.body}',
      );
    }

    try {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      if (body['shipment_id'] == null) {
        throw const FormatException('Server did not return shipment ID');
      }
      return body;
    } on FormatException catch (error) {
      throw ShipmentSubmitException(ShipmentSubmitError.server, error);
    } on TypeError catch (error) {
      throw ShipmentSubmitException(ShipmentSubmitError.server, error);
    }
  }
}
