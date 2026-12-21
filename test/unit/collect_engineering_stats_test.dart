// Keep the `_test.dart` suffix: package:test discovers nothing else, so a rename silently drops the suite.
@TestOn('vm')
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  // The deploy runs the script against the pinned hub; a hub bump that moves its files must fail a pull request.
  test('the engineering numbers can still be read from the hub', () async {
    final Directory temp = await Directory.systemTemp.createTemp('stats');
    addTearDown(() => temp.delete(recursive: true));
    final File out = File('${temp.path}/engineering_stats.json');
    await File('assets/settings/engineering_stats.json').copy(out.path);

    final ProcessResult run = await Process.run('python3', <String>[
      '-B',
      'scripts/collect_engineering_stats.py',
      '--offline',
      '--out',
      out.path,
    ]);

    expect(run.exitCode, 0, reason: '${run.stderr}');
    final Map<String, dynamic> stats =
        jsonDecode(await out.readAsString()) as Map<String, dynamic>;
    final Map<String, dynamic> hub = stats['hub'] as Map<String, dynamic>;
    expect(hub['mutations'], greaterThan(1000));
    expect(hub['testSuites'], greaterThan(100));
  });
}
