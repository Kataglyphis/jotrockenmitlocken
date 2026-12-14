import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'package:anthology/Licenses/bundled_licenses.dart';

/// The palette of the sky a desert ant reads: zenith, horizon, the sun and its gold trail.
abstract final class SkyCompassColors {
  static const Color zenith = Color(0xFF0F2A4A);
  static const Color zenithRaised = Color(0xFF16365E);
  static const Color horizon = Color(0xFF9CC3E6);
  static const Color sunWhite = Color(0xFFFFF7E0);
  static const Color trailGold = Color(0xFFF0B43C);
  static const Color noonSky = Color(0xFFF2F6FB);
  static const Color deepGold = Color(0xFF7D5200);
}

/// The display family, a variable font declared in pubspec.yaml; body text stays the shell's Roboto.
const String skyCompassDisplayFamily = 'Bricolage Grotesque';

/// A display style of the variable font at [weight] and [width] (75 condensed to 100 normal).
TextStyle skyCompassDisplay({
  required double size,
  double weight = 700,
  double width = 100,
  Color? color,
}) {
  return TextStyle(
    fontFamily: skyCompassDisplayFamily,
    fontSize: size,
    fontWeight: FontWeight.values[((weight / 100).round() - 1).clamp(0, 8)],
    fontVariations: <FontVariation>[
      FontVariation('wght', weight),
      FontVariation('wdth', width),
      FontVariation('opsz', size.clamp(12, 96)),
    ],
    height: 1.05,
    color: color,
  );
}

/// The [AppShellThemeBuilder] of jotrockenmitlocken: deep zenith blue at night, pale noon sky by day, gold accents.
ThemeData skyCompassTheme(
  Brightness brightness,
  Color seed,
  String fontFamily,
) {
  final bool dark = brightness == Brightness.dark;
  final ColorScheme scheme =
      ColorScheme.fromSeed(
        seedColor: SkyCompassColors.zenith,
        brightness: brightness,
      ).copyWith(
        primary: dark ? SkyCompassColors.trailGold : SkyCompassColors.deepGold,
        onPrimary: dark ? SkyCompassColors.zenith : Colors.white,
        secondary: dark ? SkyCompassColors.horizon : const Color(0xFF2C5D8F),
        onSecondary: dark ? SkyCompassColors.zenith : Colors.white,
        surface: dark ? SkyCompassColors.zenith : SkyCompassColors.noonSky,
        onSurface: dark ? SkyCompassColors.sunWhite : SkyCompassColors.zenith,
        surfaceContainerLowest: dark ? const Color(0xFF0C2340) : Colors.white,
        surfaceContainerLow: dark
            ? const Color(0xFF132F53)
            : const Color(0xFFEAF1F9),
        surfaceContainer: dark
            ? SkyCompassColors.zenithRaised
            : const Color(0xFFE3ECF6),
        surfaceContainerHigh: dark
            ? const Color(0xFF1B3D68)
            : const Color(0xFFDAE6F2),
        surfaceContainerHighest: dark
            ? const Color(0xFF214673)
            : const Color(0xFFD1E0EE),
        onSurfaceVariant: dark
            ? const Color(0xFFC9DCEF)
            : const Color(0xFF34506F),
        outline: dark ? const Color(0xFF6F93BA) : const Color(0xFF5F7C9C),
        outlineVariant: dark
            ? const Color(0xFF2E5582)
            : const Color(0xFFC2D3E5),
      );
  final ThemeData base = ThemeData(
    colorScheme: scheme,
    fontFamily: fontFamily,
    useMaterial3: true,
  );
  TextStyle? display(TextStyle? style, double weight, double width) =>
      style?.copyWith(
        fontFamily: skyCompassDisplayFamily,
        fontVariations: <FontVariation>[
          FontVariation('wght', weight),
          FontVariation('wdth', width),
        ],
      );
  final TextTheme text = base.textTheme;
  return base.copyWith(
    scaffoldBackgroundColor: scheme.surface,
    textTheme: text.copyWith(
      displayLarge: display(text.displayLarge, 760, 80),
      displayMedium: display(text.displayMedium, 740, 82),
      displaySmall: display(text.displaySmall, 700, 85),
      headlineLarge: display(text.headlineLarge, 680, 90),
      headlineMedium: display(text.headlineMedium, 650, 92),
      headlineSmall: display(text.headlineSmall, 620, 95),
      titleLarge: display(text.titleLarge, 600, 100),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: scheme.surface,
      indicatorColor: scheme.primary.withValues(alpha: dark ? 0.22 : 0.16),
      selectedIconTheme: IconThemeData(color: scheme.primary),
    ),
    navigationBarTheme: NavigationBarThemeData(
      indicatorColor: scheme.primary.withValues(alpha: dark ? 0.22 : 0.16),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
        side: BorderSide(color: scheme.outline),
      ),
    ),
    dividerTheme: DividerThemeData(color: scheme.outlineVariant),
  );
}

/// The display font's OFL notice, listed on the licences page.
const String displayFontLicensePath =
    'assets/licenses/bricolage-grotesque-OFL.txt';

/// The licence entry of [skyCompassDisplayFamily], its text read from [bundle].
Stream<LicenseEntry> displayFontLicenses(AssetBundle bundle) => assetLicense(
  bundle,
  const <String>[skyCompassDisplayFamily],
  displayFontLicensePath,
);

/// Adds the display font's licence to [LicenseRegistry].
void registerDisplayFontLicense() {
  registerAssetLicense(const <String>[
    skyCompassDisplayFamily,
  ], displayFontLicensePath);
}
