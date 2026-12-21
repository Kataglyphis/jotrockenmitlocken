import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:anthology/Media/Files/file_actions.dart';
import 'package:anthology/Widgets/Scroll/on_screen_tickers.dart';
import 'package:anthology/Pages/Footer/footer.dart';
import 'package:anthology/Pages/content_page.dart';
import 'package:anthology/app_attributes.dart';
import 'package:jotrockenmitlocken/Pages/ColonyPage/colony_sim.dart';
import 'package:jotrockenmitlocken/Widgets/stroke_capture.dart';
import 'package:jotrockenmitlocken/l10n/app_localizations.dart';
import 'package:jotrockenmitlocken/Widgets/key_cap.dart';

const int colonyWidth = 240;
const int colonyHeight = 150;

/// The colony sizes a visitor can pick; the middle one is where the page starts.
const List<int> colonySizes = <int>[200, 600, 1500];

/// A fresh colony of [ants] with two food piles, the same on every visit.
ColonySim newColony({int ants = 600}) =>
    ColonySim(width: colonyWidth, height: colonyHeight, ants: ants)
      ..addFood(40, 30)
      ..addFood(200, 120);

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

/// What a tap or a drag on the field puts down.
enum ColonyTool { food, wall, erase }

/// Writes both scent fields into RGBA pixels over the ground: home scent in secondary, food scent in primary.
Uint8List scentPixels(
  ColonySim sim,
  ColonyColors colors, [
  Uint8List? into,
  bool trails = true,
]) {
  final Uint8List out = into ?? Uint8List(sim.width * sim.height * 4);
  final Color base = colors.ground;
  final Color home = colors.homeScent;
  final Color gold = colors.foodScent;
  int channel(double c) => (c * 255).round().clamp(0, 255);
  final Color wall = colors.wall;
  for (int i = 0; i < sim.width * sim.height; i++) {
    if (sim.walls[i] == 1) {
      out[i * 4] = channel(wall.r);
      out[i * 4 + 1] = channel(wall.g);
      out[i * 4 + 2] = channel(wall.b);
      out[i * 4 + 3] = 255;
      continue;
    }
    final double h = trails ? (sim.homeScent[i] * 1.6).clamp(0.0, 0.55) : 0;
    final double f = trails ? (sim.foodScent[i] * 2.2).clamp(0.0, 0.9) : 0;
    final double b = 1 - h - f * (1 - h);
    out[i * 4] = channel(base.r * b + home.r * h + gold.r * f * (1 - h));
    out[i * 4 + 1] = channel(base.g * b + home.g * h + gold.g * f * (1 - h));
    out[i * 4 + 2] = channel(base.b * b + home.b * h + gold.b * f * (1 - h));
    out[i * 4 + 3] = 255;
  }
  return out;
}

/// "An ant colony": hundreds of ants find food by scent alone; a tap puts down a new pile.
class ColonyPage extends StatefulWidget {
  const ColonyPage({
    super.key,
    required this.appAttributes,
    required this.footer,
  });

  final AppAttributes appAttributes;
  final Footer footer;

  @override
  State<ColonyPage> createState() => _ColonyPageState();
}

class _ColonyPageState extends State<ColonyPage>
    with SingleTickerProviderStateMixin {
  ColonySim _sim = newColony();
  late final Ticker _ticker = createTicker(_tick);
  final Uint8List _pixels = Uint8List(colonyWidth * colonyHeight * 4);
  final ValueNotifier<int> _frame = ValueNotifier<int>(0);
  ui.Image? _scent;
  bool _decoding = false;
  bool _running = false;
  bool _started = false;

  /// Whether some of the field shows; scrolled away, the simulation waits.
  bool _onScreen = true;

  /// Steps of the simulation per frame; the field is still drawn once a frame.
  int _speed = 1;

  ColonyTool _tool = ColonyTool.food;

  /// Whether the field shows the scent trails; off, only ground, walls, food and ants remain.
  bool _trails = true;

  void _setTrails(bool on) {
    setState(() => _trails = on);
    _render();
  }

  /// The field's own layer, which [_savePicture] turns into a PNG.
  final GlobalKey _fieldKey = GlobalKey();

  /// Saves the field as it stands, at twice the screen's resolution, as a PNG.
  Future<void> _savePicture(BuildContext context) async {
    final FileActions actions = FileActionsScope.of(context);
    final RenderRepaintBoundary? boundary =
        _fieldKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return;
    await performFileAction(context, () async {
      final ui.Image image = await boundary.toImage(
        pixelRatio: 2 * MediaQuery.devicePixelRatioOf(context),
      );
      final ByteData? png = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );
      image.dispose();
      if (png == null) throw StateError('The field gave no PNG');
      await actions.saveBytes(
        png.buffer.asUint8List(png.offsetInBytes, png.lengthInBytes),
        'colony.png',
        'image/png',
      );
    });
  }

  /// Where the last wall stroke reached, in field cells; null between strokes.
  Offset? _wallEnd;

  /// Walls along the line from the stroke's last point to [to], every half cell, so a fast drag leaves no gaps.
  void _wallTo(Offset to) {
    final Offset from = _wallEnd ?? to;
    final int n = ((to - from).distance * 2).ceil().clamp(1, 1000);
    for (int k = 1; k <= n; k++) {
      final Offset p = Offset.lerp(from, to, k / n)!;
      if (_tool == ColonyTool.erase) {
        _sim.removeWall(p.dx, p.dy);
      } else {
        _sim.addWall(p.dx, p.dy);
      }
    }
    _wallEnd = to;
    _render();
  }

  /// Whether this page is the shown one; a hidden shell branch keeps its state with its tickers off.
  bool _shown = true;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  static final Map<LogicalKeyboardKey, int> _speedKeys =
      <LogicalKeyboardKey, int>{
        LogicalKeyboardKey.digit1: 1,
        LogicalKeyboardKey.digit2: 2,
        LogicalKeyboardKey.digit4: 4,
      };

  /// The keys [_onKey] answers, for the shortcut sheet.
  List<Shortcut> _shortcuts(AppLocalizations l10n) => <Shortcut>[
    (
      keys: <String>[l10n.keySpace],
      action: '${l10n.colonyRun} / ${l10n.colonyPause}',
    ),
    (keys: <String>['R'], action: l10n.colonyReset),
    (keys: <String>['1', '2', '4'], action: l10n.colonySpeed),
    (
      keys: <String>['W'],
      action: '${l10n.colonyToolFood} / ${l10n.colonyToolWall}',
    ),
    (keys: <String>['E'], action: l10n.colonyToolErase),
    (keys: <String>['T'], action: l10n.colonyTrails),
    (keys: <String>['S'], action: l10n.colonySave),
    (keys: <String>['?'], action: l10n.shortcutsTitle),
  ];

  /// Space, R, 1, 2, 4, W, E, S and ? (see [_shortcuts]), only while the page is shown and nothing focusable has the keys.
  ///
  /// A focused button or text field keeps its own use of the key, and a key with Ctrl, ⌘ or Alt (a browser's reload)
  /// is left alone.
  bool _onKey(KeyEvent event) {
    if (event is! KeyDownEvent || !_shown) return false;
    final HardwareKeyboard keys = HardwareKeyboard.instance;
    if (keys.isControlPressed || keys.isMetaPressed || keys.isAltPressed) {
      return false;
    }
    final FocusNode? focus = FocusManager.instance.primaryFocus;
    if (focus != null && focus is! FocusScopeNode) return false;
    if (event.logicalKey == LogicalKeyboardKey.space) {
      _setRunning(!_running);
      return true;
    }
    if (event.logicalKey == LogicalKeyboardKey.keyR) {
      _reset();
      return true;
    }
    if (event.logicalKey == LogicalKeyboardKey.keyW) {
      setState(
        () => _tool = _tool == ColonyTool.wall
            ? ColonyTool.food
            : ColonyTool.wall,
      );
      return true;
    }
    if (event.character == '?') {
      showShortcuts(context, _shortcuts(AppLocalizations.of(context)!));
      return true;
    }
    if (event.logicalKey == LogicalKeyboardKey.keyE) {
      setState(() => _tool = ColonyTool.erase);
      return true;
    }
    if (event.logicalKey == LogicalKeyboardKey.keyT) {
      _setTrails(!_trails);
      return true;
    }
    if (event.logicalKey == LogicalKeyboardKey.keyS) {
      _savePicture(context);
      return true;
    }
    final int? speed = _speedKeys[event.logicalKey];
    if (speed != null) {
      setState(() => _speed = speed);
      return true;
    }
    return false;
  }

  ColonyColors? _colors;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // A theme switch repaints the scent in the new colours.
    _colors = ColonyColors.of(Theme.of(context).colorScheme);
    if (_started) _render();
    if (!_started) {
      _started = true;
      // Motion only when the visitor has not asked for less.
      _setRunning(!MediaQuery.of(context).disableAnimations);
      _render();
    }
  }

  void _setRunning(bool run) {
    if (run == _running) return;
    setState(() => _running = run);
    _syncTicker();
  }

  void _syncTicker() {
    final bool want = _running && _onScreen;
    if (want && !_ticker.isActive) {
      _ticker.start();
    } else if (!want && _ticker.isActive) {
      _ticker.stop();
    }
  }

  void _tick(Duration _) {
    for (int i = 0; i < _speed; i++) {
      _sim.step();
    }
    _render();
  }

  void _render() {
    if (_decoding) return;
    _decoding = true;
    ui.decodeImageFromPixels(
      scentPixels(_sim, _colors!, _pixels, _trails),
      colonyWidth,
      colonyHeight,
      ui.PixelFormat.rgba8888,
      (ui.Image image) {
        _decoding = false;
        if (!mounted) {
          image.dispose();
          return;
        }
        _scent?.dispose();
        _scent = image;
        _frame.value++;
      },
    );
  }

  void _reset() {
    setState(() => _sim = newColony(ants: _sim.antCount));
    _render();
  }

  void _resize(int ants) {
    setState(() => _sim = newColony(ants: ants));
    _render();
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    _ticker.dispose();
    _scent?.dispose();
    _frame.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final TextTheme text = Theme.of(context).textTheme;
    _shown = TickerMode.valuesOf(context).enabled;
    return ContentPage(
      appAttributes: widget.appAttributes,
      footer: widget.footer,
      title: l10n.colonyTitle,
      intro: l10n.colonyIntro(_sim.antCount),
      builder: (BuildContext context, bool _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: OnScreenTickers(
              onChanged: (bool onScreen) {
                _onScreen = onScreen;
                _syncTicker();
              },
              child: AspectRatio(
                aspectRatio: colonyWidth / colonyHeight,
                child: LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints c) {
                    Offset cell(Offset local) => Offset(
                      local.dx / c.maxWidth * colonyWidth,
                      local.dy / c.maxHeight * colonyHeight,
                    );
                    final Widget field = GestureDetector(
                      onTapUp: (TapUpDetails d) {
                        final Offset at = cell(d.localPosition);
                        if (_tool == ColonyTool.food) {
                          _sim.addFood(at.dx, at.dy);
                          _render();
                        } else {
                          _wallEnd = null;
                          _wallTo(at);
                        }
                      },
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: RepaintBoundary(
                          key: _fieldKey,
                          child: CustomPaint(
                            size: Size.infinite,
                            painter: _ColonyPainter(
                              sim: _sim,
                              scent: () => _scent,
                              colors: _colors!,
                              repaint: _frame,
                            ),
                          ),
                        ),
                      ),
                    );
                    return Semantics(
                      label: l10n.colonyFieldLabel,
                      // Only while walls are drawn or erased does a drag on the field belong to it, not to the page's scroll.
                      child: _tool != ColonyTool.food
                          ? StrokeCapture(
                              onStart: (Offset p) {
                                _wallEnd = null;
                                _wallTo(cell(p));
                              },
                              onUpdate: (Offset p) => _wallTo(cell(p)),
                              child: field,
                            )
                          : field,
                    );
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          _Legend(colors: _colors!, trails: _trails),
          const SizedBox(height: 16),
          Wrap(
            spacing: 16,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Tooltip(
                message: l10n.keyShortcut(l10n.keySpace),
                child: FilledButton.icon(
                  onPressed: () => _setRunning(!_running),
                  icon: Icon(_running ? Icons.pause : Icons.play_arrow),
                  label: Text(_running ? l10n.colonyPause : l10n.colonyRun),
                ),
              ),
              Tooltip(
                message: l10n.keyShortcut('R'),
                child: OutlinedButton.icon(
                  onPressed: _reset,
                  icon: const Icon(Icons.restart_alt),
                  label: Text(l10n.colonyReset),
                ),
              ),
              Semantics(
                container: true,
                label: l10n.colonySpeed,
                child: SegmentedButton<int>(
                  showSelectedIcon: false,
                  segments: <ButtonSegment<int>>[
                    for (final int speed in const <int>[1, 2, 4])
                      ButtonSegment<int>(
                        value: speed,
                        label: Text('$speed×'),
                        tooltip: l10n.keyShortcut('$speed'),
                      ),
                  ],
                  selected: <int>{_speed},
                  onSelectionChanged: (Set<int> s) =>
                      setState(() => _speed = s.first),
                ),
              ),
              Semantics(
                container: true,
                label: l10n.colonyTool,
                child: SegmentedButton<ColonyTool>(
                  showSelectedIcon: false,
                  segments: <ButtonSegment<ColonyTool>>[
                    ButtonSegment<ColonyTool>(
                      value: ColonyTool.food,
                      icon: const Icon(Icons.grain, size: 18),
                      label: Text(l10n.colonyToolFood),
                      tooltip: l10n.keyShortcut('W'),
                    ),
                    ButtonSegment<ColonyTool>(
                      value: ColonyTool.wall,
                      icon: const Icon(Icons.draw_outlined, size: 18),
                      label: Text(l10n.colonyToolWall),
                      tooltip: l10n.keyShortcut('W'),
                    ),
                    ButtonSegment<ColonyTool>(
                      value: ColonyTool.erase,
                      icon: const Icon(Icons.layers_clear_outlined, size: 18),
                      label: Text(l10n.colonyToolErase),
                      tooltip: l10n.keyShortcut('E'),
                    ),
                  ],
                  selected: <ColonyTool>{_tool},
                  onSelectionChanged: (Set<ColonyTool> s) =>
                      setState(() => _tool = s.first),
                ),
              ),
              Tooltip(
                message: l10n.keyShortcut('T'),
                child: FilterChip(
                  avatar: const Icon(Icons.blur_on, size: 18),
                  label: Text(l10n.colonyTrails),
                  selected: _trails,
                  showCheckmark: false,
                  onSelected: _setTrails,
                ),
              ),
              Tooltip(
                message: l10n.keyShortcut('S'),
                child: TextButton.icon(
                  onPressed: () => _savePicture(context),
                  icon: const Icon(Icons.image_outlined),
                  label: Text(l10n.colonySave),
                ),
              ),
              // A phone has no keyboard to use them with.
              if (MediaQuery.sizeOf(context).width >= 600)
                IconButton(
                  onPressed: () => showShortcuts(context, _shortcuts(l10n)),
                  icon: const Icon(Icons.keyboard_outlined),
                  tooltip: '${l10n.shortcutsTitle} (?)',
                ),
              Semantics(
                container: true,
                label: l10n.colonyAnts,
                child: SegmentedButton<int>(
                  showSelectedIcon: false,
                  segments: <ButtonSegment<int>>[
                    for (final int ants in colonySizes)
                      ButtonSegment<int>(
                        value: ants,
                        icon: const Icon(Icons.bug_report_outlined, size: 16),
                        label: Text('$ants'),
                        tooltip: l10n.colonyAnts,
                      ),
                  ],
                  selected: <int>{_sim.antCount},
                  // A new size starts a new colony; the old trails belong to the old one.
                  onSelectionChanged: (Set<int> s) => _resize(s.first),
                ),
              ),
              ValueListenableBuilder<int>(
                valueListenable: _frame,
                // A Wrap, so large text puts the sparkline under the count on a narrow phone.
                builder: (BuildContext context, int _, Widget? _) => Wrap(
                  spacing: 14,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Text(
                      l10n.colonyDelivered(_sim.delivered),
                      style: text.titleMedium,
                    ),
                    if (_sim.deliveredLog.length > 2) ...<Widget>[
                      _RateSparkline(
                        log: _sim.deliveredLog,
                        label: l10n.colonyRate(
                          ColonySim.logEvery,
                          _sim.deliveredLog.last -
                              _sim.deliveredLog[_sim.deliveredLog.length - 2],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Text(
              l10n.colonyCataglyphis,
              style: text.bodyMedium?.copyWith(height: 1.55),
            ),
          ),
        ],
      ),
    );
  }
}

class _ColonyPainter extends CustomPainter {
  _ColonyPainter({
    required this.sim,
    required this.scent,
    required this.colors,
    required Listenable repaint,
  }) : super(repaint: repaint);

  final ColonySim sim;
  final ui.Image? Function() scent;
  final ColonyColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final double sx = size.width / sim.width;
    final double sy = size.height / sim.height;
    final ui.Image? image = scent();
    if (image == null) {
      canvas.drawRect(Offset.zero & size, Paint()..color = colors.ground);
    } else {
      paintImage(
        canvas: canvas,
        rect: Offset.zero & size,
        image: image,
        fit: BoxFit.fill,
        filterQuality: FilterQuality.medium,
      );
    }
    final Paint ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = colors.ant;
    canvas.drawCircle(
      Offset(sim.nestX * sx, sim.nestY * sy),
      ColonySim.nestRadius * sx,
      ring,
    );
    final Paint pile = Paint()..color = colors.foodScent;
    for (final FoodSource f in sim.food) {
      final double r =
          FoodSource.radius * sx * (0.5 + 0.5 * (f.amount / 3000).clamp(0, 1));
      canvas.drawCircle(Offset(f.x * sx, f.y * sy), r, pile);
    }
    final int n = sim.antCount;
    final Float32List searching = Float32List(n * 2);
    final Float32List carrying = Float32List(n * 2);
    int s = 0, c = 0;
    for (int i = 0; i < n; i++) {
      if (sim.carrying[i] == 1) {
        carrying[c++] = sim.x[i] * sx;
        carrying[c++] = sim.y[i] * sy;
      } else {
        searching[s++] = sim.x[i] * sx;
        searching[s++] = sim.y[i] * sy;
      }
    }
    final double dot = (sx * 1.2).clamp(2.0, 4.0);
    canvas.drawRawPoints(
      ui.PointMode.points,
      Float32List.sublistView(searching, 0, s),
      Paint()
        ..color = colors.ant
        ..strokeWidth = dot
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawRawPoints(
      ui.PointMode.points,
      Float32List.sublistView(carrying, 0, c),
      Paint()
        ..color = colors.foodScent
        ..strokeWidth = dot + 1
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_ColonyPainter old) =>
      old.sim != sim || old.colors != colors;
}

/// What the field's colours mean, each swatch drawn as the field draws it.
class _Legend extends StatelessWidget {
  const _Legend({required this.colors, required this.trails});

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
class _RateSparkline extends StatelessWidget {
  const _RateSparkline({required this.log, required this.label});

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
