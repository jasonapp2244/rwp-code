import 'package:cloud_firestore/cloud_firestore.dart';

double? _toDouble(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString());
}

class LocationLatLng {
  double? latitude;
  double? longitude;

  LocationLatLng({this.latitude, this.longitude});

  factory LocationLatLng.fromJson(dynamic json) {
    if (json == null) return LocationLatLng();
    if (json is GeoPoint) {
      return LocationLatLng(latitude: json.latitude, longitude: json.longitude);
    }
    if (json is! Map) return LocationLatLng();
    return LocationLatLng(
      latitude: _toDouble(json['latitude'] ?? json['_latitude']),
      longitude: _toDouble(json['longitude'] ?? json['_longitude']),
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['latitude'] = latitude;
    data['longitude'] = longitude;
    return data;
  }
}
