// Keep the `_test.dart` suffix: package:test discovers nothing else, so a rename silently drops the suite.
@TestOn('vm')
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const String _profile = 'third_party/Kataglyphis/profile';

Map<String, dynamic> _json(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

/// What the script makes of the committed numbers, or of [stats], without asking GitHub.
Future<Map<String, dynamic>> _collect([Map<String, dynamic>? stats]) async {
  final Directory temp = await Directory.systemTemp.createTemp('stats');
  addTearDown(() => temp.delete(recursive: true));
  final File out = File('${temp.path}/engineering_stats.json');
  await out.writeAsString(
    jsonEncode(stats ?? _json('assets/settings/engineering_stats.json')),
  );
  final ProcessResult run = await Process.run('python3', <String>[
    '-B',
    'scripts/collect_engineering_stats.py',
    '--offline',
    '--out',
    out.path,
  ]);
  expect(run.exitCode, 0, reason: '${run.stderr}');
  return _json(out.path);
}

Map<String, dynamic> _repo(
  String name,
  Map<String, int> languages, [
  List<String> topics = const <String>[],
]) => <String, dynamic>{'name': name, 'languages': languages, 'topics': topics};

void main() {
  // The deploy runs the script against the pinned hub; a hub bump that moves its files must fail a pull request.
  test('the engineering numbers can still be read from the hub', () async {
    final Map<String, dynamic> stats = await _collect();
    final Map<String, dynamic> hub = stats['hub'] as Map<String, dynamic>;
    expect(hub['mutations'], greaterThan(1000));
    expect(hub['testSuites'], greaterThan(100));
  });

  test('every skill the profile lists shows exactly its projects', () async {
    final Map<String, dynamic> linked =
        (await _collect())['skills'] as Map<String, dynamic>;
    final Map<String, dynamic> listed =
        _json('$_profile/projects.json')['skills'] as Map<String, dynamic>;
    expect(listed, isNotEmpty);
    listed.forEach((String skill, dynamic projects) {
      expect(linked[skill], projects, reason: '$skill in projects.json');
    });
    // The page looks a skill up by its text, so a translated name would lose its projects.
    for (final String language in <String>['de', 'en', 'fr']) {
      final Set<String> names = <String>{
        for (final dynamic group in _json(
          '$_profile/skills/$language.json',
        ).values)
          for (final dynamic skill in group as List<dynamic>)
            '$skill'.split(' (').first,
      };
      expect(names, containsAll(linked.keys), reason: language);
    }
  });

  test('other skills find their projects by language and topic', () async {
    final Map<String, dynamic> stats = await _collect(<String, dynamic>{
      'repositories': <Map<String, dynamic>>[
        _repo('Glue', <String, int>{'Dart': 900000, 'Rust': 5000}),
        _repo('ByTopic', <String, int>{'Dart': 900000}, <String>['rust']),
        _repo('Half', <String, int>{'Rust': 400000, 'C++': 400000}),
        _repo('Mostly', <String, int>{'Rust': 800000, 'C++': 1000}),
        _repo('Scripts', <String, int>{'Shell': 5000, 'TeX': 5000}),
      ],
      'archived': <Map<String, dynamic>>[
        _repo('Old', <String, int>{'Rust': 9000000, 'C#': 10}, <String>['cpp']),
      ],
    });
    final Map<String, dynamic> skills = stats['skills'] as Map<String, dynamic>;
    // Three at most, and an archived project only after the current ones.
    expect(skills['Rust'], <String>['Mostly', 'Half', 'ByTopic']);
    expect(skills['C++'], <String>['Half', 'Old']);
    expect(skills['Dart'], <String>['ByTopic', 'Glue']);
    // GitHub's own names for a language or a topic.
    expect(skills['Bash/Shell'], <String>['Scripts']);
    expect(skills['LaTeX'], <String>['Scripts']);
    expect(skills, isNot(contains('Haskell')));
    expect(skills, isNot(contains('C#')));
  });
}
