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
}
