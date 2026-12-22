import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'package:jotrockenmitlocken/Pages/DigitPage/digit_net.dart';
import 'package:jotrockenmitlocken/l10n/app_localizations.dart';

/// The digit page's game: it asks for a digit, and a drawing the net reads as that digit, sure enough, scores.
class DigitChallenge {
  DigitChallenge([Random? random]) : _random = random ?? Random() {
    target = _random.nextInt(10);
  }

  final Random _random;

  /// How sure the net must be that the drawing is [target].
  static const double sure = 0.6;

  /// The digit asked for.
  late int target;

  /// Digits drawn and read so far.
  int score = 0;

  /// Whether [target] has been read; it scores once, until [next].
  bool solved = false;

  /// Scores [reading] if it is [target] with at least [sure]; true when it did just now.
  bool check(DigitReading? reading) {
    if (solved || reading == null) return false;
    if (reading.digit != target || reading.probabilities[target] < sure) {
      return false;
    }
    solved = true;
    score++;
    return true;
  }

  /// A new digit, never the one just asked for.
  void next() {
    target = (target + 1 + _random.nextInt(9)) % 10;
    solved = false;
  }
}

/// The game's bar above the pad: the digit asked for, the score, and buttons to skip or stop.
class ChallengeBar extends StatelessWidget {
  const ChallengeBar({
    super.key,
    required this.challenge,
    required this.onNext,
    required this.onStop,
  });

  final DigitChallenge challenge;
  final VoidCallback onNext;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final bool solved = challenge.solved;
    return AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 240),
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      decoration: BoxDecoration(
        color: solved ? scheme.primaryContainer : scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 16,
        runSpacing: 8,
        children: <Widget>[
          Semantics(
            liveRegion: true,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  solved ? Icons.check_circle : Icons.edit_outlined,
                  color: solved ? scheme.primary : scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    solved
                        ? l10n.neuronsChallengeHit(challenge.target)
                        : l10n.neuronsChallengeAsk(challenge.target),
                    style: text.titleMedium,
                  ),
                ),
              ],
            ),
          ),
          Text(
            l10n.neuronsChallengeScore(challenge.score),
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          // A Wrap, so a phone at large text puts the close button under the other.
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              solved
                  ? FilledButton.tonal(
                      onPressed: onNext,
                      child: Text(l10n.neuronsChallengeNext),
                    )
                  : TextButton(
                      onPressed: onNext,
                      child: Text(l10n.neuronsChallengeSkip),
                    ),
              IconButton(
                onPressed: onStop,
                icon: const Icon(Icons.close),
                tooltip: l10n.neuronsChallengeStop,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
