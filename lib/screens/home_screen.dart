import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../providers/location_provider.dart';
import '../models/destination.dart';
import '../utils/constants.dart';
import '../widgets/radius_slider.dart';
import '../widgets/status_indicator.dart';
import 'history_screen.dart';
import 'settings_screen.dart';
import 'alarm_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  GoogleMapController? _mapController;
  bool _isInit = false;
  bool _hasNavigatedToAlarm = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initLocation();
    });
  }

  Future<void> _initLocation() async {
    final provider = context.read<LocationProvider>();
    final hasPermission = await provider.requestPermission();
    if (hasPermission) {
      final pos = await provider.getCurrentPosition();
      if (pos != null && _mapController != null && mounted) {
        _mapController!.animateCamera(
          CameraUpdate.newLatLngZoom(
            LatLng(pos.latitude, pos.longitude),
            14,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onMapLongPress(LatLng pos) async {
    final provider = context.read<LocationProvider>();
    if (provider.isTracking) return;

    // We can reverse geocode here, or just use a placeholder name
    final name = 'Selected Location';
    final dest = Destination(
      name: name,
      latitude: pos.latitude,
      longitude: pos.longitude,
      radiusKm: provider.radiusKm, // default radius
    );
    provider.selectPlace(dest);
    
    // Animate to include both current location and destination
    if (provider.directions != null && _mapController != null) {
       _mapController!.animateCamera(
         CameraUpdate.newLatLngBounds(provider.directions!.bounds, 50.0)
       );
    } else {
       _mapController!.animateCamera(
         CameraUpdate.newLatLng(pos)
       );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LocationProvider>(
      builder: (context, provider, _) {
        // Build Sets for Map
        final Set<Marker> markers = {};
        final Set<Circle> circles = {};
        final Set<Polyline> polylines = {};

        if (provider.currentPosition != null) {
          markers.add(
            Marker(
              markerId: const MarkerId('current'),
              position: LatLng(
                provider.currentPosition!.latitude,
                provider.currentPosition!.longitude,
              ),
              icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
            ),
          );
        }

        if (provider.selectedPlace != null && provider.destination == null) {
          final dest = provider.selectedPlace!;
          markers.add(
            Marker(
              markerId: const MarkerId('selected_place'),
              position: LatLng(dest.latitude, dest.longitude),
              infoWindow: InfoWindow(title: dest.name),
              icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
            ),
          );
        }

        if (provider.destination != null) {
          final dest = provider.destination!;
          final pos = LatLng(dest.latitude, dest.longitude);
          markers.add(
            Marker(
              markerId: const MarkerId('destination'),
              position: pos,
              infoWindow: InfoWindow(title: dest.name),
              icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
            ),
          );

          circles.add(
            Circle(
              circleId: const CircleId('geofence'),
              center: pos,
              radius: provider.radiusKm * 1000,
              fillColor: provider.trackingState == TrackingState.approaching
                  ? AppColors.warning.withValues(alpha: 0.15)
                  : AppColors.geofenceFill,
              strokeColor: provider.trackingState == TrackingState.approaching
                  ? AppColors.warning.withValues(alpha: 0.6)
                  : AppColors.geofenceBorder,
              strokeWidth: 2,
            ),
          );
        }

        if (provider.directions != null) {
          polylines.add(
            Polyline(
              polylineId: const PolylineId('route'),
              color: AppColors.primary,
              width: 5,
              points: provider.directions!.polylinePoints,
            ),
          );
        }
        
        // Navigate to alarm screen when arrived
        if (provider.trackingState == TrackingState.arrived &&
            !_hasNavigatedToAlarm) {
          _hasNavigatedToAlarm = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AlarmScreen()),
            ).then((_) {
              _hasNavigatedToAlarm = false; // Reset if popped
            });
          });
        }

        return Scaffold(
          backgroundColor: AppColors.bgDark,
          body: Stack(
            children: [
              // 1. Map Layer
              GoogleMap(
                initialCameraPosition: const CameraPosition(
                  target: LatLng(7.8731, 80.7718), // Default to Sri Lanka center
                  zoom: 7,
                ),
                myLocationEnabled: true,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                compassEnabled: false,
                mapToolbarEnabled: false,
                onMapCreated: (controller) {
                  _mapController = controller;
                  // ignore: deprecated_member_use
                  _mapController?.setMapStyle(_darkMapStyle);
                  if (!_isInit) {
                    _isInit = true;
                    _initLocation();
                  }
                },
                onLongPress: _onMapLongPress,
                markers: markers,
                circles: circles,
                polylines: polylines,
              ),

              // 2. Top Bar (Search & Header)
              _buildTopBar(provider),

              // 3. Bottom Panel (Controls & Status)
              _buildBottomPanel(provider),
            ],
          ),
          floatingActionButton: provider.selectedPlace == null && provider.destination == null ? FloatingActionButton(
            backgroundColor: AppColors.bgCard,
            child: const Icon(Icons.my_location_rounded, color: AppColors.primary),
            onPressed: () async {
               final pos = await provider.getCurrentPosition();
               if (pos != null && _mapController != null) {
                 _mapController!.animateCamera(
                   CameraUpdate.newLatLngZoom(
                     LatLng(pos.latitude, pos.longitude),
                     15,
                   ),
                 );
               }
            },
          ) : null,
          floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        );
      },
    );
  }

  Widget _buildTopBar(LocationProvider provider) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: EdgeInsets.fromLTRB(
          16,
          MediaQuery.of(context).padding.top + 16,
          16,
          24,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.bgDark.withValues(alpha: 0.9),
              AppColors.bgDark.withValues(alpha: 0.0),
            ],
          ),
        ),
        child: Row(
          children: [
            // Logo / App Icon
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(Icons.nights_stay_rounded, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 14),
            
            // Search or Title
            Expanded(
              child: GestureDetector(
                onTap: () {
                  // Focus search or open full search sheet
                },
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.bgCardLight),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.search_rounded, color: AppColors.textMuted, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        provider.destination?.name ?? provider.selectedPlace?.name ?? 'Tap map or search to choose place',
                        style: TextStyle(
                          color: (provider.destination != null || provider.selectedPlace != null) ? AppColors.textPrimary : AppColors.textMuted,
                          fontSize: 14,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            
            const SizedBox(width: 12),
            // Settings Button
            _buildIconButton(Icons.settings_rounded, () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildIconButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.bgCardLight, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Icon(icon, color: AppColors.textSecondary, size: 20),
      ),
    );
  }

  Widget _buildBottomPanel(LocationProvider provider) {
    if (provider.selectedPlace == null && provider.destination == null) return const SizedBox.shrink();

    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).padding.bottom + 20),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 20,
              offset: const Offset(0, -8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // STEP 1: Place Selected but NO Route Yet
            if (provider.selectedPlace != null && provider.destination == null) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                   Expanded(
                     child: Text(
                       provider.selectedPlace!.name,
                       style: const TextStyle(
                         color: AppColors.textPrimary,
                         fontSize: 18,
                         fontWeight: FontWeight.bold,
                       ),
                       maxLines: 2,
                       overflow: TextOverflow.ellipsis,
                     ),
                   ),
                   _buildIconButton(Icons.close_rounded, () {
                      provider.selectPlace(Destination(name: '', latitude: 0, longitude: 0));
                      provider.stopTracking(); 
                   }),
                ],
              ),
              const SizedBox(height: 20),
              _buildDirectionsButton(provider),
            ],

            // STEP 2: Route shown and ready for tracking
            if (provider.destination != null) ...[
              // Destination Info & Distance
              if (provider.directions != null)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          provider.directions!.totalDuration,
                          style: const TextStyle(
                            color: AppColors.success,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          provider.directions!.totalDistance,
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    _buildIconButton(Icons.close_rounded, () {
                      provider.stopTracking(); // also clears dest and selectedPlace
                    }),
                  ],
                ),
              
              const SizedBox(height: 16),
              
              // Status and Radius
              if (provider.isTracking) ...[
                StatusIndicator(state: provider.trackingState),
                const SizedBox(height: 16),
                _buildStopButton(provider),
              ] else ...[
                RadiusSlider(
                  value: provider.radiusKm,
                  onChanged: provider.setRadius,
                ),
                const SizedBox(height: 16),
                _buildStartButton(provider),
              ],
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildDirectionsButton(LocationProvider provider) {
    return GestureDetector(
      onTap: () async {
        await provider.fetchDirectionsForSelectedPlace();
      },
      child: Container(
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.4),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.directions_rounded, color: Colors.white, size: 22),
            SizedBox(width: 10),
            Text(
              'Directions',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStartButton(LocationProvider provider) {
    return GestureDetector(
      onTap: () {
        if (provider.destination != null) {
          provider.startTracking(provider.destination!);
        }
      },
      child: Container(
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.4),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.navigation_rounded, color: Colors.white, size: 22),
            SizedBox(width: 10),
            Text(
              AppStrings.startTracking,
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStopButton(LocationProvider provider) {
    return GestureDetector(
      onTap: () async {
        await provider.stopTracking();
      },
      child: Container(
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          gradient: AppColors.dangerGradient,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: AppColors.danger.withValues(alpha: 0.3),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.stop_rounded, color: Colors.white, size: 22),
            SizedBox(width: 10),
            Text(
              AppStrings.stopTracking,
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Dark map style
  static const String _darkMapStyle = '''[
    {"elementType": "geometry", "stylers": [{"color": "#1d2c4d"}]},
    {"elementType": "labels.text.fill", "stylers": [{"color": "#8ec3b9"}]},
    {"elementType": "labels.text.stroke", "stylers": [{"color": "#1a3646"}]},
    {"featureType": "administrative.country", "elementType": "geometry.stroke", "stylers": [{"color": "#4b6878"}]},
    {"featureType": "land_parcel", "elementType": "labels.text.fill", "stylers": [{"color": "#64779e"}]},
    {"featureType": "poi", "elementType": "geometry", "stylers": [{"color": "#283d6a"}]},
    {"featureType": "poi", "elementType": "labels.text.fill", "stylers": [{"color": "#6f9ba5"}]},
    {"featureType": "poi.park", "elementType": "geometry.fill", "stylers": [{"color": "#023e58"}]},
    {"featureType": "road", "elementType": "geometry", "stylers": [{"color": "#304a7d"}]},
    {"featureType": "road", "elementType": "labels.text.fill", "stylers": [{"color": "#98a5be"}]},
    {"featureType": "road.highway", "elementType": "geometry", "stylers": [{"color": "#2c6675"}]},
    {"featureType": "transit", "elementType": "labels.text.fill", "stylers": [{"color": "#98a5be"}]},
    {"featureType": "water", "elementType": "geometry", "stylers": [{"color": "#0e1626"}]},
    {"featureType": "water", "elementType": "labels.text.fill", "stylers": [{"color": "#4e6d70"}]}
  ]''';
}
