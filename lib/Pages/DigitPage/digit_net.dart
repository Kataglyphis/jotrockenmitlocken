import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show Offset;

/// One dense layer with int8 weights and a per-layer scale, as `scripts/train_digit_model.py` writes it.
class DenseLayer {
  DenseLayer(this.inputs, this.outputs, this.scale, this.weights, this.bias);

  final int inputs;
  final int outputs;
  final double scale;

  /// Row-major, outputs x inputs.
  final Int8List weights;
  final Float32List bias;

  Float32List apply(Float32List x, {required bool relu}) {
    final Float32List y = Float32List(outputs);
    for (int o = 0; o < outputs; o++) {
      double sum = 0;
      final int row = o * inputs;
      for (int i = 0; i < inputs; i++) {
        sum += weights[row + i] * x[i];
      }
      final double v = sum * scale + bias[o];
      y[o] = relu && v < 0 ? 0 : v;
    }
    return y;
  }
}

/// Everything one forward pass produces, so the page can show the hidden layer too.
typedef DigitReading = ({
  Float32List input,
  Float32List hidden,
  Float32List logits,
  Float32List probabilities,
  int digit,
});

/// The 784-64-10 perceptron the home page lets a visitor draw for; inference in plain Dart.
class DigitNet {
  DigitNet(this.layers);

  /// Parses `assets/models/digit_mlp.bin`; throws [FormatException] on anything else.
  factory DigitNet.parse(ByteData data) {
    if (data.lengthInBytes < 4 ||
        String.fromCharCodes(data.buffer.asUint8List(data.offsetInBytes, 4)) !=
            'DGT1') {
      throw const FormatException('not a DGT1 digit model');
    }
    final List<DenseLayer> layers = <DenseLayer>[];
    int at = 4;
    while (at < data.lengthInBytes) {
      final int inputs = data.getUint16(at, Endian.little);
      final int outputs = data.getUint16(at + 2, Endian.little);
      final double scale = data.getFloat32(at + 4, Endian.little);
      at += 8;
      final int n = inputs * outputs;
      final Int8List w = Int8List.fromList(
        data.buffer.asInt8List(data.offsetInBytes + at, n),
      );
      at += n;
      final Float32List b = Float32List(outputs);
      for (int o = 0; o < outputs; o++) {
        b[o] = data.getFloat32(at + o * 4, Endian.little);
      }
      at += outputs * 4;
      layers.add(DenseLayer(inputs, outputs, scale, w, b));
    }
    if (layers.length != 2 ||
        layers.first.inputs != 784 ||
        layers.last.outputs != 10 ||
        layers.first.outputs != layers.last.inputs) {
      throw const FormatException('expected a 784-h-10 net');
    }
    return DigitNet(layers);
  }

  final List<DenseLayer> layers;

  int get hiddenSize => layers.first.outputs;

  /// Reads a 28x28 image, ink 1 and background 0, row by row.
  DigitReading read(Float32List image) {
    final Float32List hidden = layers.first.apply(image, relu: true);
    final Float32List logits = layers.last.apply(hidden, relu: false);
    final double top = logits.reduce(math.max);
    final Float32List p = Float32List(10);
    double sum = 0;
    for (int i = 0; i < 10; i++) {
      p[i] = math.exp(logits[i] - top);
      sum += p[i];
    }
    int digit = 0;
    for (int i = 0; i < 10; i++) {
      p[i] /= sum;
      if (p[i] > p[digit]) digit = i;
    }
    return (
      input: image,
      hidden: hidden,
      logits: logits,
      probabilities: p,
      digit: digit,
    );
  }
}

/// Turns strokes on a unit square into an MNIST-like 28x28 image, or null when nothing is drawn.
/// As MNIST was made: the ink's box scaled to fit 20 pixels, then centred on its centre of mass.
Float32List? strokesToMnist(List<List<Offset>> strokes) {
  const int n = 112;
  const double radius = n * 0.045;
  final Float32List canvas = Float32List(n * n);
  void stamp(Offset c) {
    final int x0 = math.max(0, (c.dx - radius - 1).floor());
    final int x1 = math.min(n - 1, (c.dx + radius + 1).ceil());
    final int y0 = math.max(0, (c.dy - radius - 1).floor());
    final int y1 = math.min(n - 1, (c.dy + radius + 1).ceil());
    for (int y = y0; y <= y1; y++) {
      for (int x = x0; x <= x1; x++) {
        final double d = (Offset(x + 0.5, y + 0.5) - c).distance;
        final double v = (radius + 0.5 - d).clamp(0.0, 1.0);
        if (v > canvas[y * n + x]) canvas[y * n + x] = v;
      }
    }
  }

  for (final List<Offset> stroke in strokes) {
    for (int i = 0; i < stroke.length; i++) {
      final Offset a = stroke[i] * n.toDouble();
      final Offset b =
          (i + 1 < stroke.length ? stroke[i + 1] : stroke[i]) * n.toDouble();
      final int steps = math.max(1, (b - a).distance.ceil());
      for (int s = 0; s <= steps; s++) {
        stamp(Offset.lerp(a, b, s / steps)!);
      }
    }
  }

  int minX = n, minY = n, maxX = -1, maxY = -1;
  for (int y = 0; y < n; y++) {
    for (int x = 0; x < n; x++) {
      if (canvas[y * n + x] > 0.05) {
        minX = math.min(minX, x);
        maxX = math.max(maxX, x);
        minY = math.min(minY, y);
        maxY = math.max(maxY, y);
      }
    }
  }
  if (maxX < 0) return null;

  final double side = math.max(maxX - minX + 1, maxY - minY + 1).toDouble();
  final double f = 20 / side;
  final double ox = 14 - (minX + maxX + 1) / 2 * f;
  final double oy = 14 - (minY + maxY + 1) / 2 * f;
  final Float32List small = Float32List(28 * 28);
  const int ss = 4;
  for (int y = 0; y < 28; y++) {
    for (int x = 0; x < 28; x++) {
      double sum = 0;
      for (int sy = 0; sy < ss; sy++) {
        for (int sx = 0; sx < ss; sx++) {
          final int cx = ((x + (sx + 0.5) / ss - ox) / f).floor();
          final int cy = ((y + (sy + 0.5) / ss - oy) / f).floor();
          if (cx >= 0 && cx < n && cy >= 0 && cy < n) {
            sum += canvas[cy * n + cx];
          }
        }
      }
      small[y * 28 + x] = sum / (ss * ss);
    }
  }
  return centreOfMassShift(small);
}

/// Shifts a 28x28 image by whole pixels so its centre of mass sits at the centre, as MNIST's digits do.
Float32List centreOfMassShift(Float32List image) {
  double mass = 0, mx = 0, my = 0;
  for (int y = 0; y < 28; y++) {
    for (int x = 0; x < 28; x++) {
      final double v = image[y * 28 + x];
      mass += v;
      mx += v * (x + 0.5);
      my += v * (y + 0.5);
    }
  }
  if (mass == 0) return image;
  final int dx = (14 - mx / mass).round();
  final int dy = (14 - my / mass).round();
  final Float32List out = Float32List(28 * 28);
  for (int y = 0; y < 28; y++) {
    for (int x = 0; x < 28; x++) {
      final int sx = x - dx, sy = y - dy;
      if (sx >= 0 && sx < 28 && sy >= 0 && sy < 28) {
        out[y * 28 + x] = image[sy * 28 + sx];
      }
    }
  }
  return out;
}
