import 'package:flutter_test/flutter_test.dart';
import 'package:jotrockenmitlocken/Pages/HomePage/solar_position.dart';

void main() {
  group('sun position', () {
    test('at solar noon on the June solstice the sun is south and high', () {
      // Greenwich, 12:00 UTC is close to solar noon (the equation of time is about -2 minutes then).
      final SunAngles s = sunAngles(DateTime.utc(2026, 6, 21, 12, 2), 49, 0);
      expect(s.elevation, closeTo(90 - 49 + 23.44, 0.6));
      expect(s.azimuth, closeTo(180, 2));
    });

    test('at midnight the sun is below the horizon, to the north', () {
      final SunAngles s = sunAngles(DateTime.utc(2026, 12, 21), 49, 0);
      expect(s.elevation, lessThan(-60));
      expect((s.azimuth - 360).abs() < 5 || s.azimuth < 5, isTrue);
    });

    test('the morning sun rises in the east', () {
      final SunAngles s = sunAngles(DateTime.utc(2026, 3, 20, 6, 30), 49, 0);
      expect(s.elevation, closeTo(4.5, 2));
      expect(s.azimuth, closeTo(95, 5));
    });

    test('the disc puts north up, east left and the horizon on the rim', () {
      expect(sunInDisc((elevation: 90, azimuth: 0)), Offset.zero);
      final Offset south = sunInDisc((elevation: 0, azimuth: 180));
      expect(south.dx, closeTo(0, 1e-9));
      expect(south.dy, closeTo(1, 1e-9));
      final Offset east = sunInDisc((elevation: 45, azimuth: 90));
      expect(east.dx, closeTo(-0.5, 1e-9));
      expect(sunInDisc((elevation: -30, azimuth: 0)).distance, greaterThan(1));
    });

    test('the time zone gives 15 degrees of longitude per hour', () {
      expect(placeFromTimeZone(const Duration(hours: 1)).longitude, 15);
      expect(placeFromTimeZone(const Duration(hours: -5)).longitude, -75);
      expect(placeFromTimeZone(Duration.zero).latitude, 49);
    });
  });
}
