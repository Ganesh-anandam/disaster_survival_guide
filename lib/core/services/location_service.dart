import 'dart:convert';

import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

import '../models/first_aid_model.dart';

class LocationService {
  static const _overpassUrl = 'https://overpass-api.de/api/interpreter';

  static Future<List<SafeZone>> findNearbyEmergencyPlaces(
      Position position) async {
    final query = '''
[out:json][timeout:15];
(
  nwr(around:10000,${position.latitude},${position.longitude})[amenity=hospital];
  nwr(around:10000,${position.latitude},${position.longitude})[amenity=police];
  nwr(around:10000,${position.latitude},${position.longitude})[amenity=fire_station];
  nwr(around:10000,${position.latitude},${position.longitude})[amenity=shelter];
  nwr(around:10000,${position.latitude},${position.longitude})[emergency=social_facility];
);
out center tags;
''';

    final response = await http.post(
      Uri.parse(_overpassUrl),
      headers: const {'User-Agent': 'DisasterSurvivalGuide/1.0'},
      body: {'data': query},
    ).timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      throw Exception('Nearby emergency places unavailable');
    }

    final elements =
        (jsonDecode(response.body) as Map<String, dynamic>)['elements'];
    if (elements is! List) return [];

    final places = <SafeZone>[];
    for (final raw in elements) {
      if (raw is! Map<String, dynamic>) continue;
      final tags = raw['tags'];
      if (tags is! Map<String, dynamic>) continue;
      final coordinates = _coordinates(raw);
      final latitude = coordinates?['lat'];
      final longitude = coordinates?['lon'];
      if (latitude is! num || longitude is! num) continue;

      final amenity = tags['amenity']?.toString() ?? 'emergency';
      final type = _typeFor(amenity, tags['emergency']?.toString());
      places.add(SafeZone(
        id: (raw['id'] as num?)?.toInt(),
        name: tags['name']?.toString() ?? _fallbackName(type),
        latitude: latitude.toDouble(),
        longitude: longitude.toDouble(),
        type: type,
        emoji: _emojiFor(type),
      ));
    }

    places.sort((a, b) {
      final aDistance = Geolocator.distanceBetween(
          position.latitude, position.longitude, a.latitude, a.longitude);
      final bDistance = Geolocator.distanceBetween(
          position.latitude, position.longitude, b.latitude, b.longitude);
      return aDistance.compareTo(bDistance);
    });
    return places.take(20).toList();
  }

  static Map<String, num>? _coordinates(Map<String, dynamic> element) {
    final directLat = element['lat'];
    final directLon = element['lon'];
    if (directLat is num && directLon is num) {
      return {'lat': directLat, 'lon': directLon};
    }
    final center = element['center'];
    if (center is Map<String, dynamic> &&
        center['lat'] is num &&
        center['lon'] is num) {
      return {'lat': center['lat'] as num, 'lon': center['lon'] as num};
    }
    return null;
  }

  static String _typeFor(String amenity, String? emergency) {
    if (amenity == 'hospital') return 'hospital';
    if (amenity == 'police') return 'police';
    if (amenity == 'fire_station') return 'fire';
    if (amenity == 'shelter' || emergency == 'social_facility')
      return 'shelter';
    return 'emergency';
  }

  static String _fallbackName(String type) => switch (type) {
        'hospital' => 'Nearby hospital',
        'police' => 'Nearby police station',
        'fire' => 'Nearby fire station',
        'shelter' => 'Nearby emergency shelter',
        _ => 'Nearby emergency facility',
      };

  static String _emojiFor(String type) => switch (type) {
        'hospital' => '🏥',
        'police' => '👮',
        'fire' => '🚒',
        'shelter' => '🏠',
        _ => '📍',
      };
}
