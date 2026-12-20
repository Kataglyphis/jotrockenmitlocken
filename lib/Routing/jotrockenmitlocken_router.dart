import 'package:material_ui/material_ui.dart';
import 'package:jotrockenmitlocken/Pages/AboutMePage/about_me_page.dart';
import 'package:anthology/Pages/DataPage/BlockOverviewPage/block_overview_page.dart';
import 'package:jotrockenmitlocken/Pages/DataPage/BooksPage/books_page.dart';
import 'package:jotrockenmitlocken/Pages/DataPage/FilmsPage/films_page.dart';
import 'package:jotrockenmitlocken/Pages/DataPage/GamesPage/games_page.dart';
import 'package:jotrockenmitlocken/Pages/DataPage/data_page.dart';
import 'package:jotrockenmitlocken/Pages/DocumentsPage/documents_page.dart';
import 'package:jotrockenmitlocken/Pages/ColonyPage/colony_page.dart';
import 'package:jotrockenmitlocken/Pages/DigitPage/digit_page.dart';
import 'package:jotrockenmitlocken/Pages/HomePage/home_page.dart';
import 'package:jotrockenmitlocken/Pages/ProjectsPage/projects_page.dart';
import 'package:jotrockenmitlocken/Pages/UnderTheHood/under_the_hood_page.dart';
import 'package:anthology/blog_dependent_app_attributes.dart';

import 'package:jotrockenmitlocken/Pages/DataPage/QuotesPage/quotes_page.dart';
import 'package:anthology/Pages/Sqlite/sqlite_test_page.dart';
import 'package:anthology/Routing/router_creater.dart';

import 'package:anthology/app_attributes.dart';
import 'package:anthology/Pages/stateful_branch_info_provider.dart';
import 'package:jotrockenmitlocken/Routing/page_entrance.dart';

/// Every jotrockenmitlocken route, each paired with its [StatefulBranchInfoProvider]; the navigation bar's pages first.
class JotrockenMitLockenRoutes extends RoutesCreator {
  final BlogDependentAppAttributes blogDependentAppAttributes;

  JotrockenMitLockenRoutes({required this.blogDependentAppAttributes});

  @override
  List<(Widget, StatefulBranchInfoProvider)> getAllPagesWithConfigs(
    AppAttributes appAttributes,
  ) {
    final screens =
        blogDependentAppAttributes.blogDependentScreenConfigurations;
    final List<(Widget, StatefulBranchInfoProvider)> pages = [
      ..._getNavBarPagesAndConfigs(appAttributes),
      ...footerPagesWithConfigs(appAttributes),
      ...blogPagesWithConfigs(appAttributes, screens.getBlogPagesConfig()),
      ..._getDataPagesAndConfigs(appAttributes),
      ...mediaCriticsPagesWithConfigs(
        appAttributes,
        screens.getMediaCriticsPagesConfig(),
      ),
      ...errorPagesWithConfigs(appAttributes),
    ];
    return <(Widget, StatefulBranchInfoProvider)>[
      for (final (Widget page, StatefulBranchInfoProvider config) in pages)
        (PageEntrance(child: page), config),
    ];
  }

  List<(Widget, StatefulBranchInfoProvider)> _getDataPagesAndConfigs(
    AppAttributes appAttributes,
  ) {
    return pairPagesWithConfigs(
      [
        QuotesPage(
          footer: getFooter(appAttributes),
          appAttributes: appAttributes,
        ),
        BooksPage(
          footer: getFooter(appAttributes),
          appAttributes: appAttributes,
          blogDependentAppAttributes: blogDependentAppAttributes,
        ),
        FilmsPage(
          footer: getFooter(appAttributes),
          appAttributes: appAttributes,
        ),
        GamesPage(
          footer: getFooter(appAttributes),
          appAttributes: appAttributes,
          blogDependentAppAttributes: blogDependentAppAttributes,
        ),
        BlockOverviewPage(
          footer: getFooter(appAttributes),
          appAttributes: appAttributes,
          blogDependentAppAttributes: blogDependentAppAttributes,
        ),
        // Labels come from the anthology catalogue, so the fr locale gets French too.
        SqliteTestPage(
          footer: getFooter(appAttributes),
          appAttributes: appAttributes,
        ),
        DigitPage(
          footer: getFooter(appAttributes),
          appAttributes: appAttributes,
        ),
        ColonyPage(
          footer: getFooter(appAttributes),
          appAttributes: appAttributes,
        ),
      ],
      blogDependentAppAttributes.blogDependentScreenConfigurations
          .getDataPagesConfig(),
    );
  }

  List<(Widget, StatefulBranchInfoProvider)> _getNavBarPagesAndConfigs(
    AppAttributes appAttributes,
  ) {
    return pairPagesWithConfigs([
      HomePage(
        footer: getFooter(appAttributes),
        appAttributes: appAttributes,
        blogDependentAppAttributes: blogDependentAppAttributes,
      ),
      AboutMePage(
        footer: getFooter(appAttributes),
        appAttributes: appAttributes,
      ),
      DataPage(footer: getFooter(appAttributes), appAttributes: appAttributes),
      DocumentPage(
        footer: getFooter(appAttributes),
        appAttributes: appAttributes,
      ),
      ProjectsPage(
        footer: getFooter(appAttributes),
        appAttributes: appAttributes,
      ),
      UnderTheHoodPage(
        footer: getFooter(appAttributes),
        appAttributes: appAttributes,
      ),
    ], appAttributes.screenConfigurations.getNavRailPagesConfig());
  }
}
