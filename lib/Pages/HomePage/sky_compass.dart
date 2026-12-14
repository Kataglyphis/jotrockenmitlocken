import 'dart:ui' as ui;

import 'package:flutter/gestures.dart' show PointerHoverEvent;
import 'package:material_ui/material_ui.dart';

import 'package:jotrockenmitlocken/Pages/HomePage/polarization.dart';
import 'package:jotrockenmitlocken/Pages/HomePage/solar_position.dart';
import 'package:jotrockenmitlocken/Theme/sky_compass_theme.dart';
import 'package:jotrockenmitlocken/l10n/app_localizations.dart';

const String _shaderAsset = 'shaders/sky_compass.frag';

/// Loaded once per app run; null where the engine has no runtime shaders, then the painter draws the bars.
Future<ui.FragmentProgram?>? _program;

Future<ui.FragmentProgram?> _loadProgram() {
  return _program ??= ui.FragmentProgram.fromAsset(
    _shaderAsset,
  ).then<ui.FragmentProgram?>((p) => p, onError: (Object _) => null);
}

/// The sky above a desert ant as a fisheye disc, with the sun where it stands now; a slider runs the day.
class SkyCompass extends StatefulWidget {
  const SkyCompass({super.key, this.now = DateTime.now});

  /// The clock the sky starts from; tests pass a fixed one.
  final DateTime Function() now;

  @override
  State<SkyCompass> createState() => _SkyCompassState();
}

class _SkyCompassState extends State<SkyCompass> {
  late final DateTime _start = widget.now();
  late int _minuteOfDay = _start.hour * 60 + _start.minute;
  Offset? _pointerSun;
  ui.FragmentProgram? _shader;

  @override
  void initState() {
    super.initState();
    _loadProgram().then((ui.FragmentProgram? p) {
      if (mounted && p != null) setState(() => _shader = p);
    });
  }

  DateTime get _moment => DateTime(
    _start.year,
    _start.month,
    _start.day,
  ).add(Duration(minutes: _minuteOfDay));

  SunAngles get _sunAngles {
    final DateTime local = _moment;
    final place = placeFromTimeZone(local.timeZoneOffset);
    return sunAngles(local.toUtc(), place.latitude, place.longitude);
  }

  void _moveSun(Offset local, Size size) {
    final double radius = size.shortestSide / 2;
    final Offset p = (local - size.center(Offset.zero)) / radius;
    setState(() => _pointerSun = clampSunToDisc(p));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final SunAngles angles = _sunAngles;
    final Offset sun = _pointerSun ?? sunInDisc(angles);
    final double night = _pointerSun != null
        ? 0
        : (-angles.elevation / 12).clamp(0.0, 1.0);
    final String time = MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay(hour: _minuteOfDay ~/ 60, minute: _minuteOfDay % 60),
      alwaysUse24HourFormat: true,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        AspectRatio(
          aspectRatio: 1,
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final Size size = constraints.biggest;
              return MouseRegion(
                cursor: SystemMouseCursors.precise,
                onHover: (PointerHoverEvent e) =>
                    _moveSun(e.localPosition, size),
                onExit: (_) => setState(() => _pointerSun = null),
                child: GestureDetector(
                  onPanUpdate: (DragUpdateDetails d) =>
                      _moveSun(d.localPosition, size),
                  onTapDown: (TapDownDetails d) =>
                      _moveSun(d.localPosition, size),
                  child: RepaintBoundary(
                    child: CustomPaint(
                      size: size,
                      painter: _SkyPainter(
                        sun: sun,
                        night: night,
                        program: _shader,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: <Widget>[
            const Icon(
              Icons.wb_sunny_outlined,
              size: 18,
              color: SkyCompassColors.horizon,
            ),
            Expanded(
              child: Slider(
                value: _minuteOfDay.toDouble(),
                max: 24 * 60 - 1,
                label: time,
                semanticFormatterCallback: (_) => time,
                onChanged: (double v) => setState(() {
                  _minuteOfDay = v.round();
                  _pointerSun = null;
                }),
              ),
            ),
            SizedBox(
              width: 56,
              child: Text(
                time,
                textAlign: TextAlign.end,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: SkyCompassColors.sunWhite,
                  fontFeatures: const <ui.FontFeature>[
                    ui.FontFeature.tabularFigures(),
                  ],
                ),
              ),
            ),
          ],
        ),
        Text(
          l10n.homeSunNote,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: SkyCompassColors.horizon),
        ),
      ],
    );
  }
}

class _SkyPainter extends CustomPainter {
  _SkyPainter({required this.sun, required this.night, required this.program});

  final Offset sun;
  final double night;
  final ui.FragmentProgram? program;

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
    color(SkyCompassColors.zenith);
    color(SkyCompassColors.horizon);
    color(SkyCompassColors.sunWhite);
    color(SkyCompassColors.sunWhite);
    shader.setFloat(i++, night);
    canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
  }

  /// Coarser bars on the CPU, the same model as the shader.
  void _paintFallback(Canvas canvas, Size size) {
    final double radius = size.shortestSide / 2;
    final Offset c = size.center(Offset.zero);
    final double day = 1 - 0.72 * night;
    Color dim(Color color) => Color.lerp(Colors.black, color, day)!;
    canvas.drawCircle(
      c,
      radius,
      Paint()
        ..shader = ui.Gradient.radial(
          c + sun * radius,
          radius * 1.6,
          <Color>[
            dim(SkyCompassColors.sunWhite.withValues(alpha: 0.9)),
            dim(SkyCompassColors.horizon),
            dim(SkyCompassColors.zenith),
          ],
          <double>[0, 0.12, 0.9],
        ),
    );
    final Paint bar = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = radius * _cell * 0.12;
    for (double y = -1 + _cell / 2; y < 1; y += _cell) {
      for (double x = -1 + _cell / 2; x < 1; x += _cell) {
        final Offset g = Offset(x, y);
        if (g.distance > 0.93) continue;
        final double dop = degreeOfPolarization(g, sun);
        final Offset t = eVectorInDisc(g, sun) * (_cell * 0.42 * dop * radius);
        final Offset at = c + g * radius;
        bar.color = dim(
          SkyCompassColors.sunWhite,
        ).withValues(alpha: 0.25 + 0.6 * dop);
        canvas.drawLine(at - t, at + t, bar);
      }
    }
    if (sun.distance < 1) {
      canvas.drawCircle(
        c + sun * radius,
        radius * 0.045,
        Paint()..color = SkyCompassColors.sunWhite,
      );
    }
  }

  @override
  bool shouldRepaint(_SkyPainter old) =>
      old.sun != sun || old.night != night || old.program != program;
}
