import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'package:jotrockenmitlocken/Pages/ColonyPage/colony_sim.dart';
import 'package:jotrockenmitlocken/l10n/app_localizations.dart';

/// The field's colours, all from the Kataglyphis theme.
class ColonyColors {
  const ColonyColors({
    required this.ground,
    required this.homeScent,
    required this.foodScent,
    required this.ant,
    required this.wall,
  });

  factory ColonyColors.of(ColorScheme s) => ColonyColors(
    ground: s.surfaceContainerHighest,
    homeScent: s.secondary,
    foodScent: s.primary,
    ant: s.onSurface,
    wall: s.onSurfaceVariant,
  );

  final Color ground;
  final Color homeScent;
  final Color foodScent;
  final Color ant;
  final Color wall;
}

/// What the field's colours mean, each swatch drawn as the field draws it.
class ColonyLegend extends StatelessWidget {
  const ColonyLegend({super.key, required this.colors, required this.trails});

  final ColonyColors colors;

  /// Whether the trails are shown, and so named here.
  final bool trails;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final TextStyle? style = Theme.of(context).textTheme.bodySmall?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    Widget item(Widget swatch, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        SizedBox(width: 14, height: 14, child: Center(child: swatch)),
        const SizedBox(width: 6),
        Text(label, style: style),
      ],
    );
    Widget box(Color color) => DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: colors.wall.withValues(alpha: 0.35)),
      ),
      child: const SizedBox(width: 14, height: 10),
    );
    Widget dot(Color color, double size) => DecoratedBox(
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: SizedBox(width: size, height: size),
    );
    return Wrap(
      spacing: 18,
      runSpacing: 8,
      children: <Widget>[
        item(
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: colors.ant, width: 1.5),
            ),
            child: const SizedBox(width: 12, height: 12),
          ),
          l10n.colonyLegendNest,
        ),
        item(dot(colors.foodScent, 12), l10n.colonyLegendFood),
        item(dot(colors.ant, 4), l10n.colonyLegendAnt),
        item(dot(colors.foodScent, 5), l10n.colonyLegendCarrying),
        if (trails) ...<Widget>[
          item(
            box(Color.lerp(colors.ground, colors.homeScent, 0.55)!),
            l10n.colonyLegendHomeTrail,
          ),
          item(
            box(Color.lerp(colors.ground, colors.foodScent, 0.9)!),
            l10n.colonyLegendFoodTrail,
          ),
        ],
        item(box(colors.wall), l10n.colonyLegendWall),
      ],
    );
  }
}

/// Food brought home per [ColonySim.logEvery] steps, over the last [ColonySim.logLength] such spans: it climbs as
/// trails form.
class RateSparkline extends StatelessWidget {
  const RateSparkline({super.key, required this.log, required this.label});

  final List<int> log;
  final String label;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    child: Semantics(
      label: label,
      child: CustomPaint(
        size: const Size(140, 32),
        painter: _SparklinePainter(
          rates: <int>[
            for (int i = 1; i < log.length; i++) log[i] - log[i - 1],
          ],
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    ),
  );
}

class _SparklinePainter extends CustomPainter {
  _SparklinePainter({required this.rates, required this.color});

  final List<int> rates;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (rates.length < 2) return;
    final int top = rates.reduce((int a, int b) => a > b ? a : b);
    final double scale = top == 0 ? 0 : (size.height - 2) / top;
    final double dx = size.width / (rates.length - 1);
    final Path line = Path();
    for (int i = 0; i < rates.length; i++) {
      final Offset p = Offset(i * dx, size.height - 1 - rates[i] * scale);
      i == 0 ? line.moveTo(p.dx, p.dy) : line.lineTo(p.dx, p.dy);
    }
    final Path area = Path.from(line)
      ..lineTo((rates.length - 1) * dx, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(area, Paint()..color = color.withValues(alpha: 0.15));
    canvas.drawPath(
      line,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_SparklinePainter old) =>
      old.color != color || !listEquals(old.rates, rates);
}
