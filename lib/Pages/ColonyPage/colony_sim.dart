import 'dart:math' as math;
import 'dart:typed_data';

/// One food pile on the grid; [amount] falls as ants carry it home.
class FoodSource {
  FoodSource(this.x, this.y, this.amount);

  final double x;
  final double y;
  int amount;

  static const double radius = 4;
}

/// A pheromone-trail ant colony on a [width] x [height] grid, deterministic for a given [seed].
///
/// Each ant smells three spots ahead and turns toward the strongest scent: of food while it
/// searches, of home while it carries. It lays the other scent as it walks. What it sees within
/// [sight] cells, a pile or (while it carries) the nest, it walks straight to. Trails evaporate and
/// blur, so only paths that ants keep walking survive: the colony finds short routes without any
/// ant knowing the map.
class ColonySim {
  ColonySim({
    required this.width,
    required this.height,
    int ants = 600,
    int seed = 1,
  }) : _random = math.Random(seed),
       homeScent = Float32List(width * height),
       foodScent = Float32List(width * height),
       walls = Uint8List(width * height),
       x = Float32List(ants),
       y = Float32List(ants),
       heading = Float32List(ants),
       carrying = Uint8List(ants),
       _strength = Float32List(ants),
       nestX = width / 2,
       nestY = height / 2 {
    for (int i = 0; i < ants; i++) {
      x[i] = nestX;
      y[i] = nestY;
      heading[i] = _random.nextDouble() * 2 * math.pi;
      _strength[i] = 1;
    }
  }

  final int width;
  final int height;
  final math.Random _random;
  final Float32List homeScent;
  final Float32List foodScent;

  /// 1 where a wall stands: it holds no scent, and no ant walks into it or sees through it.
  final Uint8List walls;
  final Float32List x;
  final Float32List y;
  final Float32List heading;

  /// 1 while the ant carries food.
  final Uint8List carrying;

  /// How strongly the ant lays scent; it fades with the distance walked since the last landmark.
  final Float32List _strength;
  final double nestX;
  final double nestY;
  final List<FoodSource> food = <FoodSource>[];
  int delivered = 0;
  int steps = 0;

  /// [delivered] every [logEvery] steps, the oldest dropped past [logLength]: how fast food comes home over time.
  final List<int> deliveredLog = <int>[];

  static const int logEvery = 50;
  static const int logLength = 120;

  static const double nestRadius = 5;
  static const double speed = 1;
  static const double sensorAngle = 0.6;
  static const double sensorDistance = 4;
  static const double turn = 0.35;
  static const double wander = 0.25;
  static const double defaultEvaporation = 0.997;

  /// What each step leaves of every cell's scent; lower, trails fade before they form, higher, old ones mislead.
  double evaporation = defaultEvaporation;
  static const double sight = 10;
  static const double explore = 0.02;

  int get antCount => x.length;

  void addFood(double fx, double fy, {int amount = 3000}) {
    food.add(FoodSource(fx, fy, amount));
  }

  /// Wall cells within [radius] of ([wx], [wy]), except around the nest, which stays open.
  void addWall(double wx, double wy, {double radius = 2}) =>
      _setWall(wx, wy, radius, 1);

  /// Clears every wall cell within [radius] of ([wx], [wy]); the ground left behind holds no scent until ants cross it.
  void removeWall(double wx, double wy, {double radius = 3}) =>
      _setWall(wx, wy, radius, 0);

  void _setWall(double wx, double wy, double radius, int value) {
    final int r = radius.ceil();
    for (int iy = wy.floor() - r; iy <= wy.floor() + r; iy++) {
      for (int ix = wx.floor() - r; ix <= wx.floor() + r; ix++) {
        if (ix < 0 || iy < 0 || ix >= width || iy >= height) continue;
        final double cx = ix + 0.5, cy = iy + 0.5;
        if (!_near(cx, cy, wx, wy, radius)) continue;
        if (_near(cx, cy, nestX, nestY, nestRadius + 2)) continue;
        final int cell = iy * width + ix;
        walls[cell] = value;
        homeScent[cell] = 0;
        foodScent[cell] = 0;
      }
    }
  }

  /// Whether ([px], [py]) is off the field or in a wall.
  bool blocked(double px, double py) {
    final int ix = px.floor(), iy = py.floor();
    if (ix < 0 || iy < 0 || ix >= width || iy >= height) return true;
    return walls[iy * width + ix] == 1;
  }

  double _scent(Float32List field, double px, double py) {
    if (blocked(px, py)) return -1;
    return field[py.floor() * width + px.floor()];
  }

  /// Whether no wall stands on the straight line from ([ax], [ay]) to ([bx], [by]), checked every half cell.
  bool _clearLine(double ax, double ay, double bx, double by) {
    final double dx = bx - ax, dy = by - ay;
    final int n = (math.sqrt(dx * dx + dy * dy) * 2).ceil();
    for (int k = 1; k < n; k++) {
      if (blocked(ax + dx * k / n, ay + dy * k / n)) return false;
    }
    return true;
  }

  /// Moves every ant once, then lets the scent fade; every fourth step also blurs it.
  void step() {
    for (int i = 0; i < antCount; i++) {
      final bool full = carrying[i] == 1;
      final Float32List follow = full ? homeScent : foodScent;
      final Float32List lay = full ? foodScent : homeScent;
      final double h = heading[i];
      double sense(double a) => _scent(
        follow,
        x[i] + math.cos(h + a) * sensorDistance,
        y[i] + math.sin(h + a) * sensorDistance,
      );
      final double left = sense(-sensorAngle);
      final double ahead = sense(0);
      final double right = sense(sensorAngle);
      double next = h + (_random.nextDouble() - 0.5) * wander;
      final (double, double)? goal = _visibleGoal(i, full);
      if (goal != null) {
        // What is close enough to see wins over scent.
        next = math.atan2(goal.$2 - y[i], goal.$1 - x[i]);
      } else if (_random.nextDouble() >= explore) {
        if (left > ahead && left > right) {
          next -= turn;
        } else if (right > ahead && right > left) {
          next += turn;
        }
      }
      double nx = x[i] + math.cos(next) * speed;
      double ny = y[i] + math.sin(next) * speed;
      if (nx < 0 || nx >= width) {
        next = math.pi - next;
        nx = x[i];
      }
      if (ny < 0 || ny >= height) {
        next = -next;
        ny = y[i];
      }
      // An ant caught by a new wall may walk out of it; none walks into one.
      if (blocked(nx, ny) && !blocked(x[i], y[i])) {
        next = h + math.pi + (_random.nextDouble() - 0.5) * 2;
        nx = x[i];
        ny = y[i];
      }
      // Float32 storage can round a position just inside the edge onto it.
      x[i] = nx.clamp(0, width - 0.01);
      y[i] = ny.clamp(0, height - 0.01);
      nx = x[i];
      ny = y[i];
      heading[i] = next % (2 * math.pi);

      final int cell = ny.floor() * width + nx.floor();
      lay[cell] = math.min(1, lay[cell] + 0.1 * _strength[i]);
      _strength[i] *= 0.995;

      if (full) {
        if (_near(nx, ny, nestX, nestY, nestRadius)) {
          carrying[i] = 0;
          delivered++;
          heading[i] += math.pi;
          _strength[i] = 1;
        }
      } else {
        for (final FoodSource f in food) {
          if (f.amount > 0 && _near(nx, ny, f.x, f.y, FoodSource.radius)) {
            f.amount--;
            carrying[i] = 1;
            heading[i] += math.pi;
            _strength[i] = 1;
            break;
          }
        }
        if (carrying[i] == 0 && _near(nx, ny, nestX, nestY, nestRadius)) {
          _strength[i] = 1;
        }
      }
    }
    food.removeWhere((FoodSource f) => f.amount <= 0);
    steps++;
    if (steps % logEvery == 0) {
      deliveredLog.add(delivered);
      if (deliveredLog.length > logLength) deliveredLog.removeAt(0);
    }
    _fade(homeScent, blur: steps % 4 == 0);
    _fade(foodScent, blur: steps % 4 == 0);
  }

  /// The nest for a carrying ant, else the nearest pile, when it is within [sight].
  (double, double)? _visibleGoal(int i, bool full) {
    if (full) {
      return _near(x[i], y[i], nestX, nestY, sight) &&
              _clearLine(x[i], y[i], nestX, nestY)
          ? (nestX, nestY)
          : null;
    }
    for (final FoodSource f in food) {
      if (f.amount > 0 &&
          _near(x[i], y[i], f.x, f.y, sight) &&
          _clearLine(x[i], y[i], f.x, f.y)) {
        return (f.x, f.y);
      }
    }
    return null;
  }

  static bool _near(double ax, double ay, double bx, double by, double r) {
    final double dx = ax - bx, dy = ay - by;
    return dx * dx + dy * dy <= r * r;
  }

  void _fade(Float32List field, {required bool blur}) {
    if (!blur) {
      for (int i = 0; i < field.length; i++) {
        field[i] *= evaporation;
      }
      return;
    }
    final Float32List copy = Float32List.fromList(field);
    for (int yy = 0; yy < height; yy++) {
      for (int xx = 0; xx < width; xx++) {
        double sum = 0;
        for (int dy = -1; dy <= 1; dy++) {
          final int sy = yy + dy;
          if (sy < 0 || sy >= height) continue;
          for (int dx = -1; dx <= 1; dx++) {
            final int sx = xx + dx;
            if (sx < 0 || sx >= width) continue;
            sum += copy[sy * width + sx];
          }
        }
        final int i = yy * width + xx;
        // Beyond the edge counts as empty, so scent drains there as everywhere; else walls hold trails.
        field[i] = walls[i] == 1
            ? 0
            : (copy[i] * 0.7 + sum / 9 * 0.3) * evaporation;
      }
    }
  }
}
