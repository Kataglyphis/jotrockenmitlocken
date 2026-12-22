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
