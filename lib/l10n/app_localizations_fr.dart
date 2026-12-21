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
  String homeReadingTime(int minutes) {
    return '$minutes min de lecture';
  }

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
  String get paletteRepository => 'Dépôt sur GitHub';

  @override
  String get paletteLightMode => 'Passer au thème clair';

  @override
  String get paletteDarkMode => 'Passer au thème sombre';

  @override
  String get paletteLanguage => 'Langue';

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
  String get neuronsUndo => 'Annuler';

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

  @override
  String get colonyTitle => 'Une colonie de fourmis';

  @override
  String get colonyTry => 'Regarder une colonie fourrager';

  @override
  String colonyIntro(int count) {
    return '$count fourmis cherchent de la nourriture. Aucune ne connaît la carte. Chacune sent trois points devant elle et dépose une odeur en marchant : une à l\'aller, une autre au retour. L\'odeur s\'efface, donc seuls les chemins souvent parcourus restent. Touchez le terrain pour y poser de la nourriture, ou dessinez des murs sur le chemin des fourmis ; la gomme les efface.';
  }

  @override
  String get colonyFieldLabel =>
      'Le terrain des fourmis. Un appui pose de la nourriture ou, avec Mur choisi, un mur ; un glissé dessine des murs.';

  @override
  String get colonyRun => 'Lancer';

  @override
  String get colonyPause => 'Pause';

  @override
  String get colonyReset => 'Recommencer';

  @override
  String get colonySpeed => 'Vitesse';

  @override
  String get colonyAnts => 'Fourmis';

  @override
  String get colonyTool => 'Ce que le terrain reçoit';

  @override
  String get colonyToolFood => 'Nourriture';

  @override
  String get colonyToolWall => 'Mur';

  @override
  String get colonyToolErase => 'Gomme';

  @override
  String get colonySave => 'Enregistrer l’image';

  @override
  String get colonyTrails => 'Pistes';

  @override
  String get colonyScent => 'Le parfum s’évapore';

  @override
  String get colonyScentFast => 'vite';

  @override
  String get colonyScentNormal => 'normal';

  @override
  String get colonyScentSlow => 'lentement';

  @override
  String get colonyLegendNest => 'Nid';

  @override
  String get colonyLegendFood => 'Nourriture';

  @override
  String get colonyLegendAnt => 'Fourmi';

  @override
  String get colonyLegendCarrying => 'Fourmi chargée';

  @override
  String get colonyLegendHomeTrail => 'Piste vers le nid';

  @override
  String get colonyLegendFoodTrail => 'Piste vers la nourriture';

  @override
  String get colonyLegendWall => 'Mur';

  @override
  String colonyRate(int steps, int count) {
    return 'Nourriture rapportée tous les $steps pas ; dernière valeur $count';
  }

  @override
  String keyShortcut(String key) {
    return 'Raccourci : $key';
  }

  @override
  String get keyDelete => 'Suppr';

  @override
  String get keySpace => 'Espace';

  @override
  String get shortcutsTitle => 'Raccourcis clavier';

  @override
  String colonyDelivered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count morceaux au nid',
      one: '1 morceau au nid',
      zero: 'Rien encore au nid',
    );
    return '$_temp0';
  }

  @override
  String get colonyCataglyphis =>
      'Cataglyphis, la fourmi du désert qui a donné son nom à ce site, ne fait pas cela. Sur le sable brûlant, l\'odeur disparaît en quelques secondes. Elle compte ses pas, lit le soleil et le ciel polarisé, et rentre tout droit. La page d\'accueil dessine ce trajet.';

  @override
  String get projectsTitle => 'Projets';

  @override
  String get projectsIntro =>
      'Ce que je construis pendant mon temps libre, tout en open source. Les descriptions, liens et résultats de CI viennent de GitHub à chaque déploiement.';

  @override
  String get projectsTryLive => 'Essayer en direct';

  @override
  String get projectsDocs => 'Documentation';

  @override
  String get projectsCopyClone => 'Copier la commande git clone';

  @override
  String get projectsSource => 'Code source';

  @override
  String get projectsLiveNote =>
      'Ouvre l\'application web sur son propre site.';

  @override
  String projectsScreenshot(String name) {
    return 'Capture d\'écran de $name';
  }

  @override
  String projectsLogo(String name) {
    return 'Logo de $name';
  }

  @override
  String projectsLoadError(String error) {
    return 'Impossible de charger les projets : $error';
  }

  @override
  String get projectsMoreHeading => 'Autres dépôts';

  @override
  String get projectsMoreIntro =>
      'Tout ce que je construis d\'autre en open source, le plus grand d\'abord. Cherche un mot ou choisis un langage pour affiner la liste.';

  @override
  String get projectsFilterAll => 'Tous';

  @override
  String get projectsFilterLabel => 'Langage principal';

  @override
  String get projectsSearch => 'Chercher un dépôt';

  @override
  String get projectsSearchClear => 'Effacer la recherche';

  @override
  String projectsMoreCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dépôts',
      one: '1 dépôt',
    );
    return '$_temp0';
  }

  @override
  String get neuronsSample => 'Dessiner un exemple';

  @override
  String get neuronsChallenge => 'Jeu : dessinez ce qui est demandé';

  @override
  String neuronsChallengeAsk(int digit) {
    return 'Dessinez un $digit';
  }

  @override
  String neuronsChallengeHit(int digit) {
    return 'Le réseau lit votre $digit !';
  }

  @override
  String neuronsChallengeScore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lus',
      one: '1 lu',
      zero: 'Aucun lu',
    );
    return '$_temp0';
  }

  @override
  String get neuronsChallengeNext => 'Chiffre suivant';

  @override
  String get neuronsChallengeSkip => 'Passer';

  @override
  String get neuronsChallengeStop => 'Terminer le jeu';

  @override
  String get neuronsNothingYet => 'Rien n\'est encore dessiné.';

  @override
  String neuronsReads(int digit, String share) {
    return 'Le réseau lit un $digit (sûr à $share).';
  }

  @override
  String get dataIntro =>
      'Ce que je lis, regarde et joue, et les phrases qui me sont restées.';

  @override
  String get sqliteTest => 'Autotest SQLite';

  @override
  String get sqliteTestDescription =>
      'Vérifie sqlite3 dans le navigateur (WASM) avec une requête de test.';

  @override
  String get documentsIntro =>
      'Mon CV et mes deux mémoires, à ouvrir ou à télécharger.';

  @override
  String get cvGerman => 'CV, allemand';

  @override
  String get cvEnglish => 'CV, anglais';

  @override
  String get masterThesis => 'Mémoire de master, anglais';

  @override
  String get masterThesisTitle =>
      'Conception de contenus adaptés à l’utilisateur pour la réalité mixte grâce au suivi des yeux et des mains';

  @override
  String get bachelorThesis => 'Mémoire de licence, allemand';

  @override
  String get bachelorThesisTitle =>
      'Distribution d’erreur en bruit bleu, stable dans le temps, dans l’espace image pour le temps réel';

  @override
  String get underTheHoodNav => 'Technique';
}
