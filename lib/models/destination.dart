class Destination {
  final String name;
  final double latitude;
  final double longitude;
  final double radiusKm;

  Destination({
    required this.name,
    required this.latitude,
    required this.longitude,
    this.radiusKm = 2.0,
  });

  double get radiusMeters => radiusKm * 1000;

  Map<String, dynamic> toJson() => {
        'name': name,
        'latitude': latitude,
        'longitude': longitude,
        'radiusKm': radiusKm,
      };

  factory Destination.fromJson(Map<String, dynamic> json) => Destination(
        name: json['name'] as String,
        latitude: (json['latitude'] as num).toDouble(),
        longitude: (json['longitude'] as num).toDouble(),
        radiusKm: (json['radiusKm'] as num?)?.toDouble() ?? 2.0,
      );

  @override
  String toString() => '$name ($latitude, $longitude) r=${radiusKm}km';
}
