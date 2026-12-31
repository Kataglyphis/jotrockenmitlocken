import 'package:material_ui/material_ui.dart';

import 'package:go_router/go_router.dart';

import 'package:anthology/Licenses/bundled_licenses.dart';
import 'package:anthology/Pages/Footer/default_footer_config.dart';
import 'package:anthology/Pages/Home/default_home_config.dart';
import 'package:anthology/Pages/blog_dependent_screen_configurations.dart';
import 'package:anthology/Url/external_link_config.dart';
import 'package:anthology/app_attributes_scope.dart';
import 'package:anthology/app_shell.dart';
import 'package:anthology/blog_dependent_app_attributes.dart';
import 'package:anthology/blog_page_config.dart';
import 'package:anthology/my_two_cents_config.dart';
import 'package:anthology/settings_loader.dart';

import 'package:anthology/Widgets/CommandPalette/command_palette.dart';
import 'package:anthology/Widgets/CommandPalette/shared_commands.dart';
import 'package:jotrockenmitlocken/CommandPalette/site_commands.dart';
import 'package:jotrockenmitlocken/Pages/DigitPage/digit_page.dart';
import 'package:jotrockenmitlocken/Pages/UnderTheHood/engineering_stats.dart';
import 'package:jotrockenmitlocken/Pages/UnderTheHood/under_the_hood_page.dart';
import 'package:jotrockenmitlocken/Pages/jotrockenmitlocken_screen_configurations.dart';
import 'package:jotrockenmitlocken/Routing/jotrockenmitlocken_router.dart';
import 'package:jotrockenmitlocken/l10n/app_localizations.dart';
import 'package:jotrockenmitlocken/project_license.dart';
import 'package:anthology/Theme/kataglyphis_theme.dart';

/// Everything read off the asset bundle before the first frame: the shared settings and the media reviews.
typedef SettingsLoadResult = SharedSettings<List<MyTwoCentsConfig>>;

const String twoCentsSettingsFilePath =
    "assets/settings/my_two_cents_settings.json";

/// Loads every settings file in parallel; a bad or missing one is logged and rethrown.
Future<SettingsLoadResult> loadAppSettings([SettingsLoader? loader]) =>
    (loader ?? SettingsLoader()).loadShared(
      twoCentsSettingsFilePath,
      parseMyTwoCentsConfigs,
    );

void main() {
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
      themeBuilder: kataglyphisTheme,
      // The device's light or dark, like the loading screen before it (web/css), so the page does not flip.
      initialThemeMode: ThemeMode.system,
      // The browser's languages, or a native system's; without a match, the first one of the settings.
      preferredLocales: WidgetsBinding.instance.platformDispatcher.locales,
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
              switches: paletteSwitches(attributes),
            );
          },
          texts: sharedPaletteTexts,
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
