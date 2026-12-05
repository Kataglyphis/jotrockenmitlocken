// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get homepage => 'Accueil';

  @override
  String get aboutme => 'À propos de moi';

  @override
  String get quotations => 'Citations';

  @override
  String get books => 'Livres';

  @override
  String get games => 'Jeux';

  @override
  String get gamesDescription => 'Jeux amusants et ce qu\'il y a à savoir';

  @override
  String get booksDescription => 'Livres qui valent la peine d\'être lus';

  @override
  String get films => 'Films';

  @override
  String get filmsDescription => 'Films qui valent la peine d\'être vus';

  @override
  String get data => 'Données';

  @override
  String get documents => 'Documents';

  @override
  String get quotationsDescription =>
      'Collection de diverses citations qui m\'inspirent ou qui me font simplement rire';

  @override
  String get aiPlayground => 'Terrain de jeu IA';

  @override
  String get renderingPlayground => 'Terrain de jeu de rendu';

  @override
  String get follow => 'Voir la page';
}
