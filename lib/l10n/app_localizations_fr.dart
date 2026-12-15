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

  @override
  String get homeIntro =>
      'J\'écris sur le rendu et l\'apprentissage automatique, et je garde ici ce qui en sort.';

  @override
  String get homeReadBlog => 'Lire le blog';

  @override
  String get homeDocuments => 'CV et documents';

  @override
  String get homeEntriesHeading => 'Extraits du blog';

  @override
  String get homeSourceCode => 'Code source';

  @override
  String get homeSkyCaption =>
      'Le ciel tel que le lit une fourmi du désert Cataglyphis : les traits montrent la polarisation de sa lumière, et c\'est ainsi que la fourmi retrouve son nid. Pointez ou touchez le ciel pour déplacer le soleil.';

  @override
  String get homeSunNote =>
      'Le soleil est là où il est maintenant ; le lieu est estimé à partir de votre fuseau horaire.';

  @override
  String get homeSunSlider => 'Heure pour la position du soleil';

  @override
  String get homePalette => 'Chercher sur le site';

  @override
  String get paletteHint => 'Aller à une page ou ouvrir un profil';

  @override
  String paletteNoMatch(String query) {
    return 'Rien ne correspond à « $query ».';
  }

  @override
  String paletteOpenProfile(String name) {
    return 'Ouvrir $name';
  }

  @override
  String get underTheHood => 'Sous le capot';

  @override
  String get hoodIntro =>
      'Ces chiffres sont collectés à chaque déploiement depuis GitHub et l\'outillage commun, pas écrits dans un CV.';

  @override
  String hoodAsOf(String date) {
    return 'Au $date';
  }

  @override
  String get hoodRepos =>
      'dépôts publics, tous construits et vérifiés par un même hub d\'outillage';

  @override
  String get hoodMutations =>
      'mutations : des bogues placés exprès, que chaque fois un test doit détecter';

  @override
  String get hoodTestSuites =>
      'suites de tests pour le seul outillage commun de build et de vérification';

  @override
  String get hoodChecks =>
      'vérifications CI au vert sur les branches principales';

  @override
  String get hoodLanguages => 'De quoi le code est fait';

  @override
  String get hoodLanguagesNote =>
      'Part du code source de tous les dépôts, mesurée par GitHub.';

  @override
  String get hoodOther => 'Autres';

  @override
  String get hoodRepositories => 'Les dépôts';

  @override
  String hoodChecksLine(int passed, int total) {
    return '$passed sur $total vérifications au vert';
  }

  @override
  String get hoodNoChecks => 'aucune vérification sur la branche principale';

  @override
  String hoodLoadError(String error) {
    return 'Impossible de charger les chiffres : $error';
  }

  @override
  String get neuronsTitle => 'Des neurones à toucher';

  @override
  String get neuronsTry => 'Essayez vous-même';

  @override
  String neuronsIntro(String accuracy) {
    return 'Dessinez un chiffre. Un réseau de 64 neurones cachés le lit, directement dans votre navigateur, sans serveur. Il a été entraîné avec scripts/train_digit_model.py sur MNIST et lit correctement $accuracy des chiffres de test.';
  }

  @override
  String get neuronsDrawHere => 'Dessinez un chiffre ici';

  @override
  String get neuronsClear => 'Effacer';

  @override
  String get neuronsSees => 'Ce que voit le réseau';

  @override
  String neuronsHidden(int count) {
    return '$count neurones cachés';
  }

  @override
  String get neuronsGuess => 'Il lit';

  @override
  String neuronsLoadError(String error) {
    return 'Impossible de charger le réseau : $error';
  }
}
