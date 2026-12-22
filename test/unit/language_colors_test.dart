import 'package:flutter_test/flutter_test.dart';
import 'package:jotrockenmitlocken/Pages/ProjectsPage/language_colors.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final Brightness brightness in Brightness.values) {
    test('every language stands out from the ${brightness.name} page', () {
      final ColorScheme scheme = ColorScheme.fromSeed(
        seedColor: Colors.green,
        brightness: brightness,
      );
      for (final String language in <String>[
        'C++',
        'CMake',
        'CSS',
        'Dart',
        'HTML',
        'PowerShell',
        'Python',
        'Rust',
        'Shell',
        'TeX',
        'WGSL',
        'Cobol',
      ]) {
        expect(
          contrast(languageColor(language, scheme), scheme.surface),
          greaterThanOrEqualTo(minLanguageContrast),
          reason: language,
        );
      }
    });
  }

  test('a colour that already stands out is GitHub\'s own', () {
    final ColorScheme dark = ColorScheme.fromSeed(
      seedColor: Colors.green,
      brightness: Brightness.dark,
    );
    expect(languageColor('Shell', dark), const Color(0xFF89E051));
  });
}
