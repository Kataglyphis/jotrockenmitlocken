import 'package:anthology/user_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jotrockenmitlocken/profile.dart';

void main() {
  final Map<String, dynamic> profile = <String, dynamic>{
    'firstName': 'Ada',
    'lastName': 'Lovelace',
    'businessEmail': 'ada@example.org',
    'quotation': 'Q',
    'photo': 'profile/photo.jpg',
    'skills': <String, dynamic>{
      'de': 'profile/skills/de.json',
      'en': 'profile/skills/en.json',
    },
    'links': <String, dynamic>{
      'GitHub': 'https://www.github.com/ada/',
      'Stack Overflow': 'https://stackoverflow.com/users/1',
      'PayPal': 'https://www.paypal.me/Ada',
    },
  };

  test('paths get the submodule in front, and names come through', () {
    final UserSettings s = parseKataglyphisProfile(profile, root: 'x/K');
    expect(s.myName, 'Ada Lovelace');
    expect(s.businessEmail, 'ada@example.org');
    expect(s.myQuotation, 'Q');
    expect(s.assetPathImgOfMe, 'x/K/profile/photo.jpg');
    expect(s.aboutMeFileDe, 'x/K/profile/skills/de.json');
    expect(s.aboutMeFileEn, 'x/K/profile/skills/en.json');
    expect(s.aboutMeFileFr, isNull);
  });

  test('only links with a footer icon reach the footer, in order', () {
    final UserSettings s = parseKataglyphisProfile(profile);
    expect(s.socialMediaLinksConfig!.keys, <String>['GitHub', 'PayPal']);
    expect(s.socialMediaLinksConfig!['GitHub']!.host, 'www.github.com');
    // getFullPathToGithubRepo appends the repository to this path.
    expect(s.getFullPathToGithubRepo('ANThology').path, 'ada/ANThology');
  });

  test('a link must be a full https URL', () {
    expect(linkConfig('https://www.paypal.me/Ada').path, 'Ada');
    expect(() => linkConfig('http://example.org/a'), throwsFormatException);
    expect(() => linkConfig('www.example.org/a'), throwsFormatException);
  });
}
