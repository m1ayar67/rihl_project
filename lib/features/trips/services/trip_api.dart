import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:rihl/features/trips/models/trip_details.dart';

/// Why publishing a trip failed, so the screen can show a clear message.
enum TripPublishError {
  /// The server could not be reached (backend offline, no internet, timeout).
  connection,

  /// The server answered, but did not accept the trip.
  server,
}

/// Thrown by [TripApi.publish]. The technical details stay in [details]
/// for logging and are never shown to the user.
class TripPublishException implements Exception {
  const TripPublishException(this.error, [this.details]);

  final TripPublishError error;
  final Object? details;

  @override
  String toString() => 'TripPublishException($error): $details';
}

class TripApi {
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

  static Future<void> publish(TripDetails details) async {
    final http.Response response;

    try {
      final post = client?.post ?? http.post;
      response = await post(
        Uri.parse('$baseUrl/trips'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(details.toJson()),
      ).timeout(_timeout);
    } on http.ClientException catch (error) {
      // Backend not running or no connection (wraps SocketException).
      throw TripPublishException(TripPublishError.connection, error);
    } on TimeoutException catch (error) {
      throw TripPublishException(TripPublishError.connection, error);
    }

    if (response.statusCode != 201) {
      throw TripPublishException(
        TripPublishError.server,
        'Publish failed (${response.statusCode}): ${response.body}',
      );
    }
  }
}
