// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @homepage.
  ///
  /// In en, this message translates to:
  /// **'Homepage'**
  String get homepage;

  /// No description provided for @aboutme.
  ///
  /// In en, this message translates to:
  /// **'About me'**
  String get aboutme;

  /// No description provided for @quotations.
  ///
  /// In en, this message translates to:
  /// **'Quotations'**
  String get quotations;

  /// No description provided for @books.
  ///
  /// In en, this message translates to:
  /// **'Books'**
  String get books;

  /// No description provided for @games.
  ///
  /// In en, this message translates to:
  /// **'Games'**
  String get games;

  /// No description provided for @gamesDescription.
  ///
  /// In en, this message translates to:
  /// **'Funny Games and what there is to know about'**
  String get gamesDescription;

  /// No description provided for @booksDescription.
  ///
  /// In en, this message translates to:
  /// **'Books worth reading'**
  String get booksDescription;

  /// No description provided for @films.
  ///
  /// In en, this message translates to:
  /// **'Films'**
  String get films;

  /// No description provided for @filmsDescription.
  ///
  /// In en, this message translates to:
  /// **'Films worth watching'**
  String get filmsDescription;

  /// No description provided for @data.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get data;

  /// No description provided for @documents.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get documents;

  /// No description provided for @quotationsDescription.
  ///
  /// In en, this message translates to:
  /// **'Collection of various quotations I am inspired by or just can laugh about'**
  String get quotationsDescription;

  /// No description provided for @aiPlayground.
  ///
  /// In en, this message translates to:
  /// **'AI Playground'**
  String get aiPlayground;

  /// No description provided for @renderingPlayground.
  ///
  /// In en, this message translates to:
  /// **'Rendering Playground'**
  String get renderingPlayground;

  /// No description provided for @homeIntro.
  ///
  /// In en, this message translates to:
  /// **'I write about rendering and machine learning, and keep what comes out of it here.'**
  String get homeIntro;

  /// No description provided for @homeReadBlog.
  ///
  /// In en, this message translates to:
  /// **'Read the blog'**
  String get homeReadBlog;

  /// No description provided for @homeDocuments.
  ///
  /// In en, this message translates to:
  /// **'CV and documents'**
  String get homeDocuments;

  /// No description provided for @homeEntriesHeading.
  ///
  /// In en, this message translates to:
  /// **'From the blog'**
  String get homeEntriesHeading;

  /// No description provided for @homeSourceCode.
  ///
  /// In en, this message translates to:
  /// **'Source code'**
  String get homeSourceCode;

  /// No description provided for @homeSkyCaption.
  ///
  /// In en, this message translates to:
  /// **'The sky as a Cataglyphis desert ant reads it: the bars show how its light is polarized, and that is how the ant finds its way home. Point at or tap the sky to move the sun.'**
  String get homeSkyCaption;

  /// No description provided for @homeSunNote.
  ///
  /// In en, this message translates to:
  /// **'The sun stands where it stands now; the place is a rough guess from your time zone.'**
  String get homeSunNote;

  /// No description provided for @homeSunSlider.
  ///
  /// In en, this message translates to:
  /// **'Time of day for the sun'**
  String get homeSunSlider;

  /// No description provided for @homePalette.
  ///
  /// In en, this message translates to:
  /// **'Search the site'**
  String get homePalette;

  /// Estimated reading time of a blog post, beside its date on the start page.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min read'**
  String homeReadingTime(int minutes);

  /// No description provided for @paletteHint.
  ///
  /// In en, this message translates to:
  /// **'Go to a page or open a profile'**
  String get paletteHint;

  /// No description provided for @paletteNoMatch.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches “{query}”.'**
  String paletteNoMatch(String query);

  /// No description provided for @paletteOpenProfile.
  ///
  /// In en, this message translates to:
  /// **'Open {name}'**
  String paletteOpenProfile(String name);

  /// No description provided for @paletteRepository.
  ///
  /// In en, this message translates to:
  /// **'Repository on GitHub'**
  String get paletteRepository;

  /// Palette command that turns the light theme on.
  ///
  /// In en, this message translates to:
  /// **'Switch to light mode'**
  String get paletteLightMode;

  /// Palette command that turns the dark theme on.
  ///
  /// In en, this message translates to:
  /// **'Switch to dark mode'**
  String get paletteDarkMode;

  /// Second line under a palette command that switches to the named language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get paletteLanguage;

  /// No description provided for @underTheHood.
  ///
  /// In en, this message translates to:
  /// **'Under the hood'**
  String get underTheHood;

  /// No description provided for @hoodIntro.
  ///
  /// In en, this message translates to:
  /// **'These numbers are collected on every deploy from GitHub and the shared tooling, not written into a CV.'**
  String get hoodIntro;

  /// No description provided for @hoodAsOf.
  ///
  /// In en, this message translates to:
  /// **'As of {date}'**
  String hoodAsOf(String date);

  /// No description provided for @hoodRepos.
  ///
  /// In en, this message translates to:
  /// **'public repositories, all built and checked by one shared tooling hub'**
  String get hoodRepos;

  /// No description provided for @hoodMutations.
  ///
  /// In en, this message translates to:
  /// **'mutations: bugs planted on purpose, each of which some test must catch'**
  String get hoodMutations;

  /// No description provided for @hoodTestSuites.
  ///
  /// In en, this message translates to:
  /// **'test suites for the shared build and check tooling alone'**
  String get hoodTestSuites;

  /// No description provided for @hoodChecks.
  ///
  /// In en, this message translates to:
  /// **'CI checks green on the main branches right now'**
  String get hoodChecks;

  /// No description provided for @hoodLanguages.
  ///
  /// In en, this message translates to:
  /// **'What the code is made of'**
  String get hoodLanguages;

  /// No description provided for @hoodLanguagesNote.
  ///
  /// In en, this message translates to:
  /// **'Share of the source of all repositories, as GitHub measures it.'**
  String get hoodLanguagesNote;

  /// No description provided for @hoodOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get hoodOther;

  /// No description provided for @hoodRepositories.
  ///
  /// In en, this message translates to:
  /// **'The repositories'**
  String get hoodRepositories;

  /// No description provided for @hoodChecksLine.
  ///
  /// In en, this message translates to:
  /// **'{passed} of {total} checks green'**
  String hoodChecksLine(int passed, int total);

  /// No description provided for @hoodNoChecks.
  ///
  /// In en, this message translates to:
  /// **'no checks on the main branch'**
  String get hoodNoChecks;

  /// No description provided for @hoodLoadError.
  ///
  /// In en, this message translates to:
  /// **'The numbers could not be loaded: {error}'**
  String hoodLoadError(String error);

  /// No description provided for @neuronsTitle.
  ///
  /// In en, this message translates to:
  /// **'Neurons you can touch'**
  String get neuronsTitle;

  /// No description provided for @neuronsTry.
  ///
  /// In en, this message translates to:
  /// **'Try them yourself'**
  String get neuronsTry;

  /// No description provided for @neuronsIntro.
  ///
  /// In en, this message translates to:
  /// **'Draw a digit. A net with 64 hidden neurons reads it, right in your browser, with no server. It was trained with scripts/train_digit_model.py on MNIST and reads {accuracy} of the test digits correctly.'**
  String neuronsIntro(String accuracy);

  /// No description provided for @neuronsDrawHere.
  ///
  /// In en, this message translates to:
  /// **'Draw a digit here'**
  String get neuronsDrawHere;

  /// No description provided for @neuronsUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get neuronsUndo;

  /// No description provided for @neuronsClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get neuronsClear;

  /// No description provided for @neuronsSees.
  ///
  /// In en, this message translates to:
  /// **'What the net sees'**
  String get neuronsSees;

  /// No description provided for @neuronsHidden.
  ///
  /// In en, this message translates to:
  /// **'{count} hidden neurons'**
  String neuronsHidden(int count);

  /// No description provided for @neuronsGuess.
  ///
  /// In en, this message translates to:
  /// **'It reads'**
  String get neuronsGuess;

  /// No description provided for @neuronsLoadError.
  ///
  /// In en, this message translates to:
  /// **'The net could not be loaded: {error}'**
  String neuronsLoadError(String error);

  /// No description provided for @colonyTitle.
  ///
  /// In en, this message translates to:
  /// **'An ant colony'**
  String get colonyTitle;

  /// No description provided for @colonyTry.
  ///
  /// In en, this message translates to:
  /// **'Watch a colony forage'**
  String get colonyTry;

  /// No description provided for @colonyIntro.
  ///
  /// In en, this message translates to:
  /// **'{count} ants search for food. None of them knows the map. Each one smells three spots ahead and lays scent as it walks: one scent on the way out, another on the way home. Scent fades, so only paths that ants keep using survive. Tap the field to put down food, or draw walls in the ants\' way; the eraser takes them away again.'**
  String colonyIntro(int count);

  /// No description provided for @colonyFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'The ant field. A tap puts down food or, with Wall picked, a wall; a drag draws walls.'**
  String get colonyFieldLabel;

  /// No description provided for @colonyRun.
  ///
  /// In en, this message translates to:
  /// **'Run'**
  String get colonyRun;

  /// No description provided for @colonyPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get colonyPause;

  /// No description provided for @colonyReset.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get colonyReset;

  /// No description provided for @colonySpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get colonySpeed;

  /// Label of the choice of colony size on the colony page.
  ///
  /// In en, this message translates to:
  /// **'Ants'**
  String get colonyAnts;

  /// Label of the choice between putting down food and drawing walls on the colony field.
  ///
  /// In en, this message translates to:
  /// **'What the field puts down'**
  String get colonyTool;

  /// No description provided for @colonyToolFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get colonyToolFood;

  /// No description provided for @colonyToolWall.
  ///
  /// In en, this message translates to:
  /// **'Wall'**
  String get colonyToolWall;

  /// Tool that rubs out walls on the colony field.
  ///
  /// In en, this message translates to:
  /// **'Eraser'**
  String get colonyToolErase;

  /// Button that saves the colony field as a PNG picture.
  ///
  /// In en, this message translates to:
  /// **'Save picture'**
  String get colonySave;

  /// Switch that shows or hides the scent trails on the colony field.
  ///
  /// In en, this message translates to:
  /// **'Trails'**
  String get colonyTrails;

  /// Label of the choice how fast the colony's scent trails fade.
  ///
  /// In en, this message translates to:
  /// **'Scent fades'**
  String get colonyScent;

  /// Scent fades fast.
  ///
  /// In en, this message translates to:
  /// **'fast'**
  String get colonyScentFast;

  /// Scent fades at the usual rate.
  ///
  /// In en, this message translates to:
  /// **'normal'**
  String get colonyScentNormal;

  /// Scent fades slowly.
  ///
  /// In en, this message translates to:
  /// **'slowly'**
  String get colonyScentSlow;

  /// Legend under the colony field: what each colour means.
  ///
  /// In en, this message translates to:
  /// **'Nest'**
  String get colonyLegendNest;

  /// No description provided for @colonyLegendFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get colonyLegendFood;

  /// No description provided for @colonyLegendAnt.
  ///
  /// In en, this message translates to:
  /// **'Ant'**
  String get colonyLegendAnt;

  /// No description provided for @colonyLegendCarrying.
  ///
  /// In en, this message translates to:
  /// **'Ant carrying food'**
  String get colonyLegendCarrying;

  /// No description provided for @colonyLegendHomeTrail.
  ///
  /// In en, this message translates to:
  /// **'Trail home'**
  String get colonyLegendHomeTrail;

  /// No description provided for @colonyLegendFoodTrail.
  ///
  /// In en, this message translates to:
  /// **'Trail to food'**
  String get colonyLegendFoodTrail;

  /// No description provided for @colonyLegendWall.
  ///
  /// In en, this message translates to:
  /// **'Wall'**
  String get colonyLegendWall;

  /// Label of the sparkline of food delivered over time on the colony page.
  ///
  /// In en, this message translates to:
  /// **'Food brought home per {steps} steps; latest {count}'**
  String colonyRate(int steps, int count);

  /// Tooltip naming a control's keyboard shortcut.
  ///
  /// In en, this message translates to:
  /// **'Shortcut: {key}'**
  String keyShortcut(String key);

  /// The Delete key's name as printed on this language's keyboards.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get keyDelete;

  /// The space bar's name.
  ///
  /// In en, this message translates to:
  /// **'Space'**
  String get keySpace;

  /// Title of the dialog listing a page's keyboard shortcuts.
  ///
  /// In en, this message translates to:
  /// **'Keyboard shortcuts'**
  String get shortcutsTitle;

  /// No description provided for @colonyDelivered.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No food home yet} =1{1 piece of food home} other{{count} pieces of food home}}'**
  String colonyDelivered(int count);

  /// No description provided for @colonyCataglyphis.
  ///
  /// In en, this message translates to:
  /// **'Cataglyphis, the desert ant this site is named after, does not do this. On hot sand, scent burns off within seconds. It counts its steps instead, reads the sun and the polarised sky, and walks straight home. The home page draws that trail.'**
  String get colonyCataglyphis;

  /// No description provided for @projectsTitle.
  ///
  /// In en, this message translates to:
  /// **'Projects'**
  String get projectsTitle;

  /// No description provided for @projectsIntro.
  ///
  /// In en, this message translates to:
  /// **'What I build in my spare time, all open source. The descriptions, links and CI results come from GitHub on every deploy.'**
  String get projectsIntro;

  /// No description provided for @projectsTryLive.
  ///
  /// In en, this message translates to:
  /// **'Try it live'**
  String get projectsTryLive;

  /// No description provided for @projectsDocs.
  ///
  /// In en, this message translates to:
  /// **'Documentation'**
  String get projectsDocs;

  /// Tooltip of the button on a repository card that copies its git clone command.
  ///
  /// In en, this message translates to:
  /// **'Copy the git clone command'**
  String get projectsCopyClone;

  /// No description provided for @projectsSource.
  ///
  /// In en, this message translates to:
  /// **'Source code'**
  String get projectsSource;

  /// No description provided for @projectsLiveNote.
  ///
  /// In en, this message translates to:
  /// **'Opens the web app on its own site.'**
  String get projectsLiveNote;

  /// No description provided for @projectsScreenshot.
  ///
  /// In en, this message translates to:
  /// **'Screenshot of {name}'**
  String projectsScreenshot(String name);

  /// No description provided for @projectsLogo.
  ///
  /// In en, this message translates to:
  /// **'Logo of {name}'**
  String projectsLogo(String name);

  /// No description provided for @projectsLoadError.
  ///
  /// In en, this message translates to:
  /// **'The projects could not be loaded: {error}'**
  String projectsLoadError(String error);

  /// No description provided for @projectsMoreHeading.
  ///
  /// In en, this message translates to:
  /// **'More repositories'**
  String get projectsMoreHeading;

  /// No description provided for @projectsMoreIntro.
  ///
  /// In en, this message translates to:
  /// **'Everything else I build in the open, the biggest first. Search for a word or pick a language to narrow it down.'**
  String get projectsMoreIntro;

  /// No description provided for @projectsFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get projectsFilterAll;

  /// No description provided for @projectsFilterLabel.
  ///
  /// In en, this message translates to:
  /// **'Main language'**
  String get projectsFilterLabel;

  /// Hint of the search field above the projects page's repository cards.
  ///
  /// In en, this message translates to:
  /// **'Search repositories'**
  String get projectsSearch;

  /// Tooltip of the button that empties that search field.
  ///
  /// In en, this message translates to:
  /// **'Clear the search'**
  String get projectsSearchClear;

  /// No description provided for @projectsMoreCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 repository} other{{count} repositories}}'**
  String projectsMoreCount(int count);

  /// No description provided for @neuronsSample.
  ///
  /// In en, this message translates to:
  /// **'Draw an example'**
  String get neuronsSample;

  /// Button that starts the digit game.
  ///
  /// In en, this message translates to:
  /// **'Play: draw what is asked'**
  String get neuronsChallenge;

  /// The digit the game asks for.
  ///
  /// In en, this message translates to:
  /// **'Draw a {digit}'**
  String neuronsChallengeAsk(int digit);

  /// Said when the net reads the asked digit sure enough.
  ///
  /// In en, this message translates to:
  /// **'The net reads your {digit}!'**
  String neuronsChallengeHit(int digit);

  /// How many asked digits were read.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{None read yet} =1{1 read} other{{count} read}}'**
  String neuronsChallengeScore(int count);

  /// Button for the next asked digit.
  ///
  /// In en, this message translates to:
  /// **'Next digit'**
  String get neuronsChallengeNext;

  /// Button that skips the asked digit.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get neuronsChallengeSkip;

  /// Tooltip of the button that ends the game.
  ///
  /// In en, this message translates to:
  /// **'End the game'**
  String get neuronsChallengeStop;

  /// No description provided for @neuronsNothingYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing drawn yet.'**
  String get neuronsNothingYet;

  /// No description provided for @neuronsReads.
  ///
  /// In en, this message translates to:
  /// **'The net reads a {digit} ({share} sure).'**
  String neuronsReads(int digit, String share);

  /// No description provided for @dataIntro.
  ///
  /// In en, this message translates to:
  /// **'What I read, watch and play, and the sentences that stayed with me.'**
  String get dataIntro;

  /// No description provided for @sqliteTest.
  ///
  /// In en, this message translates to:
  /// **'SQLite self test'**
  String get sqliteTest;

  /// No description provided for @sqliteTestDescription.
  ///
  /// In en, this message translates to:
  /// **'Checks sqlite3 in the browser (WASM) with a test query.'**
  String get sqliteTestDescription;

  /// No description provided for @documentsIntro.
  ///
  /// In en, this message translates to:
  /// **'My CV and both theses, to open or download.'**
  String get documentsIntro;

  /// No description provided for @cvGerman.
  ///
  /// In en, this message translates to:
  /// **'CV, German'**
  String get cvGerman;

  /// No description provided for @cvEnglish.
  ///
  /// In en, this message translates to:
  /// **'CV, English'**
  String get cvEnglish;

  /// No description provided for @masterThesis.
  ///
  /// In en, this message translates to:
  /// **'Master\'s thesis, English'**
  String get masterThesis;

  /// No description provided for @masterThesisTitle.
  ///
  /// In en, this message translates to:
  /// **'Designing User-adaptive Content for Mixed Reality Using Eye and Hand Tracking'**
  String get masterThesisTitle;

  /// No description provided for @bachelorThesis.
  ///
  /// In en, this message translates to:
  /// **'Bachelor\'s thesis, German'**
  String get bachelorThesis;

  /// No description provided for @bachelorThesisTitle.
  ///
  /// In en, this message translates to:
  /// **'Temporally stable blue noise error distribution in image space for real-time applications'**
  String get bachelorThesisTitle;

  /// No description provided for @underTheHoodNav.
  ///
  /// In en, this message translates to:
  /// **'Engineering'**
  String get underTheHoodNav;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
