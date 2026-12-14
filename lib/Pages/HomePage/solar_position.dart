import 'dart:math' as math;
import 'dart:ui' show Offset;

/// The sun seen from one place at one moment, in degrees: elevation above the horizon, azimuth from north.
typedef SunAngles = ({double elevation, double azimuth});

double _rad(double deg) => deg * math.pi / 180;
double _deg(double rad) => rad * 180 / math.pi;

/// NOAA's low-precision solar position (within about a degree), from [utc] at [latitude] and [longitude].
SunAngles sunAngles(DateTime utc, double latitude, double longitude) {
  final DateTime t = utc.toUtc();
  final int dayOfYear = t.difference(DateTime.utc(t.year)).inDays + 1;
  final double hour = t.hour + t.minute / 60 + t.second / 3600;
  final double g = 2 * math.pi / 365 * (dayOfYear - 1 + (hour - 12) / 24);
  final double eqTime =
      229.18 *
      (0.000075 +
          0.001868 * math.cos(g) -
          0.032077 * math.sin(g) -
          0.014615 * math.cos(2 * g) -
          0.040849 * math.sin(2 * g));
  final double decl =
      0.006918 -
      0.399912 * math.cos(g) +
      0.070257 * math.sin(g) -
      0.006758 * math.cos(2 * g) +
      0.000907 * math.sin(2 * g) -
      0.002697 * math.cos(3 * g) +
      0.00148 * math.sin(3 * g);
  final double trueSolarMinutes = hour * 60 + eqTime + 4 * longitude;
  final double hourAngle = _rad(trueSolarMinutes / 4 - 180);
  final double lat = _rad(latitude);
  final double cosZenith =
      (math.sin(lat) * math.sin(decl) +
              math.cos(lat) * math.cos(decl) * math.cos(hourAngle))
          .clamp(-1.0, 1.0);
  final double zenith = math.acos(cosZenith);
  final double azimuth = math.atan2(
    math.sin(hourAngle),
    math.cos(hourAngle) * math.sin(lat) - math.tan(decl) * math.cos(lat),
  );
  return (elevation: 90 - _deg(zenith), azimuth: (_deg(azimuth) + 180) % 360);
}

/// The sun in the fisheye, north up and east left as a sky chart is read; below the horizon it lies outside the disc.
Offset sunInDisc(SunAngles sun) {
  final double r = (90 - sun.elevation) / 90;
  final double az = _rad(sun.azimuth);
  return Offset(-r * math.sin(az), -r * math.cos(az));
}

/// A place guessed from the time zone, so no location is asked for: 15 degrees per hour, 49 degrees north.
({double latitude, double longitude}) placeFromTimeZone(Duration offset) {
  return (latitude: 49, longitude: offset.inMinutes / 4);
}
