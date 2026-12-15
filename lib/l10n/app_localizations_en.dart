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
  String get follow => 'Visit page';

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
}
