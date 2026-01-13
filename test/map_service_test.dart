// test/map_service_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mapdang_mobile/core/services/map_service.dart';

void main() {
  group('MapService Tests', () {
    test('University center coordinates are correct', () {
      expect(MapService.universityCenter.latitude, 7.3775);
      expect(MapService.universityCenter.longitude, 13.5853);
    });

    test('Default zoom level is set', () {
      expect(MapService.defaultZoom, 16.5);
    });

    test('Campus buildings list is not empty', () {
      expect(MapService.campusBuildings.isNotEmpty, true);
      expect(MapService.campusBuildings.length, greaterThan(0));
    });

    test('Rectorat is in campus buildings', () {
      final rectorat = MapService.campusBuildings.firstWhere(
        (building) => building['name'] == 'Rectorat',
        orElse: () => {'name': ''},
      );
      expect(rectorat['name'], 'Rectorat');
    });
  });
}