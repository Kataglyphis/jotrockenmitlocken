// The settings main() reads before the first frame, as shipped; VM only, as a Chrome test serves no app assets to rootBundle.
@TestOn('vm')
library;

import 'package:anthology_test_support/settings_contract.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jotrockenmitlocken/l10n/app_localizations.dart';
import 'package:jotrockenmitlocken/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the shipped settings load, and every file they name exists', () async {
    final settings = await loadAppSettings();
    final (_, userSettings, _, reviews) = settings;

    await expectSharedSettings(
      settings,
      supportedLocales: AppLocalizations.supportedLocales,
      otherRoutes: reviews.map((review) => review.routingName),
    );
    expect(userSettings.myName, 'Jonas Heinle');
    expect(userSettings.socialMediaLinksConfig, contains('GitHub'));

    // The reviews arrive with the deploy; a file they take from a package is here already.
    final fromPackages = <String>[
      for (final review in reviews)
        for (final file in review.docsDesc)
          if (file['baseDir']!.startsWith('packages/'))
            '${file['baseDir']}${file['title']}',
    ];
    expect(fromPackages, isNotEmpty);
    for (final file in fromPackages) {
      expect((await rootBundle.load(file)).lengthInBytes, greaterThan(0));
    }
  });
}
