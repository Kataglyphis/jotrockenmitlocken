import 'package:material_ui/material_ui.dart';

/// GitHub's colours for the languages these repositories are written in.
const Map<String, Color> _githubColors = <String, Color>{
  'C++': Color(0xFFF34B7D),
  'CMake': Color(0xFFDA3434),
  'CSS': Color(0xFF663399),
  'Dart': Color(0xFF00B4AB),
  'HTML': Color(0xFFE34C26),
  'PowerShell': Color(0xFF012456),
  'Python': Color(0xFF3572A5),
  'Rust': Color(0xFFDEA584),
  'Shell': Color(0xFF89E051),
  'TeX': Color(0xFF3D6117),
  'WGSL': Color(0xFF1A5E9A),
};

/// The least contrast a language's colour keeps against the page, so a dark one still shows on a dark theme.
const double minLanguageContrast = 1.8;

/// [language]'s GitHub colour, moved toward the text colour until it stands out from [scheme]'s surface;
/// the theme's primary for a language without one.
Color languageColor(String language, ColorScheme scheme) {
  final Color base = _githubColors[language] ?? scheme.primary;
  Color color = base;
  for (
    double t = 0.1;
    contrast(color, scheme.surface) < minLanguageContrast && t <= 1;
    t += 0.1
  ) {
    color = Color.lerp(base, scheme.onSurface, t)!;
  }
  return color;
}

/// The WCAG contrast ratio of two colours.
double contrast(Color a, Color b) {
  final double la = a.computeLuminance();
  final double lb = b.computeLuminance();
  return (la > lb ? la + 0.05 : lb + 0.05) / (la > lb ? lb + 0.05 : la + 0.05);
}
