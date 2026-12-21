import 'package:flutter/services.dart';

/// Words a reader takes in per minute of prose.
const int wordsPerMinute = 200;

final RegExp _fence = RegExp(r'^\s*(```|~~~)');
final RegExp _markup = RegExp(
  r'!\[[^\]]*\]\([^)]*\)|<[^>]+>|\]\([^)]*\)|[#>*_`|\[\]-]',
);
final RegExp _word = RegExp(r'[\p{L}\p{N}]+', unicode: true);

/// Minutes to read [markdown]'s prose, at least one: code blocks, images, links' targets and markup do not count.
int readingMinutes(String markdown) {
  int words = 0;
  bool inCode = false;
  for (final String line in markdown.split('\n')) {
    if (_fence.hasMatch(line)) {
      inCode = !inCode;
      continue;
    }
    if (inCode) continue;
    words += _word.allMatches(line.replaceAll(_markup, ' ')).length;
  }
  return (words / wordsPerMinute).ceil().clamp(1, 999);
}

final Map<String, Future<int?>> _minutes = <String, Future<int?>>{};

/// [readingMinutes] of the bundled post at [assetPath], the same future for every caller; null if it cannot be read,
/// and then tried again on the next call.
Future<int?> loadReadingMinutes(String assetPath, [AssetBundle? bundle]) =>
    _minutes[assetPath] ??= (bundle ?? rootBundle)
        .loadString(assetPath)
        .then<int?>(readingMinutes)
        .catchError((Object _) {
          _minutes.remove(assetPath);
          return null;
        });
