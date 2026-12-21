import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:anthology/Licenses/bundled_licenses.dart';
import 'package:anthology/Pages/Footer/footer.dart';
import 'package:anthology/Pages/content_page.dart';
import 'package:anthology/app_attributes.dart';
import 'package:jotrockenmitlocken/Pages/DigitPage/digit_challenge.dart';
import 'package:jotrockenmitlocken/Pages/DigitPage/digit_net.dart';
import 'package:jotrockenmitlocken/Widgets/key_cap.dart';
import 'package:jotrockenmitlocken/Widgets/stroke_capture.dart';
import 'package:jotrockenmitlocken/l10n/app_localizations.dart';

const String digitModelPath = 'assets/models/digit_mlp.bin';
const String digitModelInfoPath = 'assets/models/digit_mlp.json';

/// The MNIST attribution the trained weights carry (CC BY-SA 3.0).
const String mnistNoticePath = 'assets/licenses/mnist-notice.txt';

/// Adds the MNIST notice to [LicenseRegistry], under the name the licences page lists.
void registerMnistLicense() {
  registerAssetLicense(const <String>[
    'MNIST (digit net weights)',
  ], mnistNoticePath);
}

/// The net and its measured test accuracy, read from the bundle.
Future<(DigitNet, double)> loadDigitNet([AssetBundle? bundle]) async {
  final AssetBundle b = bundle ?? rootBundle;
  final DigitNet net = DigitNet.parse(await b.load(digitModelPath));
  final Map<String, dynamic> info =
      jsonDecode(await b.loadString(digitModelInfoPath))
          as Map<String, dynamic>;
  return (net, (info['int8TestAccuracy'] as num).toDouble());
}

/// Digits to draw for the visitor, in pad coordinates; also how a keyboard or screen-reader user tries the net.
const List<(int, List<List<Offset>>)> sampleDigits =
    <(int, List<List<Offset>>)>[
      (
        7,
        <List<Offset>>[
          <Offset>[Offset(0.25, 0.2), Offset(0.75, 0.2), Offset(0.45, 0.85)],
        ],
      ),
      (
        1,
        <List<Offset>>[
          <Offset>[Offset(0.42, 0.25), Offset(0.52, 0.15), Offset(0.52, 0.85)],
        ],
      ),
      (
        4,
        <List<Offset>>[
          <Offset>[Offset(0.55, 0.15), Offset(0.25, 0.6), Offset(0.78, 0.6)],
          <Offset>[Offset(0.62, 0.35), Offset(0.62, 0.88)],
        ],
      ),
      (
        0,
        <List<Offset>>[
          <Offset>[
            Offset(0.5, 0.15),
            Offset(0.32, 0.25),
            Offset(0.27, 0.5),
            Offset(0.32, 0.75),
            Offset(0.5, 0.85),
            Offset(0.68, 0.75),
            Offset(0.73, 0.5),
            Offset(0.68, 0.25),
            Offset(0.5, 0.15),
          ],
        ],
      ),
    ];

/// "Artificial neurons are almost magic", to try: draw a digit and watch a small net read it, in the browser.
class DigitPage extends StatefulWidget {
  const DigitPage({
    super.key,
    required this.appAttributes,
    required this.footer,
  });

  final AppAttributes appAttributes;
  final Footer footer;

  @override
  State<DigitPage> createState() => _DigitPageState();
}

class _DigitPageState extends State<DigitPage> {
  late final Future<(DigitNet, double)> _net = loadDigitNet();
  final List<List<Offset>> _strokes = <List<Offset>>[];
  DigitReading? _reading;
  int _nextSample = 0;
  DigitNet? _loaded;
  bool _shown = true;

  /// The game, while it runs.
  DigitChallenge? _challenge;

  /// Whether the pad holds an example, until it is cleared; the game does not score it, nor what is drawn over it.
  bool _example = false;

  /// Clears the pad and asks for the next digit.
  void _nextDigit() => setState(() {
    _strokes.clear();
    _reading = null;
    _example = false;
    _challenge?.next();
  });

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  // Ctrl+Z or ⌘Z takes back a stroke, Delete or Backspace clears the pad and ? lists the keys, only while this page is shown and no text field (the palette's) has the keys.
  bool _onKey(KeyEvent event) {
    final DigitNet? net = _loaded;
    if (event is! KeyDownEvent || !_shown || net == null) return false;
    final BuildContext? focused = FocusManager.instance.primaryFocus?.context;
    if (focused != null &&
        focused.findAncestorWidgetOfExactType<EditableText>() != null) {
      return false;
    }
    final HardwareKeyboard keys = HardwareKeyboard.instance;
    final bool command = keys.isControlPressed || keys.isMetaPressed;
    if (!command && event.character == '?') {
      _showShortcuts();
      return true;
    }
    if (_strokes.isEmpty) return false;
    final LogicalKeyboardKey key = event.logicalKey;
    if (command && key == LogicalKeyboardKey.keyZ) {
      _undo(net);
      return true;
    }
    if (!command &&
        !keys.isAltPressed &&
        (key == LogicalKeyboardKey.delete ||
            key == LogicalKeyboardKey.backspace)) {
      _clear();
      return true;
    }
    return false;
  }

  /// Ctrl+Z, or ⌘Z on Apple devices, as the Undo button's tooltip and the shortcut sheet name it.
  String _undoKeys() => switch (Theme.of(context).platform) {
    TargetPlatform.macOS || TargetPlatform.iOS => '⌘Z',
    _ => 'Ctrl+Z',
  };

  void _showShortcuts() {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    showShortcuts(context, <Shortcut>[
      (keys: <String>[_undoKeys()], action: l10n.neuronsUndo),
      (keys: <String>[l10n.keyDelete, '⌫'], action: l10n.neuronsClear),
      (keys: <String>['?'], action: l10n.shortcutsTitle),
    ]);
  }

  void _clear() => setState(() {
    _strokes.clear();
    _reading = null;
    _example = false;
  });

  void _undo(DigitNet net) {
    _strokes.removeLast();
    if (_strokes.isEmpty) {
      setState(() {
        _reading = null;
        _example = false;
      });
    } else {
      _update(net);
    }
  }

  /// Reads the pad; in the game a reading scores unless an example is on the pad.
  void _update(DigitNet net) {
    final Float32List? image = strokesToMnist(_strokes);
    setState(() {
      _reading = image == null ? null : net.read(image);
      if (!_example) _challenge?.check(_reading);
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final String locale = Localizations.localeOf(context).toString();
    // A hidden shell branch keeps its state with its tickers off.
    _shown = TickerMode.valuesOf(context).enabled;
    return FutureBuilder<(DigitNet, double)>(
      future: _net,
      builder: (BuildContext context, AsyncSnapshot<(DigitNet, double)> snap) {
        return ContentPage(
          appAttributes: widget.appAttributes,
          footer: widget.footer,
          title: l10n.neuronsTitle,
          intro: snap.hasData
              ? l10n.neuronsIntro(
                  NumberFormat.decimalPercentPattern(
                    locale: locale,
                    decimalDigits: 1,
                  ).format(snap.requireData.$2),
                )
              : null,
          builder: (BuildContext context, bool wide) {
            final Widget body;
            if (snap.hasData) {
              final DigitNet net = snap.requireData.$1;
              _loaded = net;
              final Widget drawing = _DrawingPad(
                strokes: _strokes,
                hint: l10n.neuronsDrawHere,
                onChanged: () => _update(net),
                undoLabel: l10n.neuronsUndo,
                undoKeys: _undoKeys(),
                onUndo: () => _undo(net),
                onShortcuts: _showShortcuts,
                clearLabel: l10n.neuronsClear,
                onClear: _clear,
                sampleLabel: l10n.neuronsSample,
                onSample: () {
                  final (_, List<List<Offset>> sample) =
                      sampleDigits[_nextSample++ % sampleDigits.length];
                  _strokes
                    ..clear()
                    ..addAll(sample.map((List<Offset> s) => s.toList()));
                  _example = true;
                  _update(net);
                },
              );
              final Widget insight = _Insight(
                reading: _reading,
                hiddenSize: net.hiddenSize,
                compact: !wide,
              );
              final DigitChallenge? challenge = _challenge;
              body = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (challenge != null)
                    ChallengeBar(
                      challenge: challenge,
                      onNext: _nextDigit,
                      onStop: () => setState(() => _challenge = null),
                    )
                  else
                    OutlinedButton.icon(
                      onPressed: () => setState(() {
                        _strokes.clear();
                        _reading = null;
                        _example = false;
                        _challenge = DigitChallenge();
                      }),
                      icon: const Icon(Icons.emoji_events_outlined),
                      label: Text(l10n.neuronsChallenge),
                    ),
                  const SizedBox(height: 20),
                  if (wide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        SizedBox(width: 340, child: drawing),
                        const SizedBox(width: 48),
                        Expanded(child: insight),
                      ],
                    )
                  else ...<Widget>[
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 380),
                      child: drawing,
                    ),
                    const SizedBox(height: 24),
                    insight,
                  ],
                ],
              );
            } else if (snap.hasError) {
              body = Text(l10n.neuronsLoadError(snap.error.toString()));
            } else {
              body = const Center(child: CircularProgressIndicator());
            }
            return body;
          },
        );
      },
    );
  }
}

class _DrawingPad extends StatelessWidget {
  const _DrawingPad({
    required this.strokes,
    required this.hint,
    required this.onChanged,
    required this.undoLabel,
    required this.undoKeys,
    required this.onUndo,
    required this.onShortcuts,
    required this.clearLabel,
    required this.onClear,
    required this.sampleLabel,
    required this.onSample,
  });

  final List<List<Offset>> strokes;
  final String hint;
  final VoidCallback onChanged;
  final String undoLabel;
  final VoidCallback onUndo;
  final String clearLabel;
  final VoidCallback onClear;
  final String sampleLabel;
  final String undoKeys;
  final VoidCallback onShortcuts;
  final VoidCallback onSample;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        AspectRatio(
          aspectRatio: 1,
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints c) {
              final double side = c.maxWidth;
              Offset unit(Offset p) => Offset(
                (p.dx / side).clamp(0.0, 1.0),
                (p.dy / side).clamp(0.0, 1.0),
              );
              return Semantics(
                label: hint,
                child: StrokeCapture(
                  onStart: (Offset p) {
                    strokes.add(<Offset>[unit(p)]);
                    onChanged();
                  },
                  onUpdate: (Offset p) {
                    strokes.last.add(unit(p));
                    onChanged();
                  },
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    child: CustomPaint(
                      painter: _StrokePainter(strokes, scheme.onSurface),
                      child: strokes.isEmpty
                          ? Center(
                              child: Text(
                                hint,
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(color: scheme.onSurfaceVariant),
                              ),
                            )
                          : null,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: <Widget>[
            Tooltip(
              message: l10n.keyShortcut(undoKeys),
              child: OutlinedButton.icon(
                onPressed: strokes.isEmpty ? null : onUndo,
                icon: const Icon(Icons.undo),
                label: Text(undoLabel),
              ),
            ),
            Tooltip(
              message: l10n.keyShortcut(l10n.keyDelete),
              child: OutlinedButton.icon(
                onPressed: onClear,
                icon: const Icon(Icons.restart_alt),
                label: Text(clearLabel),
              ),
            ),
            TextButton.icon(
              onPressed: onSample,
              icon: const Icon(Icons.auto_fix_high_outlined),
              label: Text(sampleLabel),
            ),
            // A phone has no keyboard to use them with.
            if (MediaQuery.sizeOf(context).width >= 600)
              IconButton(
                onPressed: onShortcuts,
                icon: const Icon(Icons.keyboard_outlined),
                tooltip: '${l10n.shortcutsTitle} (?)',
              ),
          ],
        ),
      ],
    );
  }
}

class _StrokePainter extends CustomPainter {
  _StrokePainter(this.strokes, this.ink);

  final List<List<Offset>> strokes;

  /// The theme's on-surface colour.
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint pen = Paint()
      ..color = ink
      ..strokeWidth = size.width * 0.075
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (final List<Offset> stroke in strokes) {
      final Path path = Path()
        ..moveTo(stroke.first.dx * size.width, stroke.first.dy * size.height);
      for (final Offset p in stroke.skip(1)) {
        path.lineTo(p.dx * size.width, p.dy * size.height);
      }
      if (stroke.length == 1) {
        path.lineTo(
          stroke.first.dx * size.width + 0.1,
          stroke.first.dy * size.height,
        );
      }
      canvas.drawPath(path, pen);
    }
  }

  // The strokes grow in place, so an old painter cannot tell what changed.
  @override
  bool shouldRepaint(_StrokePainter old) => true;
}

/// What the net sees, its hidden layer, and its answer with every digit's probability.
class _Insight extends StatelessWidget {
  const _Insight({
    required this.reading,
    required this.hiddenSize,
    required this.compact,
  });

  final DigitReading? reading;
  final int hiddenSize;

  /// A narrow screen: the answer first, right under the pad, and smaller grids.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final DigitReading? r = reading;
    final NumberFormat pct = NumberFormat.percentPattern(
      Localizations.localeOf(context).toString(),
    );
    Widget labelled(String label, Widget child) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label, style: text.titleMedium),
        const SizedBox(height: 8),
        child,
      ],
    );
    final double grid = compact ? 112 : 140;
    final Widget sees = labelled(
      l10n.neuronsSees,
      SizedBox.square(
        dimension: grid,
        child: CustomPaint(
          painter: _GridPainter(
            values: r?.input,
            columns: 28,
            low: scheme.surfaceContainerHigh,
            high: scheme.onSurface,
          ),
        ),
      ),
    );
    final Widget hidden = labelled(
      l10n.neuronsHidden(hiddenSize),
      SizedBox.square(
        dimension: grid,
        child: CustomPaint(
          painter: _GridPainter(
            values: r?.hidden,
            columns: 8,
            gap: 2,
            low: scheme.surfaceContainerHigh,
            high: scheme.primary,
          ),
        ),
      ),
    );
    final Widget guess = SizedBox(
      width: 300,
      child: labelled(
        l10n.neuronsGuess,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Semantics(
              liveRegion: true,
              label: r == null
                  ? l10n.neuronsNothingYet
                  : l10n.neuronsReads(
                      r.digit,
                      pct.format(r.probabilities[r.digit]),
                    ),
              excludeSemantics: true,
              child: Text(
                r == null ? '?' : '${r.digit}',
                style: text.displayLarge?.copyWith(
                  fontSize: 96,
                  fontWeight: FontWeight.w800,
                  color: scheme.primary,
                ),
              ),
            ),
            for (int d = 0; d < 10; d++)
              _ProbabilityRow(
                digit: d,
                probability: r?.probabilities[d] ?? 0,
                best: r?.digit == d,
                format: pct,
              ),
          ],
        ),
      ),
    );
    return Wrap(
      spacing: compact ? 24 : 40,
      runSpacing: 32,
      children: compact
          ? <Widget>[guess, sees, hidden]
          : <Widget>[sees, hidden, guess],
    );
  }
}

class _ProbabilityRow extends StatelessWidget {
  const _ProbabilityRow({
    required this.digit,
    required this.probability,
    required this.best,
    required this.format,
  });

  final int digit;
  final double probability;
  final bool best;
  final NumberFormat format;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: <Widget>[
          SizedBox(width: 20, child: Text('$digit', style: text.bodyLarge)),
          Expanded(
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints c) => Container(
                height: 10,
                alignment: AlignmentDirectional.centerStart,
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  width: c.maxWidth * probability,
                  decoration: BoxDecoration(
                    color: best ? scheme.primary : scheme.outline,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            width: 52,
            child: Text(
              format.format(probability),
              textAlign: TextAlign.end,
              style: text.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

/// Values in 0..1 (or any non-negative range, normalised to its maximum) as a square grid of cells.
class _GridPainter extends CustomPainter {
  _GridPainter({
    required this.values,
    required this.columns,
    required this.low,
    required this.high,
    this.gap = 0,
  });

  final Float32List? values;
  final int columns;
  final Color low;
  final Color high;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final Float32List? v = values;
    final int rows = columns;
    final double cell = size.width / columns;
    double top = 0;
    if (v != null) {
      for (final double x in v) {
        if (x > top) top = x;
      }
    }
    final Paint paint = Paint();
    for (int y = 0; y < rows; y++) {
      for (int x = 0; x < columns; x++) {
        final int i = y * columns + x;
        final double t = v == null || top == 0 || i >= v.length
            ? 0
            : (v[i] / top).clamp(0.0, 1.0);
        paint.color = Color.lerp(low, high, t)!;
        canvas.drawRect(
          Rect.fromLTWH(
            x * cell + gap / 2,
            y * cell + gap / 2,
            cell - gap,
            cell - gap,
          ),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_GridPainter old) =>
      old.values != values || old.low != low || old.high != high;
}
