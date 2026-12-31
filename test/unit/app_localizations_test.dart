import 'package:flutter_test/flutter_test.dart';
import 'package:jotrockenmitlocken/l10n/app_localizations.dart';

void main() {
  group('AppLocalizations', () {
    test('AppLocalizations.delegate is not null', () {
      expect(AppLocalizations.delegate, isNotNull);
    });

    test('supported locales list is not empty', () {
      expect(AppLocalizations.supportedLocales, isNotEmpty);
    });
  });
}
