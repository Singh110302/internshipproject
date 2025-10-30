import 'package:flutter/foundation.dart';

@immutable
class Location {
  final String type;
  final List<double> coordinates;

  const Location({
    required this.type,
    required this.coordinates,
  });

  double get latitude => coordinates[1];
  double get longitude => coordinates[0];

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      type: json['type'] as String,
      coordinates: (json['coordinates'] as List)
          .map((e) => (e as num).toDouble())
          .toList(),
    );
  }

  factory Location.fromLatLng({required double lat, required double lng}) {
    return Location(
      type: 'Point',
      coordinates: [lng, lat], // Note: GeoJSON uses [longitude, latitude] order
    );
  }

  Map<String, dynamic> toJson() => {
        'type': type,
        'coordinates': coordinates,
      };

  Map<String, dynamic> toLatLng() => {
        'lat': latitude,
        'lng': longitude,
      };
}

@immutable
class Address {
  final String? id;
  final String user;
  final String label;
  final String street;
  final String city;
  final String state;
  final String country;
  final String zip;
  final Location? location;
  final bool isDefault;
  final DateTime? deletedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Address({
    this.id,
    required this.user,
    required this.label,
    required this.street,
    required this.city,
    required this.state,
    required this.country,
    required this.zip,
    this.location,
    this.isDefault = false,
    this.deletedAt,
    this.createdAt,
    this.updatedAt,
  });

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      id: json['_id'] as String?,
      user: json['user'] as String,
      label: json['label'] as String,
      street: json['street'] as String,
      city: json['city'] as String,
      state: json['state'] as String,
      country: json['country'] as String,
      zip: json['zip'] as String,
      location: json['location'] == null
          ? null
          : Location.fromJson(json['location'] as Map<String, dynamic>),
      isDefault: json['isDefault'] as bool? ?? false,
      deletedAt: json['deletedAt'] == null
          ? null
          : DateTime.parse(json['deletedAt'] as String),
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        if (id != null) '_id': id,
        'user': user,
        'label': label,
        'street': street,
        'city': city,
        'state': state,
        'country': country,
        'zip': zip,
        if (location != null) 'location': location!.toJson(),
        'isDefault': isDefault,
        if (deletedAt != null) 'deletedAt': deletedAt!.toIso8601String(),
        if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
        if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
      };

  /// Convert to API request format
  Map<String, dynamic> toRequest() => {
        'label': label,
        'street': street,
        'city': city,
        'state': state,
        'country': country,
        'zip': zip,
        if (location != null) 'location': location!.toLatLng(),
      };

  Address copyWith({
    String? label,
    String? street,
    String? city,
    String? state,
    String? country,
    String? zip,
    Location? location,
    bool? isDefault,
  }) {
    return Address(
      id: id,
      user: user,
      label: label ?? this.label,
      street: street ?? this.street,
      city: city ?? this.city,
      state: state ?? this.state,
      country: country ?? this.country,
      zip: zip ?? this.zip,
      location: location ?? this.location,
      isDefault: isDefault ?? this.isDefault,
      deletedAt: deletedAt,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}