import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/destination.dart';
import '../models/trip.dart';

class StorageService {
  static const String _recentDestinationsKey = 'recent_destinations';
  static const String _tripHistoryKey = 'trip_history';
  static const String _defaultRadiusKey = 'default_radius';
  static const String _vibrationEnabledKey = 'vibration_enabled';
  static const String _driftFilterEnabledKey = 'drift_filter_enabled';

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // ─── Destinations ───────────────────────────────────────────────────────
  Future<List<Destination>> getRecentDestinations() async {
    final String? data = _prefs.getString(_recentDestinationsKey);
    if (data == null) return [];

    final List<dynamic> jsonList = jsonDecode(data);
    return jsonList
        .map((json) => Destination.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<void> addRecentDestination(Destination destination) async {
    final destinations = await getRecentDestinations();

    // Remove duplicates by name
    destinations.removeWhere(
        (d) => d.name.toLowerCase() == destination.name.toLowerCase());

    // Add to front
    destinations.insert(0, destination);

    // Keep only last 10
    if (destinations.length > 10) {
      destinations.removeRange(10, destinations.length);
    }

    await _prefs.setString(
      _recentDestinationsKey,
      jsonEncode(destinations.map((d) => d.toJson()).toList()),
    );
  }

  // ─── Trip History ───────────────────────────────────────────────────────
  Future<List<Trip>> getTripHistory() async {
    final String? data = _prefs.getString(_tripHistoryKey);
    if (data == null) return [];

    final List<dynamic> jsonList = jsonDecode(data);
    return jsonList
        .map((json) => Trip.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<void> addTrip(Trip trip) async {
    final trips = await getTripHistory();
    trips.insert(0, trip);

    // Keep only last 50
    if (trips.length > 50) {
      trips.removeRange(50, trips.length);
    }

    await _prefs.setString(
      _tripHistoryKey,
      jsonEncode(trips.map((t) => t.toJson()).toList()),
    );
  }

  // ─── Settings ───────────────────────────────────────────────────────────
  double getDefaultRadius() {
    return _prefs.getDouble(_defaultRadiusKey) ?? 2.0;
  }

  Future<void> setDefaultRadius(double radius) async {
    await _prefs.setDouble(_defaultRadiusKey, radius);
  }

  bool getVibrationEnabled() {
    return _prefs.getBool(_vibrationEnabledKey) ?? true;
  }

  Future<void> setVibrationEnabled(bool enabled) async {
    await _prefs.setBool(_vibrationEnabledKey, enabled);
  }

  bool getDriftFilterEnabled() {
    return _prefs.getBool(_driftFilterEnabledKey) ?? true;
  }

  Future<void> setDriftFilterEnabled(bool enabled) async {
    await _prefs.setBool(_driftFilterEnabledKey, enabled);
  }
}
