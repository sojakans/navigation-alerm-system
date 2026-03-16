import 'package:flutter/material.dart';

// ─── App Colors ─────────────────────────────────────────────────────────────
class AppColors {
  // Primary palette
  static const Color primary = Color(0xFF6C63FF);
  static const Color primaryLight = Color(0xFF8B83FF);
  static const Color primaryDark = Color(0xFF4A42E8);

  // Accent
  static const Color accent = Color(0xFF00E5FF);
  static const Color accentGlow = Color(0x4000E5FF);

  // Backgrounds
  static const Color bgDark = Color(0xFF0A0E21);
  static const Color bgCard = Color(0xFF1D1F33);
  static const Color bgCardLight = Color(0xFF252840);
  static const Color bgSurface = Color(0xFF141729);

  // Status
  static const Color success = Color(0xFF00E676);
  static const Color warning = Color(0xFFFFAB00);
  static const Color danger = Color(0xFFFF1744);
  static const Color dangerGlow = Color(0x40FF1744);

  // Text
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB0B3C5);
  static const Color textMuted = Color(0xFF6B6F82);

  // Geofence
  static const Color geofenceFill = Color(0x206C63FF);
  static const Color geofenceBorder = Color(0x806C63FF);

  // Gradient
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, Color(0xFF7C4DFF)],
  );

  static const LinearGradient bgGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF141729), Color(0xFF0A0E21)],
  );

  static const LinearGradient dangerGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFF1744), Color(0xFFD50000)],
  );
}

// ─── App Strings ────────────────────────────────────────────────────────────
class AppStrings {
  static const String appName = 'Transit Sleep Alarm';
  static const String tagline = 'Sleep safe. Wake on time.';
  static const String searchHint = 'Where are you going?';
  static const String startTracking = 'Start Tracking';
  static const String stopTracking = 'Stop Tracking';
  static const String wakeUp = 'WAKE UP!';
  static const String youArrived = 'You\'re approaching your stop!';
  static const String dismiss = 'SLIDE TO DISMISS';
  static const String settings = 'Settings';
  static const String history = 'Trip History';
  static const String noHistory = 'No trips yet';
  static const String googleMapsApiKey = 'YOUR_GOOGLE_MAPS_API_KEY_HERE';
}

// ─── App Defaults ───────────────────────────────────────────────────────────
class AppDefaults {
  static const double defaultRadiusKm = 2.0;
  static const double minRadiusKm = 0.5;
  static const double maxRadiusKm = 5.0;
  static const int driftFilterCount = 3; // consecutive readings needed
  static const int locationUpdateIntervalMs = 5000;
  static const double locationDistanceFilter = 10.0; // meters
}
