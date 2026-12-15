import 'dart:convert';
import 'dart:io' as io;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:jotrockenmitlocken/Pages/DigitPage/digit_net.dart';
import 'package:jotrockenmitlocken/Pages/DigitPage/digit_page.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'the Dart port gives numpy\'s logits on one MNIST digit per class',
    () async {
      final (DigitNet net, double accuracy) = await loadDigitNet();
      expect(accuracy, greaterThan(0.96));
      expect(net.hiddenSize, 64);
      final List<dynamic> samples =
          jsonDecode(
                io.File('test/fixtures/digit_samples.json').readAsStringSync(),
              )
              as List<dynamic>;
      expect(samples, hasLength(10));
      for (final dynamic s in samples) {
        final Map<String, dynamic> sample = s as Map<String, dynamic>;
        final Float32List image = Float32List.fromList(<double>[
          for (final dynamic p in sample['pixels'] as List<dynamic>)
            (p as int) / 255,
        ]);
        final DigitReading r = net.read(image);
        final List<dynamic> expected = sample['logits'] as List<dynamic>;
        for (int i = 0; i < 10; i++) {
          expect(r.logits[i], closeTo((expected[i] as num).toDouble(), 2e-3));
        }
        expect(r.probabilities.reduce((a, b) => a + b), closeTo(1, 1e-5));
      }
    },
    testOn: 'vm',
  );

  test('a file that is not a DGT1 model is refused', () {
    expect(
      () => DigitNet.parse(
        ByteData.sublistView(Uint8List.fromList(<int>[1, 2, 3, 4])),
      ),
      throwsFormatException,
    );
  });

  test('nothing drawn gives no image', () {
    expect(strokesToMnist(<List<Offset>>[]), isNull);
  });

  test('a stroke is scaled to a 20 pixel box and centred by its mass', () {
    // A short vertical bar in the top-left corner of the pad.
    final Float32List image = strokesToMnist(<List<Offset>>[
      <Offset>[const Offset(0.1, 0.1), const Offset(0.1, 0.3)],
    ])!;
    double mass = 0, mx = 0, my = 0;
    int top = 28, bottom = -1;
    for (int y = 0; y < 28; y++) {
      for (int x = 0; x < 28; x++) {
        final double v = image[y * 28 + x];
        mass += v;
        mx += v * (x + 0.5);
        my += v * (y + 0.5);
        if (v > 0.2) {
          if (y < top) top = y;
          if (y > bottom) bottom = y;
        }
      }
    }
    expect(mx / mass, closeTo(14, 0.6));
    expect(my / mass, closeTo(14, 0.6));
    expect(bottom - top + 1, inInclusiveRange(18, 21));
  });

  test('a drawn one is read as a one', () async {
    final (DigitNet net, _) = await loadDigitNet();
    final Float32List image = strokesToMnist(<List<Offset>>[
      <Offset>[for (double y = 0.15; y <= 0.85; y += 0.05) Offset(0.5, y)],
    ])!;
    expect(net.read(image).digit, 1);
  }, testOn: 'vm');

  test('centreOfMassShift leaves an empty image alone', () {
    final Float32List empty = Float32List(784);
    expect(centreOfMassShift(empty), same(empty));
  });

  test('every example the page draws is read as its digit', () async {
    final (DigitNet net, _) = await loadDigitNet();
    for (final (int digit, List<List<Offset>> strokes) in sampleDigits) {
      final Float32List image = strokesToMnist(strokes)!;
      expect(net.read(image).digit, digit, reason: 'example $digit');
    }
  }, testOn: 'vm');
}
