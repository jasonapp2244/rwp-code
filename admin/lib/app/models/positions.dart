// ignore_for_file: depend_on_referenced_packages
import 'package:cloud_firestore/cloud_firestore.dart';

GeoPoint? _parseGeoPoint(dynamic value) {
  if (value == null) return null;
  if (value is GeoPoint) return value;
  if (value is Map) {
    final lat = value['latitude'];
    final lng = value['longitude'];
    if (lat != null && lng != null) {
      return GeoPoint(
        (lat is num) ? lat.toDouble() : double.tryParse(lat.toString()) ?? 0,
        (lng is num) ? lng.toDouble() : double.tryParse(lng.toString()) ?? 0,
      );
    }
  }
  return null;
}

class Positions {
  String? geohash;
  GeoPoint? geoPoint;

  Positions({this.geohash, this.geoPoint});

  Positions.fromJson(Map<String, dynamic> json) {
    geohash = json['geohash'];
    geoPoint = _parseGeoPoint(json['geopoint'] ?? json['geoPoint']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['geohash'] = geohash;
    data['geopoint'] = geoPoint;
    return data;
  }
}
