@TestOn('vm')
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const String _versions =
    'third_party/ANTfrastructure/linux/scripts/01-core/versions.env';

void main() {
  final String gradle = File('android/build.gradle.kts').readAsStringSync();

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
      ).allMatches(gradle))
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

  // Without its line here a plugin builds with a version of its own, which the image may lack.
  test('every plugin gets each of these versions', () {
    final String plugins = RegExp(
      r'^    afterEvaluate \{$(.*?)^    \}$',
      multiLine: true,
      dotAll: true,
    ).firstMatch(gradle)![1]!;
    expect(
      <String, String>{
        for (final RegExpMatch line in RegExp(
          r'^\s*android\.([\w.]+)(?: = |\()rootProject\.extra\["(\w+)"\]',
          multiLine: true,
        ).allMatches(plugins))
          line[1]!: line[2]!,
      },
      <String, String>{
        'compileSdkVersion': 'kataglyphisCompileSdk',
        'buildToolsVersion': 'kataglyphisBuildTools',
        'ndkVersion': 'kataglyphisNdk',
        'externalNativeBuild.cmake.version': 'kataglyphisCmake',
      },
    );
  });
}
