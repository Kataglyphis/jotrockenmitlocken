import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jotrockenmitlocken/Pages/UnderTheHood/engineering_stats.dart';
import 'package:jotrockenmitlocken/Pages/UnderTheHood/under_the_hood_page.dart';

Map<String, dynamic> _repo(
  String name,
  Map<String, int> langs,
  int ok,
  int bad,
) => <String, dynamic>{
  'name': name,
  'description': 'd',
  'url': 'https://github.com/Kataglyphis/$name',
  'pushedAt': '2026-12-14T10:00:00Z',
  'languages': langs,
  'checks': <String, int>{'passed': ok, 'failed': bad},
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final EngineeringStats stats = EngineeringStats.fromJson(<String, dynamic>{
    'generatedAt': '2026-12-14T20:00:00Z',
    'hub': <String, int>{'mutations': 9000, 'testSuites': 900},
    'languages': <String, int>{
      'Rust': 50,
      'C++': 30,
      'Dart': 10,
      'Shell': 6,
      'CMake': 4,
    },
    'repositories': <Map<String, dynamic>>[
      _repo(
        'A',
        <String, int>{'Rust': 5, 'C++': 9, 'Dart': 1, 'Shell': 2},
        10,
        0,
      ),
      _repo('B', <String, int>{}, 3, 2),
    ],
  });

  test('parses the hub numbers and sums the checks', () {
    expect(stats.mutations, 9000);
    expect(stats.testSuites, 900);
    expect(stats.generatedAt, DateTime.utc(2026, 12, 14, 20));
    expect(stats.checksPassed, 13);
    expect(stats.checksTotal, 15);
  });

  test('shares are ranked, sum to one and fold the tail into other', () {
    final shares = stats.languageShares(top: 3, other: 'Other');
    expect(shares.map((s) => s.language), <String>[
      'Rust',
      'C++',
      'Dart',
      'Other',
    ]);
    expect(shares.last.bytes, 10);
    expect(shares.fold(0.0, (double a, s) => a + s.share), closeTo(1, 1e-12));
    expect(stats.languageShares(other: 'Other').last.language, 'CMake');
  });

  test('more lists the repositories not featured, the most code first', () {
    final EngineeringStats three = EngineeringStats.fromJson(<String, dynamic>{
      'generatedAt': '2026-12-14T20:00:00Z',
      'hub': <String, int>{'mutations': 0, 'testSuites': 0},
      'languages': <String, int>{},
      'repositories': <Map<String, dynamic>>[
        _repo('Small', <String, int>{'Dart': 2}, 0, 0),
        _repo('Shown', <String, int>{'Rust': 900}, 0, 0),
        _repo('Big', <String, int>{'C++': 40, 'Shell': 5}, 0, 0),
        _repo('Empty', <String, int>{}, 0, 0),
      ],
      'featured': <Map<String, String>>[
        <String, String>{'repo': 'Shown'},
      ],
    });
    expect(three.more.map((RepoStats r) => r.name), <String>[
      'Big',
      'Small',
      'Empty',
    ]);
  });

  test('no code gives no bars', () {
    final EngineeringStats empty = EngineeringStats.fromJson(<String, dynamic>{
      'generatedAt': '2026-12-14T20:00:00Z',
      'hub': <String, int>{'mutations': 0, 'testSuites': 0},
      'languages': <String, int>{},
      'repositories': <dynamic>[],
    });
    expect(empty.languageShares(other: 'Other'), isEmpty);
    expect(empty.checksTotal, 0);
  });

  test('a repository names its largest languages first', () {
    expect(stats.repositories.first.topLanguages(), <String>[
      'C++',
      'Rust',
      'Shell',
    ]);
  });

  test('the bundled file parses and leaves out the upstream copies', () async {
    final EngineeringStats real = await loadEngineeringStats();
    expect(real.repositories, isNotEmpty);
    expect(
      real.repositories.map((r) => r.name),
      isNot(contains('onnxruntime')),
    );
    expect(real.mutations, greaterThan(0));
    expect(
      jsonDecode(await rootBundle.loadString(engineeringStatsPath)),
      isA<Map<String, dynamic>>(),
    );
  }, testOn: 'vm');

  test('featured projects keep their order and drop one GitHub lost', () {
    final EngineeringStats s = EngineeringStats.fromJson(<String, dynamic>{
      'generatedAt': '2026-12-14T20:00:00Z',
      'hub': <String, int>{'mutations': 1, 'testSuites': 1},
      'languages': <String, int>{},
      'repositories': <Map<String, dynamic>>[
        _repo('A', <String, int>{}, 1, 0),
        <String, dynamic>{
          ..._repo('B', <String, int>{}, 1, 0),
          'homepage': 'https://b.example.org/',
        },
      ],
      'featured': <Map<String, String>>[
        <String, String>{
          'repo': 'B',
          'image': 'assets/projects/B.png',
          'demo': 'https://b.example.org/app/',
        },
        <String, String>{'repo': 'Gone'},
        <String, String>{'repo': 'A'},
      ],
    });
    expect(s.showcase.map((p) => p.$1.repo), <String>['B', 'A']);
    expect(s.showcase.first.$1.demo, 'https://b.example.org/app/');
    expect(s.showcase.first.$2.homepage, 'https://b.example.org/');
    expect(s.showcase.last.$1.image, isNull);
    expect(s.showcase.last.$2.homepage, isEmpty);
  });

  test('an older file without featured projects or skills still parses', () {
    expect(stats.featured, isEmpty);
    expect(stats.showcase, isEmpty);
    expect(stats.behind('C++'), isEmpty);
  });

  test('a skill knows its projects, archived ones included', () {
    final EngineeringStats s = EngineeringStats.fromJson(<String, dynamic>{
      'generatedAt': '2026-12-14T20:00:00Z',
      'hub': <String, int>{'mutations': 1, 'testSuites': 1},
      'languages': <String, int>{},
      'repositories': <Map<String, dynamic>>[_repo('A', <String, int>{}, 1, 0)],
      'featured': <Map<String, String>>[
        <String, String>{'repo': 'A', 'image': 'assets/projects/A.png'},
      ],
      'archived': <Map<String, dynamic>>[
        <String, dynamic>{
          'name': 'Old',
          'description': 'From school',
          'url': 'https://github.com/Kataglyphis/Old',
        },
      ],
      'skills': <String, List<String>>{
        'Linux': <String>['A', 'Gone', 'Old'],
      },
    });
    final List<SkillReference> linux = s.behind('Linux (mainly Debian)');
    expect(linux.map((SkillReference r) => r.name), <String>['A', 'Old']);
    expect(linux.first.image, 'assets/projects/A.png');
    expect(linux.last.image, isNull);
    expect(linux.last.description, 'From school');
    expect(linux.last.url, 'https://github.com/Kataglyphis/Old');
    expect(s.repositories, hasLength(1), reason: 'archived counts nowhere');
    expect(s.behind('Haskell'), isEmpty);
  });

  test('the bundled showcase has images that exist', () async {
    final EngineeringStats real = await loadEngineeringStats();
    expect(real.showcase, isNotEmpty);
    for (final (FeaturedProject f, _) in real.showcase) {
      if (f.image == null) continue;
      final ByteData data = await rootBundle.load(f.image!);
      expect(data.lengthInBytes, greaterThan(0), reason: f.image);
    }
  }, testOn: 'vm');

  test('byte sizes read in the page\'s language, one decimal at most', () {
    expect(formatBytes(4660000, 'de'), '4,7 MB');
    expect(formatBytes(4660000, 'en'), '4.7 MB');
    expect(formatBytes(999, 'en'), '999 B');
    expect(formatBytes(12000, 'fr'), '12 kB');
    expect(formatBytes(2500000000, 'en'), '2.5 GB');
  });
}
