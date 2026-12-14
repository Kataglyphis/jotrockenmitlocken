import 'dart:ui' as ui;

import 'package:flutter/gestures.dart' show PointerHoverEvent;
import 'package:material_ui/material_ui.dart';

import 'package:jotrockenmitlocken/Pages/HomePage/polarization.dart';

const String _shaderAsset = 'shaders/sky_compass.frag';

/// Loaded once per app run; null where the engine has no runtime shaders, then the painter draws the bars.
Future<ui.FragmentProgram?>? _program;

Future<ui.FragmentProgram?> _loadProgram() {
  return _program ??= ui.FragmentProgram.fromAsset(
    _shaderAsset,
  ).then<ui.FragmentProgram?>((p) => p, onError: (Object _) => null);
}

/// The sky above a desert ant as a fisheye disc; the pointer moves the sun and the polarization pattern follows it.
class SkyCompass extends StatefulWidget {
  const SkyCompass({super.key, this.initialSun = const Offset(0.42, -0.38)});

  /// The sun's start, in disc coordinates: the centre is the zenith, radius 1 the horizon.
  final Offset initialSun;

  @override
  State<SkyCompass> createState() => _SkyCompassState();
}

class _SkyCompassState extends State<SkyCompass> {
  late Offset _sun = clampSunToDisc(widget.initialSun);
  ui.FragmentProgram? _shader;

  @override
  void initState() {
    super.initState();
    _loadProgram().then((ui.FragmentProgram? p) {
      if (mounted && p != null) setState(() => _shader = p);
    });
  }

  void _moveSun(Offset local, Size size) {
    final double radius = size.shortestSide / 2;
    final Offset p = (local - size.center(Offset.zero)) / radius;
    setState(() => _sun = clampSunToDisc(p));
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final Size size = constraints.biggest;
          return MouseRegion(
            cursor: SystemMouseCursors.precise,
            onHover: (PointerHoverEvent e) => _moveSun(e.localPosition, size),
            child: GestureDetector(
              onPanUpdate: (DragUpdateDetails d) =>
                  _moveSun(d.localPosition, size),
              onTapDown: (TapDownDetails d) => _moveSun(d.localPosition, size),
              child: RepaintBoundary(
                child: CustomPaint(
                  size: size,
                  painter: _SkyPainter(
                    sun: _sun,
                    program: _shader,
                    colors: SkyColors.of(Theme.of(context).colorScheme),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The disc's colours, all from the Kataglyphis theme: the sky in the primary container, the bars and sun on it.
class SkyColors {
  const SkyColors({
    required this.zenith,
    required this.horizon,
    required this.sun,
    required this.stroke,
  });

  factory SkyColors.of(ColorScheme s) => SkyColors(
    zenith: s.primaryContainer,
    horizon: s.secondaryContainer,
    sun: s.primary,
    stroke: s.onPrimaryContainer,
  );

  final Color zenith;
  final Color horizon;
  final Color sun;
  final Color stroke;

  @override
  bool operator ==(Object other) =>
      other is SkyColors &&
      other.zenith == zenith &&
      other.horizon == horizon &&
      other.sun == sun &&
      other.stroke == stroke;

  @override
  int get hashCode => Object.hash(zenith, horizon, sun, stroke);
}

class _SkyPainter extends CustomPainter {
  _SkyPainter({required this.sun, required this.program, required this.colors});

  final Offset sun;
  final ui.FragmentProgram? program;
  final SkyColors colors;

  static const double _cell = 0.17;

  @override
  void paint(Canvas canvas, Size size) {
    final ui.FragmentProgram? p = program;
    if (p != null) {
      _paintShader(canvas, size, p.fragmentShader());
    } else {
      _paintFallback(canvas, size);
    }
  }

  void _paintShader(Canvas canvas, Size size, ui.FragmentShader shader) {
    int i = 0;
    void color(Color c) {
      shader
        ..setFloat(i++, c.r)
        ..setFloat(i++, c.g)
        ..setFloat(i++, c.b)
        ..setFloat(i++, c.a);
    }

    shader
      ..setFloat(i++, size.width)
      ..setFloat(i++, size.height)
      ..setFloat(i++, sun.dx)
      ..setFloat(i++, sun.dy);
    color(colors.zenith);
    color(colors.horizon);
    color(colors.sun);
    color(colors.stroke);
    canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
  }

  /// Coarser bars on the CPU, the same model as the shader.
  void _paintFallback(Canvas canvas, Size size) {
    final double radius = size.shortestSide / 2;
    final Offset c = size.center(Offset.zero);
    canvas.drawCircle(
      c,
      radius,
      Paint()
        ..shader = ui.Gradient.radial(
          c + sun * radius,
          radius * 1.6,
          <Color>[
            colors.sun.withValues(alpha: 0.9),
            colors.horizon,
            colors.zenith,
          ],
          <double>[0, 0.12, 0.9],
        ),
    );
    final Paint bar = Paint()
      ..color = colors.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = radius * _cell * 0.12;
    for (double y = -1 + _cell / 2; y < 1; y += _cell) {
      for (double x = -1 + _cell / 2; x < 1; x += _cell) {
        final Offset g = Offset(x, y);
        if (g.distance > 0.93) continue;
        final double dop = degreeOfPolarization(g, sun);
        final Offset t = eVectorInDisc(g, sun) * (_cell * 0.42 * dop * radius);
        final Offset at = c + g * radius;
        bar.color = colors.stroke.withValues(alpha: 0.25 + 0.6 * dop);
        canvas.drawLine(at - t, at + t, bar);
      }
    }
    canvas.drawCircle(
      c + sun * radius,
      radius * 0.045,
      Paint()..color = colors.sun,
    );
  }

  @override
  bool shouldRepaint(_SkyPainter old) =>
      old.sun != sun || old.program != program || old.colors != colors;
}
