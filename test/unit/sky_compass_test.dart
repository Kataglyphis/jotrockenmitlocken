import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jotrockenmitlocken/Pages/HomePage/polarization.dart';
import 'package:jotrockenmitlocken/Theme/sky_compass_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Contrast ratio after WCAG 2.x, for the theme's text-on-surface pairs.
double _contrast(Color a, Color b) {
  final double la = a.computeLuminance(), lb = b.computeLuminance();
  final double hi = la > lb ? la : lb, lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

class _TextBundle extends CachingAssetBundle {
  _TextBundle(this.text);

  final String text;

  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(Uint8List.fromList(text.codeUnits));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('polarization', () {
    const Offset sun = Offset(0.4, -0.3);

    test('the zenith looks straight up and the rim lies on the horizon', () {
      expect(skyDirection(Offset.zero).z, closeTo(1, 1e-9));
      expect(skyDirection(const Offset(1, 0)).z, closeTo(0, 1e-9));
      expect(skyDirection(const Offset(0, -1)).y, closeTo(-1, 1e-9));
    });

    test('light at the sun is unpolarized and peaks 90 degrees from it', () {
      expect(degreeOfPolarization(sun, sun), closeTo(0, 1e-9));
      // With the sun at the zenith the horizon is 90 degrees away everywhere.
      expect(
        degreeOfPolarization(const Offset(0.999, 0), Offset.zero),
        closeTo(1, 1e-3),
      );
      expect(
        degreeOfPolarization(const Offset(0.5, 0), Offset.zero),
        closeTo(1 / 3, 1e-9),
      );
    });

    test('e-vectors circle a zenith sun, perpendicular to the radius', () {
      for (final Offset p in const <Offset>[
        Offset(0.5, 0),
        Offset(0, -0.7),
        Offset(-0.3, 0.3),
      ]) {
        final Offset e = eVectorInDisc(p, Offset.zero);
        expect(e.distance, closeTo(1, 1e-6));
        final Offset radial = p / p.distance;
        expect(e.dx * radial.dx + e.dy * radial.dy, closeTo(0, 1e-3));
      }
    });

    test('the e-vector vanishes at the sun', () {
      expect(eVectorInDisc(sun, sun), Offset.zero);
    });

    test('the sun is held a little inside the rim', () {
      expect(clampSunToDisc(const Offset(0.2, 0.1)), const Offset(0.2, 0.1));
      final Offset held = clampSunToDisc(const Offset(3, 4));
      expect(held.distance, closeTo(0.9, 1e-9));
      expect(held.dx / held.dy, closeTo(0.75, 1e-9));
    });

    test('a seed gives the same search path, another seed a different one', () {
      final List<Offset> a = searchPath(seed: 3, steps: 40);
      expect(a, hasLength(41));
      expect(a.first, Offset.zero);
      expect(searchPath(seed: 3, steps: 40), a);
      expect(searchPath(seed: 4, steps: 40), isNot(a));
      for (int i = 1; i < a.length; i++) {
        expect((a[i] - a[i - 1]).distance, closeTo(0.02, 1e-9));
      }
    });
  });

  group('theme', () {
    for (final Brightness brightness in Brightness.values) {
      test('$brightness text meets 4.5:1 on its surfaces', () {
        final ColorScheme s = skyCompassTheme(
          brightness,
          Colors.blue,
          'Roboto',
        ).colorScheme;
        expect(s.brightness, brightness);
        for (final Color surface in <Color>[
          s.surface,
          s.surfaceContainerLow,
          s.surfaceContainer,
          s.surfaceContainerHigh,
        ]) {
          expect(_contrast(s.onSurface, surface), greaterThan(4.5));
          expect(_contrast(s.onSurfaceVariant, surface), greaterThan(4.5));
          expect(_contrast(s.primary, surface), greaterThan(4.5));
        }
        expect(_contrast(s.onPrimary, s.primary), greaterThan(4.5));
      });
    }

    test('headlines use the display face, body text the shell font', () {
      final TextTheme t = skyCompassTheme(
        Brightness.dark,
        Colors.blue,
        'Roboto',
      ).textTheme;
      expect(t.displayLarge?.fontFamily, skyCompassDisplayFamily);
      expect(t.headlineMedium?.fontFamily, skyCompassDisplayFamily);
      expect(t.bodyLarge?.fontFamily, 'Roboto');
    });

    test('skyCompassDisplay maps the variable weight to the nearest step', () {
      final TextStyle s = skyCompassDisplay(size: 40, weight: 800, width: 75);
      expect(s.fontWeight, FontWeight.w800);
      expect(s.fontVariations, contains(const FontVariation('wdth', 75)));
    });
  });

  test('the display font licence entry names the family', () async {
    final entries = await displayFontLicenses(_TextBundle('OFL')).toList();
    expect(entries.single.packages, <String>[skyCompassDisplayFamily]);
    expect(entries.single.paragraphs.single.text, 'OFL');
  });

  test(
    'the bundled notice is the OFL of Bricolage Grotesque',
    () async {
      final String text = await rootBundle.loadString(displayFontLicensePath);
      expect(text, contains('Bricolage Grotesque Project Authors'));
      expect(text, contains('SIL OPEN FONT LICENSE Version 1.1'));
    },
    // Chrome's asset server is not what this pins.
    testOn: 'vm',
  );
}
