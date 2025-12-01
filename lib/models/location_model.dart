class LocationData {
  final double latitude;
  final double longitude;
  final double accuracy;
  final double altitude;
  final double speed;
  final String timestamp;
  final String locationType; // 'GPS', 'NETWORK', 'LIVE'
  final String? address;
  double? distance; // jarak dari starting point

  LocationData({
    required this.latitude,
    required this.longitude,
    required this.accuracy,
    required this.altitude,
    required this.speed,
    required this.timestamp,
    required this.locationType,
    this.address,
    this.distance,
  });

  // Convert to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'accuracy': accuracy,
      'altitude': altitude,
      'speed': speed,
      'timestamp': timestamp,
      'locationType': locationType,
      'address': address,
      'distance': distance,
    };
  }

  // Create from JSON
  factory LocationData.fromJson(Map<String, dynamic> json) {
    return LocationData(
      latitude: json['latitude'] as double,
      longitude: json['longitude'] as double,
      accuracy: json['accuracy'] as double,
      altitude: json['altitude'] as double,
      speed: json['speed'] as double,
      timestamp: json['timestamp'] as String,
      locationType: json['locationType'] as String,
      address: json['address'] as String?,
      distance: json['distance'] as double?,
    );
  }
}

class LocationMeasurement {
  final String id;
  final String title;
  final String description;
  final String mode; // 'GPS', 'NETWORK', 'LIVE'
  final String locationCondition; // 'indoor', 'outdoor', 'mixed'
  final List<LocationData> measurements;
  final DateTime createdAt;
  final String notes;

  LocationMeasurement({
    required this.id,
    required this.title,
    required this.description,
    required this.mode,
    required this.locationCondition,
    required this.measurements,
    required this.createdAt,
    required this.notes,
  });

  // Calculate average accuracy
  double get averageAccuracy {
    if (measurements.isEmpty) return 0;
    return measurements.fold<double>(0, (sum, item) => sum + item.accuracy) /
        measurements.length;
  }

  // Convert to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'mode': mode,
      'locationCondition': locationCondition,
      'measurements': measurements.map((m) => m.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'notes': notes,
    };
  }

  // Create from JSON
  factory LocationMeasurement.fromJson(Map<String, dynamic> json) {
    return LocationMeasurement(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      mode: json['mode'] as String,
      locationCondition: json['locationCondition'] as String,
      measurements: (json['measurements'] as List)
          .map((m) => LocationData.fromJson(m as Map<String, dynamic>))
          .toList(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      notes: json['notes'] as String,
    );
  }
}
