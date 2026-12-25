@TestOn('vm')
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const String _versions =
    'third_party/ANTfrastructure/linux/scripts/01-core/versions.env';

void main() {
  // No CI lane builds the APK, so a version that the image no longer ships shows only here.
  test('the Android build asks for the SDK parts that the image ships', () {
    final Map<String, String> image = <String, String>{
      for (final String line in File(_versions).readAsLinesSync())
        if (line.startsWith('ANDROID_'))
          line.split('=').first: line.split('=').last,
    };
    final Map<String, String> asked = <String, String>{
      for (final RegExpMatch pin in RegExp(
        r'^extra\["(\w+)"\] = "?([\d.]+)"?\s*$',
        multiLine: true,
      ).allMatches(File('android/build.gradle.kts').readAsStringSync()))
        pin[1]!: pin[2]!,
    };
    expect(asked, <String, String?>{
      // The SDK manager writes the platform as 37.0, Gradle as 37.
      'kataglyphisCompileSdk': image['ANDROID_EXTRA_COMPILE_SDK']
          ?.split('.')
          .first,
      'kataglyphisBuildTools': image['ANDROID_EXTRA_BUILD_TOOLS'],
      'kataglyphisNdk': image['ANDROID_NDK_VERSION'],
      'kataglyphisCmake': image['ANDROID_CMAKE_VERSION'],
    });
  });
}
