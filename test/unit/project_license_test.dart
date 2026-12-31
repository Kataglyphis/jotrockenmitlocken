// Reads the checkout and the bundle; a browser test serves no files.
@TestOn('vm')
library;

import 'dart:io';

import 'package:anthology/Licenses/bundled_licenses.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jotrockenmitlocken/main.dart' as site;
import 'package:jotrockenmitlocken/project_license.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'the bundled licence is the repository LICENSE, byte for byte',
    () async {
      final String bundled = await rootBundle.loadString(projectLicensePath);
      expect(bundled, File('LICENSE').readAsStringSync());
      expect(bundled, contains('MIT License'));
    },
  );

  test('registerProjectLicense lists the app under its own licence', () async {
    addTearDown(LicenseRegistry.reset);
    registerProjectLicense();
    final LicenseEntry entry = await LicenseRegistry.licenses
        .firstWhere(
          (LicenseEntry e) => e.packages.contains(projectLicensePackage),
        )
        .timeout(const Duration(seconds: 10));
    expect(entry.paragraphs.first.text, contains('MIT License'));
  });

  testWidgets('the site lists every notice that no package brings along', (
    WidgetTester tester,
  ) async {
    addTearDown(LicenseRegistry.reset);
    site.main();
    final Set<String> missing = <String>{
      projectLicensePackage,
      'MNIST (digit net weights)',
      ...fallbackFontFamilies,
    };
    await tester.runAsync(
      () => LicenseRegistry.licenses
          .firstWhere((LicenseEntry entry) {
            missing.removeAll(entry.packages);
            return missing.isEmpty;
          })
          .timeout(const Duration(seconds: 10)),
    );
    expect(missing, isEmpty);
  });
}
