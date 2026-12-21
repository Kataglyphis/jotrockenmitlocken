// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get homepage => 'Startseite';

  @override
  String get aboutme => 'Über mich';

  @override
  String get quotations => 'Zitate';

  @override
  String get books => 'Bücher';

  @override
  String get games => 'Spiele';

  @override
  String get gamesDescription =>
      'Bemerkenswerte Spiele und was es zu wissen gibt';

  @override
  String get booksDescription => 'Lesenswerte Bücher';

  @override
  String get films => 'Filme';

  @override
  String get filmsDescription => 'Sehenswerte Filme';

  @override
  String get data => 'Daten';

  @override
  String get documents => 'Dokumente';

  @override
  String get quotationsDescription =>
      'Sammlung verschiedener Zitate, die mich inspirieren oder über die ich einfach lachen kann';

  @override
  String get aiPlayground => 'KI Spielwiese';

  @override
  String get renderingPlayground => 'Rendering Spielwiese';

  @override
  String get homeIntro =>
      'Ich schreibe über Rendering und maschinelles Lernen und lege hier ab, was dabei entsteht.';

  @override
  String get homeReadBlog => 'Blog lesen';

  @override
  String get homeDocuments => 'Lebenslauf und Dokumente';

  @override
  String get homeEntriesHeading => 'Aus dem Blog';

  @override
  String get homeSourceCode => 'Quellcode';

  @override
  String get homeSkyCaption =>
      'Der Himmel, wie ihn eine Wüstenameise der Gattung Cataglyphis liest: Die Striche zeigen, wie sein Licht polarisiert ist, und daran findet die Ameise nach Hause. Zeige oder tippe auf den Himmel, um die Sonne zu verschieben.';

  @override
  String get homeSunNote =>
      'Die Sonne steht, wo sie jetzt steht; den Ort schätzt die Seite grob aus deiner Zeitzone.';

  @override
  String get homeSunSlider => 'Uhrzeit für den Sonnenstand';

  @override
  String get homePalette => 'Seite durchsuchen';

  @override
  String homeReadingTime(int minutes) {
    return '$minutes Min. Lesezeit';
  }

  @override
  String get paletteHint => 'Zu einer Seite springen oder ein Profil öffnen';

  @override
  String paletteNoMatch(String query) {
    return 'Nichts passt zu „$query“.';
  }

  @override
  String paletteOpenProfile(String name) {
    return '$name öffnen';
  }

  @override
  String get paletteRepository => 'Repository auf GitHub';

  @override
  String get paletteLightMode => 'Zum hellen Design wechseln';

  @override
  String get paletteDarkMode => 'Zum dunklen Design wechseln';

  @override
  String get paletteLanguage => 'Sprache';

  @override
  String get underTheHood => 'Unter der Haube';

  @override
  String get hoodIntro =>
      'Diese Zahlen entstehen bei jedem Deploy aus GitHub und den gemeinsamen Werkzeugen, nicht aus einem Lebenslauf.';

  @override
  String hoodAsOf(String date) {
    return 'Stand: $date';
  }

  @override
  String get hoodRepos =>
      'öffentliche Repositorys, alle von einem gemeinsamen Werkzeug-Hub gebaut und geprüft';

  @override
  String get hoodMutations =>
      'Mutationen: absichtlich eingebaute Fehler, von denen jeder einen Test rot machen muss';

  @override
  String get hoodTestSuites =>
      'Testsuiten allein für die gemeinsamen Build- und Prüfwerkzeuge';

  @override
  String get hoodChecks => 'CI-Checks gerade grün auf den Hauptzweigen';

  @override
  String get hoodLanguages => 'Woraus der Code besteht';

  @override
  String get hoodLanguagesNote =>
      'Anteil am Quelltext aller Repositorys, wie GitHub ihn misst.';

  @override
  String get hoodOther => 'Andere';

  @override
  String get hoodRepositories => 'Die Repositorys';

  @override
  String hoodChecksLine(int passed, int total) {
    return '$passed von $total Checks grün';
  }

  @override
  String get hoodNoChecks => 'keine Checks auf dem Hauptzweig';

  @override
  String hoodLoadError(String error) {
    return 'Die Zahlen ließen sich nicht laden: $error';
  }

  @override
  String get neuronsTitle => 'Neuronen zum Anfassen';

  @override
  String get neuronsTry => 'Selbst ausprobieren';

  @override
  String neuronsIntro(String accuracy) {
    return 'Zeichne eine Ziffer. Ein Netz mit 64 versteckten Neuronen liest sie, direkt in deinem Browser, ohne Server. Trainiert wurde es mit scripts/train_digit_model.py auf MNIST; es liest $accuracy der Testziffern richtig.';
  }

  @override
  String get neuronsDrawHere => 'Hier eine Ziffer zeichnen';

  @override
  String get neuronsUndo => 'Rückgängig';

  @override
  String get neuronsClear => 'Löschen';

  @override
  String get neuronsSees => 'Was das Netz sieht';

  @override
  String neuronsHidden(int count) {
    return '$count versteckte Neuronen';
  }

  @override
  String get neuronsGuess => 'Es liest';

  @override
  String neuronsLoadError(String error) {
    return 'Das Netz ließ sich nicht laden: $error';
  }

  @override
  String get colonyTitle => 'Eine Ameisenkolonie';

  @override
  String get colonyTry => 'Einer Kolonie beim Suchen zusehen';

  @override
  String colonyIntro(int count) {
    return '$count Ameisen suchen Futter. Keine kennt die Karte. Jede riecht drei Stellen vor sich und legt beim Laufen Duft: einen auf dem Hinweg, einen anderen auf dem Heimweg. Der Duft verfliegt, also bleiben nur Wege, die oft begangen werden. Tippe ins Feld, um Futter abzulegen, oder zeichne den Ameisen Wände in den Weg; der Radierer nimmt sie wieder weg.';
  }

  @override
  String get colonyFieldLabel =>
      'Das Ameisenfeld. Tippen legt Futter ab oder, mit Wand gewählt, eine Wand; Ziehen zeichnet Wände.';

  @override
  String get colonyRun => 'Starten';

  @override
  String get colonyPause => 'Anhalten';

  @override
  String get colonyReset => 'Neu beginnen';

  @override
  String get colonySpeed => 'Tempo';

  @override
  String get colonyAnts => 'Ameisen';

  @override
  String get colonyTool => 'Was das Feld ablegt';

  @override
  String get colonyToolFood => 'Futter';

  @override
  String get colonyToolWall => 'Wand';

  @override
  String get colonyToolErase => 'Radierer';

  @override
  String get colonySave => 'Bild speichern';

  @override
  String get colonyTrails => 'Spuren';

  @override
  String get colonyScent => 'Duft verfliegt';

  @override
  String get colonyScentFast => 'schnell';

  @override
  String get colonyScentNormal => 'normal';

  @override
  String get colonyScentSlow => 'langsam';

  @override
  String get colonyLegendNest => 'Nest';

  @override
  String get colonyLegendFood => 'Futter';

  @override
  String get colonyLegendAnt => 'Ameise';

  @override
  String get colonyLegendCarrying => 'Ameise mit Futter';

  @override
  String get colonyLegendHomeTrail => 'Spur nach Hause';

  @override
  String get colonyLegendFoodTrail => 'Spur zum Futter';

  @override
  String get colonyLegendWall => 'Wand';

  @override
  String colonyRate(int steps, int count) {
    return 'Futter im Nest je $steps Schritte; zuletzt $count';
  }

  @override
  String keyShortcut(String key) {
    return 'Tastenkürzel: $key';
  }

  @override
  String get keyDelete => 'Entf';

  @override
  String get keySpace => 'Leertaste';

  @override
  String get shortcutsTitle => 'Tastenkürzel';

  @override
  String colonyDelivered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Stück Futter im Nest',
      one: '1 Stück Futter im Nest',
      zero: 'Noch kein Futter im Nest',
    );
    return '$_temp0';
  }

  @override
  String get colonyCataglyphis =>
      'Cataglyphis, die Wüstenameise, nach der diese Seite heißt, macht das nicht. Auf heißem Sand verfliegt Duft in Sekunden. Sie zählt stattdessen ihre Schritte, liest Sonne und polarisierten Himmel und läuft geradewegs heim. Die Startseite zeichnet diese Spur.';

  @override
  String get projectsTitle => 'Projekte';

  @override
  String get projectsIntro =>
      'Was ich in meiner Freizeit baue, alles Open Source. Beschreibungen, Links und CI-Ergebnisse kommen bei jedem Deploy frisch von GitHub.';

  @override
  String get projectsTryLive => 'Live ausprobieren';

  @override
  String get projectsDocs => 'Dokumentation';

  @override
  String get projectsCopyClone => 'git-clone-Befehl kopieren';

  @override
  String get projectsSource => 'Quellcode';

  @override
  String get projectsLiveNote => 'Öffnet die Web-App auf ihrer eigenen Seite.';

  @override
  String projectsScreenshot(String name) {
    return 'Bildschirmfoto von $name';
  }

  @override
  String projectsLogo(String name) {
    return 'Logo von $name';
  }

  @override
  String projectsLoadError(String error) {
    return 'Die Projekte ließen sich nicht laden: $error';
  }

  @override
  String get projectsMoreHeading => 'Weitere Repositorys';

  @override
  String get projectsMoreIntro =>
      'Alles andere, was ich offen baue, das größte zuerst. Suche nach einem Wort oder wähle eine Sprache, um die Liste einzugrenzen.';

  @override
  String get projectsFilterAll => 'Alle';

  @override
  String get projectsFilterLabel => 'Hauptsprache';

  @override
  String get projectsSearch => 'Repositorys durchsuchen';

  @override
  String get projectsSearchClear => 'Suche leeren';

  @override
  String projectsMoreCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Repositorys',
      one: '1 Repository',
    );
    return '$_temp0';
  }

  @override
  String get neuronsSample => 'Beispiel zeichnen';

  @override
  String get neuronsChallenge => 'Spiel: Zeichne, was verlangt wird';

  @override
  String neuronsChallengeAsk(int digit) {
    return 'Zeichne eine $digit';
  }

  @override
  String neuronsChallengeHit(int digit) {
    return 'Das Netz liest deine $digit!';
  }

  @override
  String neuronsChallengeScore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count erkannt',
      one: '1 erkannt',
      zero: 'Noch keine erkannt',
    );
    return '$_temp0';
  }

  @override
  String get neuronsChallengeNext => 'Nächste Ziffer';

  @override
  String get neuronsChallengeSkip => 'Überspringen';

  @override
  String get neuronsChallengeStop => 'Spiel beenden';

  @override
  String get neuronsNothingYet => 'Noch nichts gezeichnet.';

  @override
  String neuronsReads(int digit, String share) {
    return 'Das Netz liest eine $digit ($share sicher).';
  }

  @override
  String get dataIntro =>
      'Was ich lese, schaue und spiele, und Sätze, die hängen geblieben sind.';

  @override
  String get sqliteTest => 'SQLite-Selbsttest';

  @override
  String get sqliteTestDescription =>
      'Prüft sqlite3 im Browser (WASM) mit einer Testabfrage.';

  @override
  String get documentsIntro =>
      'Mein Lebenslauf und beide Abschlussarbeiten, zum Öffnen oder Herunterladen.';

  @override
  String get cvGerman => 'Lebenslauf, Deutsch';

  @override
  String get cvEnglish => 'Lebenslauf, Englisch';

  @override
  String get masterThesis => 'Masterarbeit, Englisch';

  @override
  String get masterThesisTitle =>
      'Gestaltung von nutzeradaptiven Inhalten für Mixed Reality mit Hilfe von Eye- und Hand-Tracking';

  @override
  String get bachelorThesis => 'Bachelorarbeit, Deutsch';

  @override
  String get bachelorThesisTitle =>
      'Zeitlich stabile Blue-Noise-Fehlerverteilung im Bildraum für Echtzeitanwendungen';

  @override
  String get underTheHoodNav => 'Technik';
}
