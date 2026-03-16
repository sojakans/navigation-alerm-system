import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import '../models/directions.dart';

class DirectionsService {
  static const String _baseUrl =
      'https://maps.googleapis.com/maps/api/directions/json?';

  /// Fetch directions from origin to destination.
  Future<Directions?> getDirections({
    required LatLng origin,
    required LatLng destination,
    required String apiKey,
  }) async {
    try {
      final queryParams = {
        'origin': '${origin.latitude},${origin.longitude}',
        'destination': '${destination.latitude},${destination.longitude}',
        'key': apiKey,
        // Optional: specify the mode of transit (e.g., transit, driving)
        // 'mode': 'transit', 
      };

      final uri = Uri.parse(_baseUrl).replace(queryParameters: queryParams);
      debugPrint('Fetching directions...');

      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);

        if (data['status'] == 'OK') {
          return Directions.fromMap(data);
        } else {
          debugPrint('Directions API Error: \${data["status"]}');
        }
      }
    } catch (e) {
      debugPrint('Error getting directions: \$e');
    }
    return null;
  }
}
