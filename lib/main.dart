import 'package:material_ui/material_ui.dart';

import 'package:anthology/Boot/boot_overlay.dart';
import 'package:go_router/go_router.dart';

import 'package:anthology/Pages/Footer/default_footer_config.dart';
import 'package:anthology/Pages/Home/default_home_config.dart';
import 'package:anthology/Pages/blog_dependent_screen_configurations.dart';
import 'package:anthology/Url/external_link_config.dart';
import 'package:anthology/app_settings.dart';
import 'package:anthology/app_attributes.dart';
import 'package:anthology/app_attributes_scope.dart';
import 'package:anthology/app_shell.dart';
import 'package:anthology/blog_dependent_app_attributes.dart';
import 'package:anthology/blog_page_config.dart';
import 'package:anthology/my_two_cents_config.dart';
import 'package:anthology/settings_loader.dart';
import 'package:anthology/user_settings.dart';

import 'package:anthology/Widgets/CommandPalette/command_palette.dart';
import 'package:jotrockenmitlocken/CommandPalette/site_commands.dart';
import 'package:jotrockenmitlocken/Pages/DigitPage/digit_page.dart';
import 'package:jotrockenmitlocken/Pages/UnderTheHood/engineering_stats.dart';
import 'package:jotrockenmitlocken/Pages/UnderTheHood/under_the_hood_page.dart';
import 'package:jotrockenmitlocken/Pages/jotrockenmitlocken_screen_configurations.dart';
import 'package:jotrockenmitlocken/Routing/jotrockenmitlocken_router.dart';
import 'package:jotrockenmitlocken/fallback_font_licenses.dart';
import 'package:jotrockenmitlocken/l10n/app_localizations.dart';
import 'package:anthology/kataglyphis_profile.dart';
import 'package:jotrockenmitlocken/project_license.dart';
import 'package:anthology/Theme/editorial_theme.dart';

/// Everything read off the asset bundle before the first frame: the shared three and the media reviews.
typedef SettingsLoadResult = (
  AppSettings,
  UserSettings,
  List<BlogPageConfig>,
  List<MyTwoCentsConfig>,
);

const String appSettingsFilePath = "assets/settings/app_settings.json";
const String blogSettingsFilePath = "assets/settings/blog_settings.json";
const String twoCentsSettingsFilePath =
    "assets/settings/my_two_cents_settings.json";

/// Loads all four files in parallel; a bad or missing file is logged and rethrown.
/// The owner's details come from the Kataglyphis repository ([profilePath]), not from this one.
Future<SettingsLoadResult> loadAppSettings([SettingsLoader? loader]) async {
  final SettingsLoader settings = loader ?? SettingsLoader();
  final List<Object> results = await Future.wait<Object>([
    settings.load(appSettingsFilePath, parseAppSettings),
    settings.load(profilePath, parseKataglyphisProfile),
    settings.load(blogSettingsFilePath, parseBlogPageConfigs),
    settings.load(twoCentsSettingsFilePath, parseMyTwoCentsConfigs),
  ]);
  return (
    results[0] as AppSettings,
    results[1] as UserSettings,
    results[2] as List<BlogPageConfig>,
    results[3] as List<MyTwoCentsConfig>,
  );
}

void main() {
  dismissBootOverlay();
  registerFallbackFontLicenses();
  registerProjectLicense();
  registerMnistLicense();
  runApp(const App());
}

/// This app's half of [KataglyphisAppShell]: its settings loader, localizations and screens.
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return KataglyphisAppShell<SettingsLoadResult>(
      loadBootstrapData: loadAppSettings,
      themeBuilder: editorialTheme,
      // The device's light or dark, like the loading screen before it (web/css), so the page does not flip.
      initialThemeMode: ThemeMode.system,
      overlayBuilder: (BuildContext context, Widget child, GoRouter router) {
        // Read early, so the palette lists the repositories the first time it opens.
        loadEngineeringStats().ignore();
        return CommandPalette(
          commands: (BuildContext context) {
            final attributes = AppAttributesScope.maybeOf(context);
            final screens = attributes?.screenConfigurations;
            return siteCommands(
              context,
              router: router,
              blogEntries: screens is BlogDependentScreenConfigurations
                  ? screens.getBlogPagesConfig()
                  : const <BlogPageConfig>[],
              socialLinks:
                  attributes?.userSettings.socialMediaLinksConfig ??
                  const <String, ExternalLinkConfig>{},
              repositories:
                  loadedEngineeringStats?.repositories ?? const <RepoStats>[],
              switches: _switches(attributes),
            );
          },
          texts: (BuildContext context) {
            final AppLocalizations l10n = AppLocalizations.of(context)!;
            return PaletteTexts(
              hint: l10n.paletteHint,
              noMatch: l10n.paletteNoMatch,
            );
          },
          child: child,
        );
      },
      appLocalizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
      ],
      buildBinding:
          (SettingsLoadResult data, KataglyphisAppShellRuntime runtime) {
            final (appSettings, userSettings, blogConfigs, twoCentsConfigs) =
                data;

            final JotrockenmitLockenScreenConfigurations screenConfigurations =
                JotrockenmitLockenScreenConfigurations.fromBlogAndDataConfigs(
                  blogPageConfigs: blogConfigs,
                  twoCentsConfigs: twoCentsConfigs,
                );

            return KataglyphisAppShellBinding(
              appAttributes: runtime.buildAppAttributes(
                footerConfig: DefaultFooterConfig(),
                homeConfig: DefaultHomeConfig(),
                appSettings: appSettings,
                userSettings: userSettings,
                screenConfigurations: screenConfigurations,
              ),
              routesCreator: JotrockenMitLockenRoutes(
                blogDependentAppAttributes: BlogDependentAppAttributes(
                  blogDependentScreenConfigurations: screenConfigurations,
                  twoCentsConfigs: twoCentsConfigs,
                  blockSettings: blogConfigs,
                ),
              ),
            );
          },
    );
  }
}

/// The shell's theme and language switches for the palette, once the shell has handed them over.
PaletteSwitches? _switches(AppAttributes? attributes) {
  final void Function(bool)? brightness = attributes?.handleBrightnessChange;
  final void Function(int)? language = attributes?.handleLanguageSelect;
  if (attributes == null || brightness == null || language == null) {
    return null;
  }
  return (
    useLightMode: attributes.useLightMode,
    setLightMode: brightness,
    languages: attributes.appSettings.supportedLocales ?? const <String>[],
    setLanguage: language,
  );
}
