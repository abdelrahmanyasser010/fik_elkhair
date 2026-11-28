import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

import '../../features/alkhair/domain/models.dart';
import '../constants/map_constants.dart';

class LocationService {
  LocationService._();
  static final LocationService instance = LocationService._();

  /// جلب الموقع الجغرافي الحالي عبر GPS
  Future<Position?> getCurrentPosition() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        debugPrint('[LocationService] Location services are disabled.');
        return null;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          debugPrint('[LocationService] Location permissions are denied');
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        debugPrint('[LocationService] Location permissions are permanently denied');
        return null;
      }

      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
    } catch (e) {
      debugPrint('[LocationService] Error getting current position: $e');
      return null;
    }
  }

  /// تحويل الإحداثيات (lat, lng) إلى عنوان مقروء باللغة العربية (Reverse Geocoding)
  Future<PlaceRef?> reverseGeocode(double lat, double lng) async {
    // 1. تجربة Mapbox Geocoding إذا كان المفتاح موجوداً
    if (MapConstants.isUsingMapbox) {
      final mapboxResult = await _reverseGeocodeMapbox(lat, lng);
      if (mapboxResult != null) return mapboxResult;
    }

    // 2. استخدام OpenStreetMap Nominatim كافتراضي أو بديل
    return await _reverseGeocodeNominatim(lat, lng);
  }

  /// البحث عن الأماكن والعناوين بنص البحث في مصر
  Future<List<PlaceRef>> searchPlaces(String query) async {
    final q = query.trim();
    if (q.length < 2) return [];

    if (MapConstants.isUsingMapbox) {
      final results = await _searchMapbox(q);
      if (results.isNotEmpty) return results;
    }

    return await _searchNominatim(q);
  }

  // --- Mapbox Implementation ---

  Future<PlaceRef?> _reverseGeocodeMapbox(double lat, double lng) async {
    try {
      final uri = Uri.parse(
        'https://api.mapbox.com/geocoding/v5/mapbox.places/$lng,$lat.json'
        '?access_token=${MapConstants.mapboxAccessToken}&language=ar',
      );
      final response = await http.get(uri).timeout(const Duration(seconds: 6));
      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
        final features = data['features'] as List<dynamic>?;
        if (features != null && features.isNotEmpty) {
          final first = features.first as Map<String, dynamic>;
          final label = first['text'] as String? ?? 'موقع محدد';
          final fullAddress = first['place_name'] as String? ?? label;
          return PlaceRef(
            label: label,
            address: fullAddress,
            placeId: first['id'] as String?,
            lat: lat,
            lng: lng,
          );
        }
      }
    } catch (e) {
      debugPrint('[LocationService] Mapbox reverse geocode failed: $e');
    }
    return null;
  }

  Future<List<PlaceRef>> _searchMapbox(String query) async {
    try {
      final uri = Uri.parse(
        'https://api.mapbox.com/geocoding/v5/mapbox.places/${Uri.encodeComponent(query)}.json'
        '?access_token=${MapConstants.mapboxAccessToken}&country=eg&language=ar&limit=8',
      );
      final response = await http.get(uri).timeout(const Duration(seconds: 6));
      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
        final features = data['features'] as List<dynamic>?;
        if (features != null) {
          return features.map((f) {
            final center = f['center'] as List<dynamic>?;
            final lng = (center != null && center.isNotEmpty) ? (center[0] as num).toDouble() : null;
            final lat = (center != null && center.length > 1) ? (center[1] as num).toDouble() : null;
            return PlaceRef(
              label: (f['text'] as String?) ?? 'مكان',
              address: (f['place_name'] as String?) ?? '',
              placeId: f['id'] as String?,
              lat: lat,
              lng: lng,
            );
          }).toList();
        }
      }
    } catch (e) {
      debugPrint('[LocationService] Mapbox search failed: $e');
    }
    return [];
  }

  // --- OpenStreetMap Nominatim Implementation ---

  Future<PlaceRef?> _reverseGeocodeNominatim(double lat, double lng) async {
    try {
      final uri = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse'
        '?format=jsonv2&lat=$lat&lon=$lng&accept-language=ar',
      );
      final response = await http.get(
        uri,
        headers: {'User-Agent': 'FeekAlkhairFlutterApp/1.0 (contact@feekalkhair.org)'},
      ).timeout(const Duration(seconds: 6));

      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
        final displayName = data['display_name'] as String? ?? '';
        final addr = data['address'] as Map<String, dynamic>?;

        String label = 'موقع على الخريطة';
        if (addr != null) {
          label = addr['amenity'] ??
              addr['building'] ??
              addr['road'] ??
              addr['suburb'] ??
              addr['neighbourhood'] ??
              addr['village'] ??
              addr['town'] ??
              addr['city'] ??
              'موقع على الخريطة';
        }

        return PlaceRef(
          label: label,
          address: displayName.isNotEmpty ? displayName : '$lat, $lng',
          placeId: data['osm_id']?.toString(),
          lat: lat,
          lng: lng,
        );
      }
    } catch (e) {
      debugPrint('[LocationService] Nominatim reverse geocode failed: $e');
    }
    return null;
  }

  Future<List<PlaceRef>> _searchNominatim(String query) async {
    try {
      final uri = Uri.parse(
        'https://nominatim.openstreetmap.org/search'
        '?q=${Uri.encodeComponent(query)}&format=jsonv2&countrycodes=eg&accept-language=ar&limit=8',
      );
      final response = await http.get(
        uri,
        headers: {'User-Agent': 'FeekAlkhairFlutterApp/1.0 (contact@feekalkhair.org)'},
      ).timeout(const Duration(seconds: 6));

      if (response.statusCode == 200) {
        final list = json.decode(utf8.decode(response.bodyBytes)) as List<dynamic>;
        return list.map((item) {
          final lat = double.tryParse(item['lat']?.toString() ?? '');
          final lng = double.tryParse(item['lon']?.toString() ?? '');
          final displayName = item['display_name'] as String? ?? '';
          final parts = displayName.split(',');
          final label = parts.isNotEmpty ? parts.first.trim() : displayName;

          return PlaceRef(
            label: label,
            address: displayName,
            placeId: item['osm_id']?.toString(),
            lat: lat,
            lng: lng,
          );
        }).toList();
      }
    } catch (e) {
      debugPrint('[LocationService] Nominatim search failed: $e');
    }
    return [];
  }
}
