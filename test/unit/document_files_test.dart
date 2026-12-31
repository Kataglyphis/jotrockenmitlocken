@TestOn('vm')
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every PDF the site offers is a PDF', () {
    final pdfs = Directory('assets/documents')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.pdf'));
    expect(pdfs, isNotEmpty);

    for (final pdf in pdfs) {
      final file = pdf.openSync();
      final start = String.fromCharCodes(file.readSync(5));
      file.closeSync();
      expect(start, '%PDF-', reason: pdf.path);
    }
  });

  // Only listed posts: a deploy's WebDAV sync also brings old copies the site does not show.
  test('every picture and film the posts in this repository show is there', () {
    final settings = File('assets/settings/blog_settings.json');
    // A post of ANThology names no file here; that package checks its own.
    final posts = (jsonDecode(settings.readAsStringSync()) as List<dynamic>)
        .map((post) => (post as Map<String, dynamic>)['filePath'])
        .whereType<String>()
        .where((path) => path.startsWith('assets/'))
        .map(File.new);
    expect(posts, isNotEmpty);

    final media = RegExp(r'\]\(([^)\s:]+\.(?:webp|png|jpe?g|gif|mp4|webm))\)');
    for (final post in posts) {
      final shown = media.allMatches(post.readAsStringSync());
      expect(shown, isNotEmpty, reason: post.path);
      for (final match in shown) {
        final file = File('${post.parent.path}/${match[1]}');
        expect(file.existsSync(), isTrue, reason: file.path);
      }
    }
  });

  test('every CSV file a post offers has the same columns in each row', () {
    final settings = File('assets/settings/blog_settings.json');
    final posts = jsonDecode(settings.readAsStringSync()) as List<dynamic>;
    final tables = posts
        .expand((post) => (post as Map<String, dynamic>)['docsDesc'] as List)
        .map((doc) => File('${doc['baseDir']}${doc['title']}'))
        .where((file) => file.path.endsWith('.csv'));
    expect(tables, isNotEmpty);

    final quoted = RegExp('"[^"]*"');
    for (final table in tables) {
      final commas = table
          .readAsLinesSync()
          .map((row) => ','.allMatches(row.replaceAll(quoted, '')).length)
          .toSet();
      expect(commas, hasLength(1), reason: table.path);
    }
  });
}
