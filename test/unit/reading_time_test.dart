// Keep the `_test.dart` suffix: package:test discovers nothing else, so a rename silently drops the suite.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jotrockenmitlocken/Pages/HomePage/reading_time.dart';

class _Bundle extends CachingAssetBundle {
  _Bundle(this.files);

  final Map<String, String> files;
  int reads = 0;

  @override
  Future<ByteData> load(String key) async {
    reads++;
    final String? text = files[key];
    if (text == null) throw StateError('no $key');
    return ByteData.sublistView(Uint8List.fromList(text.codeUnits));
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    reads++;
    final String? text = files[key];
    if (text == null) throw StateError('no $key');
    return text;
  }
}

void main() {
  test('prose counts, code blocks and markup do not', () {
    final String prose = List<String>.filled(450, 'Wort').join(' ');
    expect(readingMinutes(prose), 3);
    final String code = List<String>.filled(900, 'int x = 1;').join('\n');
    expect(readingMinutes('# Titel\n\n$prose\n\n```cpp\n$code\n```\n'), 3);
    expect(readingMinutes('![Bild](a/b/c/d.png) [Link](https://e.f/g/h)'), 1);
  });

  test('a short or empty post still reads as one minute', () {
    expect(readingMinutes(''), 1);
    expect(readingMinutes('Hallo Welt'), 1);
  });

  test('one read per post, a missing one gives null', () async {
    final _Bundle bundle = _Bundle(<String, String>{
      'post.md': List<String>.filled(201, 'w').join(' '),
    });
    final Future<int?> first = loadReadingMinutes('post.md', bundle);
    expect(identical(first, loadReadingMinutes('post.md', bundle)), isTrue);
    expect(await first, 2);
    expect(bundle.reads, 1);
    expect(await loadReadingMinutes('missing.md', bundle), isNull);
  });
}
