@TestOn('vm')
library;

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
}
