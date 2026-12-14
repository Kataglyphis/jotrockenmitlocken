/// One public repository as `scripts/collect_engineering_stats.py` saw it.
class RepoStats {
  const RepoStats({
    required this.name,
    required this.description,
    required this.url,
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
    );
  }

  final DateTime generatedAt;
  final int mutations;
  final int testSuites;
  final Map<String, int> languages;
  final List<RepoStats> repositories;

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
