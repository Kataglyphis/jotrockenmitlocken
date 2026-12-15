import 'dart:math' as math;
import 'dart:ui' show Offset;

/// A direction on the sky dome as a unit vector, z up.
typedef SkyVector = ({double x, double y, double z});

/// The direction an equidistant fisheye shows at [p], a point in the unit disc: the rim is the horizon.
SkyVector skyDirection(Offset p) {
  final double theta = p.distance * math.pi / 2;
  final double phi = math.atan2(p.dy, p.dx);
  return (
    x: math.sin(theta) * math.cos(phi),
    y: math.sin(theta) * math.sin(phi),
    z: math.cos(theta),
  );
}

double _dot(SkyVector a, SkyVector b) => a.x * b.x + a.y * b.y + a.z * b.z;

/// Single-scattering Rayleigh: 0 at the sun and opposite it, 1 at 90 degrees from it.
double degreeOfPolarization(Offset point, Offset sun) {
  final double c = _dot(skyDirection(point), skyDirection(sun)).clamp(-1, 1);
  return (1 - c * c) / (1 + c * c);
}

/// The e-vector at [point] as a unit direction in the disc, or [Offset.zero] at the sun and its antipode.
/// The same model as `shaders/sky_compass.frag`, which draws the bars when the GPU can.
Offset eVectorInDisc(Offset point, Offset sun) {
  final SkyVector v = skyDirection(point);
  final SkyVector s = skyDirection(sun);
  SkyVector e = (
    x: v.y * s.z - v.z * s.y,
    y: v.z * s.x - v.x * s.z,
    z: v.x * s.y - v.y * s.x,
  );
  final double len = math.sqrt(_dot(e, e));
  if (len < 1e-4) return Offset.zero;
  e = (x: e.x / len, y: e.y / len, z: e.z / len);
  const double h = 1e-3;
  SkyVector diff(Offset step) {
    final SkyVector w = skyDirection(point + step);
    return (x: (w.x - v.x) / h, y: (w.y - v.y) / h, z: (w.z - v.z) / h);
  }

  final SkyVector jx = diff(const Offset(h, 0));
  final SkyVector jy = diff(const Offset(0, h));
  final double a = _dot(jx, jx), b = _dot(jx, jy), d = _dot(jy, jy);
  final double rx = _dot(jx, e), ry = _dot(jy, e);
  final double det = a * d - b * b;
  if (det.abs() < 1e-8) return Offset.zero;
  final Offset t = Offset(d * rx - b * ry, a * ry - b * rx) / det;
  return t / t.distance;
}

/// Keeps a pointer-driven sun inside the disc, a little off the rim so its glow stays visible.
Offset clampSunToDisc(Offset sun) {
  const double maxRadius = 0.9;
  final double r = sun.distance;
  return r <= maxRadius ? sun : sun / r * maxRadius;
}

/// An outbound search path from a nest: a seeded, smooth random walk; the same seed gives the same path.
List<Offset> searchPath({required int seed, int steps = 90}) {
  final math.Random random = math.Random(seed);
  Offset position = Offset.zero;
  double heading = -math.pi / 2;
  final List<Offset> path = <Offset>[position];
  for (int i = 0; i < steps; i++) {
    heading += (random.nextDouble() - 0.5) * 0.9;
    position += Offset(math.cos(heading), math.sin(heading)) * 0.02;
    path.add(position);
  }
  return path;
}
