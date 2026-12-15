import 'package:anthology/SocialMedia/Settings/social_media_settings.dart';
import 'package:anthology/Url/external_link_config.dart';
import 'package:anthology/user_settings.dart';

/// Where the Kataglyphis repository, the one source of the owner's details, is mounted.
const String kataglyphisRoot = 'third_party/Kataglyphis';

/// The owner's details, in that repository.
const String profilePath = '$kataglyphisRoot/profile/profile.json';

/// Turns `profile/profile.json` into ANThology's [UserSettings].
///
/// Its paths are relative to the repository's root, so they get [root] in front. Only the links
/// ANThology has an icon for reach the footer; the rest belong to other consumers.
UserSettings parseKataglyphisProfile(
  Object? json, {
  String root = kataglyphisRoot,
}) {
  final Map<String, dynamic> p = json as Map<String, dynamic>;
  final Map<String, dynamic> skills = p['skills'] as Map<String, dynamic>;
  final Map<String, dynamic> links = p['links'] as Map<String, dynamic>;
  String asset(String relative) => '$root/$relative';
  return UserSettings(
    firstName: p['firstName'] as String,
    lastName: p['lastName'] as String,
    businessEmail: p['businessEmail'] as String,
    myQuotation: p['quotation'] as String,
    assetPathImgOfMe: asset(p['photo'] as String),
    aboutMeFileDe: asset(skills['de'] as String),
    aboutMeFileEn: asset(skills['en'] as String),
    aboutMeFileFr: skills['fr'] == null ? null : asset(skills['fr'] as String),
    socialMediaLinksConfig: <String, ExternalLinkConfig>{
      for (final MapEntry<String, dynamic> link in links.entries)
        if (socialMediaIcons.containsKey(link.key))
          link.key: linkConfig(link.value as String),
    },
  );
}

/// A full `https://` URL as ANThology's host and path, the path without its leading slash.
ExternalLinkConfig linkConfig(String url) {
  final Uri uri = Uri.parse(url);
  if (uri.scheme != 'https' || uri.host.isEmpty) {
    throw FormatException('not an https URL', url);
  }
  final String path = uri.path.startsWith('/')
      ? uri.path.substring(1)
      : uri.path;
  return ExternalLinkConfig(host: uri.host, path: path);
}
