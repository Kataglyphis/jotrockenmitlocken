// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get homepage => 'Homepage';

  @override
  String get aboutme => 'About me';

  @override
  String get quotations => 'Quotations';

  @override
  String get books => 'Books';

  @override
  String get games => 'Games';

  @override
  String get gamesDescription => 'Funny Games and what there is to know about';

  @override
  String get booksDescription => 'Books worth reading';

  @override
  String get films => 'Films';

  @override
  String get filmsDescription => 'Films worth watching';

  @override
  String get data => 'Data';

  @override
  String get documents => 'Documents';

  @override
  String get quotationsDescription =>
      'Collection of various quotations I am inspired by or just can laugh about';

  @override
  String get aiPlayground => 'AI Playground';

  @override
  String get renderingPlayground => 'Rendering Playground';

  @override
  String get homeIntro =>
      'I write about rendering and machine learning, and keep what comes out of it here.';

  @override
  String get homeReadBlog => 'Read the blog';

  @override
  String get homeDocuments => 'CV and documents';

  @override
  String get homeEntriesHeading => 'From the blog';

  @override
  String get homeSourceCode => 'Source code';

  @override
  String get homeSkyCaption =>
      'The sky as a Cataglyphis desert ant reads it: the bars show how its light is polarized, and that is how the ant finds its way home. Point at or tap the sky to move the sun.';

  @override
  String get homeSunNote =>
      'The sun stands where it stands now; the place is a rough guess from your time zone.';

  @override
  String get homeSunSlider => 'Time of day for the sun';

  @override
  String get homePalette => 'Search the site';

  @override
  String homeReadingTime(int minutes) {
    return '$minutes min read';
  }

  @override
  String get paletteHint => 'Go to a page or open a profile';

  @override
  String paletteNoMatch(String query) {
    return 'Nothing matches “$query”.';
  }

  @override
  String paletteOpenProfile(String name) {
    return 'Open $name';
  }

  @override
  String get paletteRepository => 'Repository on GitHub';

  @override
  String get paletteLightMode => 'Switch to light mode';

  @override
  String get paletteDarkMode => 'Switch to dark mode';

  @override
  String get paletteLanguage => 'Language';

  @override
  String get underTheHood => 'Under the hood';

  @override
  String get hoodIntro =>
      'These numbers are collected on every deploy from GitHub and the shared tooling, not written into a CV.';

  @override
  String hoodAsOf(String date) {
    return 'As of $date';
  }

  @override
  String get hoodRepos =>
      'public repositories, all built and checked by one shared tooling hub';

  @override
  String get hoodMutations =>
      'mutations: bugs planted on purpose, each of which some test must catch';

  @override
  String get hoodTestSuites =>
      'test suites for the shared build and check tooling alone';

  @override
  String get hoodChecks => 'CI checks green on the main branches right now';

  @override
  String get hoodLanguages => 'What the code is made of';

  @override
  String get hoodLanguagesNote =>
      'Share of the source of all repositories, as GitHub measures it.';

  @override
  String get hoodOther => 'Other';

  @override
  String get hoodRepositories => 'The repositories';

  @override
  String hoodChecksLine(int passed, int total) {
    return '$passed of $total checks green';
  }

  @override
  String get hoodNoChecks => 'no checks on the main branch';

  @override
  String hoodLoadError(String error) {
    return 'The numbers could not be loaded: $error';
  }

  @override
  String get neuronsTitle => 'Neurons you can touch';

  @override
  String get neuronsTry => 'Try them yourself';

  @override
  String neuronsIntro(String accuracy) {
    return 'Draw a digit. A net with 64 hidden neurons reads it, right in your browser, with no server. It was trained with scripts/train_digit_model.py on MNIST and reads $accuracy of the test digits correctly.';
  }

  @override
  String get neuronsDrawHere => 'Draw a digit here';

  @override
  String get neuronsUndo => 'Undo';

  @override
  String get neuronsClear => 'Clear';

  @override
  String get neuronsSees => 'What the net sees';

  @override
  String neuronsHidden(int count) {
    return '$count hidden neurons';
  }

  @override
  String get neuronsGuess => 'It reads';

  @override
  String neuronsLoadError(String error) {
    return 'The net could not be loaded: $error';
  }

  @override
  String get colonyTitle => 'An ant colony';

  @override
  String get colonyTry => 'Watch a colony forage';

  @override
  String colonyIntro(int count) {
    return '$count ants search for food. None of them knows the map. Each one smells three spots ahead and lays scent as it walks: one scent on the way out, another on the way home. Scent fades, so only paths that ants keep using survive. Tap the field to put down food, or draw walls in the ants\' way; the eraser takes them away again.';
  }

  @override
  String get colonyFieldLabel =>
      'The ant field. A tap puts down food or, with Wall picked, a wall; a drag draws walls.';

  @override
  String get colonyRun => 'Run';

  @override
  String get colonyPause => 'Pause';

  @override
  String get colonyReset => 'Start over';

  @override
  String get colonySpeed => 'Speed';

  @override
  String get colonyAnts => 'Ants';

  @override
  String get colonyTool => 'What the field puts down';

  @override
  String get colonyToolFood => 'Food';

  @override
  String get colonyToolWall => 'Wall';

  @override
  String get colonyToolErase => 'Eraser';

  @override
  String get colonySave => 'Save picture';

  @override
  String get colonyTrails => 'Trails';

  @override
  String get colonyScent => 'Scent fades';

  @override
  String get colonyScentFast => 'fast';

  @override
  String get colonyScentNormal => 'normal';

  @override
  String get colonyScentSlow => 'slowly';

  @override
  String get colonyLegendNest => 'Nest';

  @override
  String get colonyLegendFood => 'Food';

  @override
  String get colonyLegendAnt => 'Ant';

  @override
  String get colonyLegendCarrying => 'Ant carrying food';

  @override
  String get colonyLegendHomeTrail => 'Trail home';

  @override
  String get colonyLegendFoodTrail => 'Trail to food';

  @override
  String get colonyLegendWall => 'Wall';

  @override
  String colonyRate(int steps, int count) {
    return 'Food brought home per $steps steps; latest $count';
  }

  @override
  String keyShortcut(String key) {
    return 'Shortcut: $key';
  }

  @override
  String get keyDelete => 'Delete';

  @override
  String get keySpace => 'Space';

  @override
  String get shortcutsTitle => 'Keyboard shortcuts';

  @override
  String colonyDelivered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pieces of food home',
      one: '1 piece of food home',
      zero: 'No food home yet',
    );
    return '$_temp0';
  }

  @override
  String get colonyCataglyphis =>
      'Cataglyphis, the desert ant this site is named after, does not do this. On hot sand, scent burns off within seconds. It counts its steps instead, reads the sun and the polarised sky, and walks straight home. The home page draws that trail.';

  @override
  String get projectsTitle => 'Projects';

  @override
  String get projectsIntro =>
      'What I build in my spare time, all open source. The descriptions, links and CI results come from GitHub on every deploy.';

  @override
  String get projectsTryLive => 'Try it live';

  @override
  String get projectsDocs => 'Documentation';

  @override
  String get projectsCopyClone => 'Copy the git clone command';

  @override
  String get projectsSource => 'Source code';

  @override
  String get projectsLiveNote => 'Opens the web app on its own site.';

  @override
  String projectsScreenshot(String name) {
    return 'Screenshot of $name';
  }

  @override
  String projectsLogo(String name) {
    return 'Logo of $name';
  }

  @override
  String projectsLoadError(String error) {
    return 'The projects could not be loaded: $error';
  }

  @override
  String get projectsMoreHeading => 'More repositories';

  @override
  String get projectsMoreIntro =>
      'Everything else I build in the open, the biggest first. Search for a word or pick a language to narrow it down.';

  @override
  String get projectsFilterAll => 'All';

  @override
  String get projectsFilterLabel => 'Main language';

  @override
  String get projectsSearch => 'Search repositories';

  @override
  String get projectsSearchClear => 'Clear the search';

  @override
  String projectsMoreCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count repositories',
      one: '1 repository',
    );
    return '$_temp0';
  }

  @override
  String get neuronsSample => 'Draw an example';

  @override
  String get neuronsChallenge => 'Play: draw what is asked';

  @override
  String neuronsChallengeAsk(int digit) {
    return 'Draw a $digit';
  }

  @override
  String neuronsChallengeHit(int digit) {
    return 'The net reads your $digit!';
  }

  @override
  String neuronsChallengeScore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count read',
      one: '1 read',
      zero: 'None read yet',
    );
    return '$_temp0';
  }

  @override
  String get neuronsChallengeNext => 'Next digit';

  @override
  String get neuronsChallengeSkip => 'Skip';

  @override
  String get neuronsChallengeStop => 'End the game';

  @override
  String get neuronsNothingYet => 'Nothing drawn yet.';

  @override
  String neuronsReads(int digit, String share) {
    return 'The net reads a $digit ($share sure).';
  }

  @override
  String get dataIntro =>
      'What I read, watch and play, and the sentences that stayed with me.';

  @override
  String get sqliteTest => 'SQLite self test';

  @override
  String get sqliteTestDescription =>
      'Checks sqlite3 in the browser (WASM) with a test query.';

  @override
  String get documentsIntro => 'My CV and both theses, to open or download.';

  @override
  String get cvGerman => 'CV, German';

  @override
  String get cvEnglish => 'CV, English';

  @override
  String get masterThesis => 'Master\'s thesis, English';

  @override
  String get masterThesisTitle =>
      'Designing User-adaptive Content for Mixed Reality Using Eye and Hand Tracking';

  @override
  String get bachelorThesis => 'Bachelor\'s thesis, German';

  @override
  String get bachelorThesisTitle =>
      'Temporally stable blue noise error distribution in image space for real-time applications';

  @override
  String get underTheHoodNav => 'Engineering';
}
