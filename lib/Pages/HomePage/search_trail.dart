import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:jotrockenmitlocken/Pages/HomePage/polarization.dart';

/// An ant's winding search for food, then the straight way home it integrated on the way: drawn once on load.
class SearchTrail extends StatefulWidget {
  const SearchTrail({super.key, this.seed = 11});

  /// Picks the walk; the same seed draws the same trail.
  final int seed;

  @override
  State<SearchTrail> createState() => _SearchTrailState();
}

class _SearchTrailState extends State<SearchTrail>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4200),
  );
  late final List<Offset> _path = searchPath(seed: widget.seed, steps: 140);
  late final Animation<double> _progress = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeInOutCubic,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else if (_controller.isDismissed) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: IgnorePointer(
        child: CustomPaint(
          painter: _TrailPainter(
            path: _path,
            progress: _progress,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
    );
  }
}

class _TrailPainter extends CustomPainter {
  _TrailPainter({
    required this.path,
    required this.progress,
    required this.color,
  }) : super(repaint: progress);

  final List<Offset> path;

  /// The theme's primary colour.
  final Color color;
  final Animation<double> progress;

  /// The share of the animation spent on the search; the rest draws the way home.
  static const double _searchShare = 0.78;

  @override
  void paint(Canvas canvas, Size size) {
    // The way home runs down the hero's left margin: the walk is turned and scaled so it ends there.
    final Offset nest = Offset(size.width * 0.025, size.height * 0.96);
    final Offset food = Offset(size.width * 0.025, size.height * 0.04);
    final Offset walk = path.last - path.first;
    final Offset span = food - nest;
    final double scale = span.distance / walk.distance;
    final double turn = span.direction - walk.direction;
    final double cosT = math.cos(turn) * scale, sinT = math.sin(turn) * scale;
    Offset map(Offset p) {
      final Offset d = p - path.first;
      return nest +
          Offset(d.dx * cosT - d.dy * sinT, d.dx * sinT + d.dy * cosT);
    }

    final double t = progress.value;
    final int shown = (path.length * (t / _searchShare).clamp(0, 1)).floor();
    final Paint dot = Paint()..color = color.withValues(alpha: 0.32);
    for (int i = 0; i < shown; i += 2) {
      canvas.drawCircle(map(path[i]), 1.6, dot);
    }
    canvas.drawCircle(
      nest,
      5,
      Paint()
        ..color = color.withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    if (t <= _searchShare) return;
    final double home = ((t - _searchShare) / (1 - _searchShare)).clamp(0, 1);
    canvas.drawLine(
      food,
      Offset.lerp(food, nest, home)!,
      Paint()
        ..color = color.withValues(alpha: 0.55)
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_TrailPainter old) =>
      old.path != path || old.progress != progress || old.color != color;
}
