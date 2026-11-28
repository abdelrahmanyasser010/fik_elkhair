import 'package:feek_alkhair/core/constants/map_constants.dart';
import 'package:feek_alkhair/features/alkhair/domain/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Map and Location tests', () {
    test('MapConstants defaults to OpenStreetMap when token is empty', () {
      expect(MapConstants.isUsingMapbox, isFalse);
      expect(MapConstants.tileUrlTemplate, contains('tile.openstreetmap.org'));
      expect(MapConstants.defaultLatitude, equals(30.0444));
      expect(MapConstants.defaultLongitude, equals(31.2357));
    });

    test('PlaceRef stores coordinates correctly', () {
      const place = PlaceRef(
        label: 'مستشفى بني سويف',
        address: 'حي مقبل، بني سويف',
        lat: 29.0744,
        lng: 31.0978,
      );

      expect(place.lat, equals(29.0744));
      expect(place.lng, equals(31.0978));
      expect(place.label, equals('مستشفى بني سويف'));
    });
  });
}
