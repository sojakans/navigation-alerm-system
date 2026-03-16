import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../models/destination.dart';
import '../models/trip.dart';
import '../services/location_service.dart';
import '../services/alarm_service.dart';
import '../services/storage_service.dart';
import '../services/directions_service.dart';
import '../models/directions.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../utils/geo_utils.dart';
import '../utils/constants.dart';

enum TrackingState { idle, tracking, approaching, arrived }

class LocationProvider extends ChangeNotifier {
  final LocationService _locationService = LocationService();
  final AlarmService _alarmService = AlarmService();
  final StorageService _storageService = StorageService();
  final DirectionsService _directionsService = DirectionsService();
  final GpsDriftFilter _driftFilter = GpsDriftFilter(
    requiredCount: AppDefaults.driftFilterCount,
  );

  // State
  TrackingState _trackingState = TrackingState.idle;
  Destination? _selectedPlace; // Currently picked, but no route yet
  Destination? _destination; // Route active
  Directions? _directions;
  Position? _currentPosition;
  double _distanceToDestination = 0;
  double _radiusKm = AppDefaults.defaultRadiusKm;
  StreamSubscription<Position>? _trackingSubscription;
  List<Destination> _recentDestinations = [];
  List<Trip> _tripHistory = [];

  // Getters
  TrackingState get trackingState => _trackingState;
  Destination? get selectedPlace => _selectedPlace;
  Destination? get destination => _destination;
  Directions? get directions => _directions;
  Position? get currentPosition => _currentPosition;
  double get distanceToDestination => _distanceToDestination;
  double get radiusKm => _radiusKm;
  bool get isTracking => _trackingState != TrackingState.idle;
  List<Destination> get recentDestinations => _recentDestinations;
  List<Trip> get tripHistory => _tripHistory;
  AlarmService get alarmService => _alarmService;

  Future<void> init() async {
    await _storageService.init();
    _radiusKm = _storageService.getDefaultRadius();
    _recentDestinations = await _storageService.getRecentDestinations();
    _tripHistory = await _storageService.getTripHistory();
    notifyListeners();
  }

  /// Request location permission.
  Future<bool> requestPermission() async {
    return await _locationService.requestPermission();
  }

  /// Get current position.
  Future<Position?> getCurrentPosition() async {
    _currentPosition = await _locationService.getCurrentPosition();
    notifyListeners();
    return _currentPosition;
  }

  /// Set the selected place (drops a pin, no route yet).
  void selectPlace(Destination dest) {
    _selectedPlace = dest;
    _destination = null;
    _directions = null;
    notifyListeners();
  }

  /// Fetch directions for the currently selected place, transitioning it to a destination.
  Future<void> fetchDirectionsForSelectedPlace() async {
    if (_selectedPlace == null || _currentPosition == null) return;
    
    _destination = _selectedPlace;
    _directions = null; // Clear previous directions
    notifyListeners();

    _directions = await _directionsService.getDirections(
      origin: LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
      destination: LatLng(_destination!.latitude, _destination!.longitude),
      apiKey: AppStrings.googleMapsApiKey,
    );
    notifyListeners();
  }

  void setRadius(double km) {
    _radiusKm = km;
    _storageService.setDefaultRadius(km);
    notifyListeners();
  }

  /// Start tracking toward destination.
  Future<void> startTracking(Destination dest) async {
    _destination = dest;
    _trackingState = TrackingState.tracking;
    _driftFilter.reset();
    notifyListeners();

    // Save to recent destinations
    await _storageService.addRecentDestination(dest);
    _recentDestinations = await _storageService.getRecentDestinations();

    // Save trip
    final trip = Trip(
      destinationName: dest.name,
      latitude: dest.latitude,
      longitude: dest.longitude,
      radiusKm: _radiusKm,
      startTime: DateTime.now(),
      status: TripStatus.active,
    );
    await _storageService.addTrip(trip);
    _tripHistory = await _storageService.getTripHistory();

    // Start GPS stream
    final stream = _locationService.startTracking();
    _trackingSubscription = stream.listen(_onPositionUpdate);

    notifyListeners();
  }

  void _onPositionUpdate(Position position) {
    _currentPosition = position;

    if (_destination == null) return;

    // Calculate distance
    _distanceToDestination = calculateDistance(
      position.latitude,
      position.longitude,
      _destination!.latitude,
      _destination!.longitude,
    );

    final double radiusMeters = _radiusKm * 1000;
    final bool isInside = _distanceToDestination <= radiusMeters;

    // Apply drift filter
    final bool confirmedInside = _driftFilter.update(isInside);

    if (confirmedInside && _trackingState != TrackingState.arrived) {
      _trackingState = TrackingState.arrived;
      _alarmService.triggerAlarm();
    } else if (isInside && _trackingState == TrackingState.tracking) {
      _trackingState = TrackingState.approaching;
    } else if (!isInside && _trackingState == TrackingState.approaching) {
      _trackingState = TrackingState.tracking;
    }

    notifyListeners();
  }

  /// Stop tracking and dismiss alarm.
  Future<void> stopTracking() async {
    _trackingSubscription?.cancel();
    _trackingSubscription = null;
    _locationService.stopTracking();
    await _alarmService.stopAlarm();
    _trackingState = TrackingState.idle;
    _directions = null;
    _destination = null;
    _selectedPlace = null;
    _driftFilter.reset();

    // Update trip history
    _tripHistory = await _storageService.getTripHistory();
    notifyListeners();
  }

  /// Dismiss alarm only (keep tracking if needed).
  Future<void> dismissAlarm() async {
    await _alarmService.stopAlarm();
    await stopTracking();
  }

  @override
  void dispose() {
    _trackingSubscription?.cancel();
    _locationService.dispose();
    _alarmService.dispose();
    super.dispose();
  }
}
