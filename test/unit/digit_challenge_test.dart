import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:jotrockenmitlocken/Pages/DigitPage/digit_challenge.dart';
import 'package:jotrockenmitlocken/Pages/DigitPage/digit_net.dart';

DigitReading _read(int digit, double p) {
  final Float32List probabilities = Float32List(10)..[digit] = p;
  return (
    input: Float32List(0),
    hidden: Float32List(0),
    logits: Float32List(0),
    probabilities: probabilities,
    digit: digit,
  );
}

void main() {
  test('only the asked digit, read sure enough, scores, and only once', () {
    final DigitChallenge game = DigitChallenge(Random(1));
    final int asked = game.target;
    final int other = (asked + 1) % 10;
    expect(game.check(null), isFalse);
    expect(game.check(_read(other, 0.99)), isFalse);
    expect(game.check(_read(asked, DigitChallenge.sure - 0.01)), isFalse);
    expect(game.score, 0);
    expect(game.check(_read(asked, 0.9)), isTrue);
    expect(game.check(_read(asked, 0.95)), isFalse);
    expect((game.score, game.solved), (1, true));
  });

  test('the next digit is never the one just asked for', () {
    final DigitChallenge game = DigitChallenge(Random(7));
    for (int i = 0; i < 200; i++) {
      final int before = game.target;
      game.next();
      expect(game.target, isNot(before));
      expect(game.target, inInclusiveRange(0, 9));
      expect(game.solved, isFalse);
    }
  });
}
