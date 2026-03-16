class Trip {
  final String destinationName;
  final double latitude;
  final double longitude;
  final double radiusKm;
  final DateTime startTime;
  final DateTime? endTime;
  final TripStatus status;

  Trip({
    required this.destinationName,
    required this.latitude,
    required this.longitude,
    required this.radiusKm,
    required this.startTime,
    this.endTime,
    this.status = TripStatus.active,
  });

  Map<String, dynamic> toJson() => {
        'destinationName': destinationName,
        'latitude': latitude,
        'longitude': longitude,
        'radiusKm': radiusKm,
        'startTime': startTime.toIso8601String(),
        'endTime': endTime?.toIso8601String(),
        'status': status.name,
      };

  factory Trip.fromJson(Map<String, dynamic> json) => Trip(
        destinationName: json['destinationName'] as String,
        latitude: (json['latitude'] as num).toDouble(),
        longitude: (json['longitude'] as num).toDouble(),
        radiusKm: (json['radiusKm'] as num).toDouble(),
        startTime: DateTime.parse(json['startTime'] as String),
        endTime: json['endTime'] != null
            ? DateTime.parse(json['endTime'] as String)
            : null,
        status: TripStatus.values.firstWhere(
          (e) => e.name == json['status'],
          orElse: () => TripStatus.completed,
        ),
      );
}

enum TripStatus {
  active,
  completed,
  cancelled,
}
