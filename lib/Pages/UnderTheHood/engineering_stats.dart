import 'package:intl/intl.dart';

/// One public repository as `scripts/collect_engineering_stats.py` saw it.
class RepoStats {
  const RepoStats({
    required this.name,
    required this.description,
    required this.url,
    this.homepage = '',
    required this.pushedAt,
    required this.languages,
    required this.checksPassed,
    required this.checksFailed,
  });

  factory RepoStats.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> checks = json['checks'] as Map<String, dynamic>;
    return RepoStats(
      name: json['name'] as String,
      description: json['description'] as String,
      url: json['url'] as String,
      homepage: json['homepage'] as String? ?? '',
      pushedAt: DateTime.parse(json['pushedAt'] as String),
      languages: (json['languages'] as Map<String, dynamic>).map(
        (String k, dynamic v) => MapEntry<String, int>(k, (v as num).toInt()),
      ),
      checksPassed: checks['passed'] as int,
      checksFailed: checks['failed'] as int,
    );
  }

  final String name;
  final String description;
  final String url;

  /// The repository's docs site, or empty.
  final String homepage;
  final DateTime pushedAt;
  final Map<String, int> languages;
  final int checksPassed;
  final int checksFailed;

  /// The repository's main languages by size, at most [count].
  List<String> topLanguages([int count = 3]) {
    final List<MapEntry<String, int>> sorted = languages.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sorted.take(count).map((e) => e.key).toList();
  }
}

/// One project the owner features, in `profile/projects.json`'s order.
class FeaturedProject {
  const FeaturedProject({required this.repo, this.image, this.demo});

  factory FeaturedProject.fromJson(Map<String, dynamic> json) =>
      FeaturedProject(
        repo: json['repo'] as String,
        image: json['image'] as String?,
        demo: json['demo'] as String?,
      );

  final String repo;

  /// A bundled asset: the project's screenshot or logo.
  final String? image;

  /// A live version to try, if there is one.
  final String? demo;
}

/// A repository that shows a skill in use; [image] is a bundled asset, for a featured project only.
typedef SkillReference = ({
  String name,
  String description,
  String url,
  String? image,
});

Map<String, List<SkillReference>> _skillReferences(Map<String, dynamic> json) {
  List<Map<String, dynamic>> list(String key) =>
      ((json[key] as List<dynamic>?) ?? const <dynamic>[])
          .cast<Map<String, dynamic>>();
  final Map<Object?, String?> images = <Object?, String?>{
    for (final Map<String, dynamic> f in list('featured'))
      f['repo']: f['image'] as String?,
  };
  final Map<Object?, SkillReference> repos = <Object?, SkillReference>{
    // Archived projects have no page of their own, but they still show a skill.
    for (final Map<String, dynamic> r in <Map<String, dynamic>>[
      ...list('repositories'),
      ...list('archived'),
    ])
      r['name']: (
        name: r['name'] as String,
        description: r['description'] as String,
        url: r['url'] as String,
        image: images[r['name']],
      ),
  };
  return ((json['skills'] as Map<String, dynamic>?) ??
          const <String, dynamic>{})
      .map(
        (String skill, dynamic names) =>
            MapEntry<String, List<SkillReference>>(skill, <SkillReference>[
              for (final Object? name in names as List<dynamic>) ?repos[name],
            ]),
      );
}

/// A language's share of all code, for the ranked bars.
typedef LanguageShare = ({String language, int bytes, double share});

/// What the "under the hood" page shows; generated at deploy time into `assets/settings/engineering_stats.json`.
class EngineeringStats {
  const EngineeringStats({
    required this.generatedAt,
    required this.mutations,
    required this.testSuites,
    required this.languages,
    required this.repositories,
    this.featured = const <FeaturedProject>[],
    this.skills = const <String, List<SkillReference>>{},
  });

  factory EngineeringStats.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> hub = json['hub'] as Map<String, dynamic>;
    return EngineeringStats(
      generatedAt: DateTime.parse(json['generatedAt'] as String),
      mutations: hub['mutations'] as int,
      testSuites: hub['testSuites'] as int,
      languages: (json['languages'] as Map<String, dynamic>).map(
        (String k, dynamic v) => MapEntry<String, int>(k, (v as num).toInt()),
      ),
      repositories: (json['repositories'] as List<dynamic>)
          .map((dynamic r) => RepoStats.fromJson(r as Map<String, dynamic>))
          .toList(),
      featured: ((json['featured'] as List<dynamic>?) ?? const <dynamic>[])
          .map(
            (dynamic f) => FeaturedProject.fromJson(f as Map<String, dynamic>),
          )
          .toList(),
      skills: _skillReferences(json),
    );
  }

  final DateTime generatedAt;
  final int mutations;
  final int testSuites;
  final Map<String, int> languages;
  final List<RepoStats> repositories;
  final List<FeaturedProject> featured;

  /// The best projects behind a skill, by its name without the remark in brackets.
  final Map<String, List<SkillReference>> skills;

  /// The projects behind [skill] as the profile writes it: "Linux (mainly Debian)" is Linux.
  List<SkillReference> behind(String skill) =>
      skills[skill.split(' (').first] ?? const <SkillReference>[];

  /// The repositories not featured, the most code first, so the bigger projects lead.
  List<RepoStats> get more {
    final Set<String> shown = <String>{
      for (final FeaturedProject f in featured) f.repo,
    };
    int size(RepoStats r) =>
        r.languages.values.fold(0, (int a, int b) => a + b);
    return repositories.where((RepoStats r) => !shown.contains(r.name)).toList()
      ..sort((RepoStats a, RepoStats b) => size(b).compareTo(size(a)));
  }

  /// Each featured project with its repository; one GitHub no longer lists is left out.
  List<(FeaturedProject, RepoStats)> get showcase =>
      <(FeaturedProject, RepoStats)>[
        for (final FeaturedProject f in featured)
          for (final RepoStats r in repositories)
            if (r.name == f.repo) (f, r),
      ];

  int get checksPassed =>
      repositories.fold(0, (int sum, RepoStats r) => sum + r.checksPassed);
  int get checksTotal => repositories.fold(
    0,
    (int sum, RepoStats r) => sum + r.checksPassed + r.checksFailed,
  );

  /// The [top] largest languages by share, the rest folded into one [other] row so the bars stay readable.
  List<LanguageShare> languageShares({int top = 8, required String other}) {
    final int total = languages.values.fold(0, (int a, int b) => a + b);
    if (total == 0) return const <LanguageShare>[];
    final List<MapEntry<String, int>> sorted = languages.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final List<LanguageShare> shares = <LanguageShare>[
      for (final MapEntry<String, int> e in sorted.take(top))
        (language: e.key, bytes: e.value, share: e.value / total),
    ];
    final int rest = sorted.skip(top).fold(0, (int a, e) => a + e.value);
    if (rest > 0) {
      shares.add((language: other, bytes: rest, share: rest / total));
    }
    return shares;
  }
}

/// [bytes] in B, kB, MB or GB (powers of 1000), at most one decimal, in [locale]'s digits: "4,7 MB" in German.
String formatBytes(int bytes, String locale) {
  const List<String> units = <String>['B', 'kB', 'MB', 'GB'];
  double value = bytes.toDouble();
  int unit = 0;
  while (value >= 1000 && unit < units.length - 1) {
    value /= 1000;
    unit++;
  }
  final NumberFormat number = NumberFormat.decimalPattern(locale)
    ..maximumFractionDigits = unit == 0 ? 0 : 1;
  return '${number.format(value)} ${units[unit]}';
}
