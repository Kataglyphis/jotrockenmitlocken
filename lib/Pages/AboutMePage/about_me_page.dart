import 'package:material_ui/material_ui.dart';
import 'package:anthology/Pages/AboutMePage/Widgets/perfect_day_chart.dart';
import 'package:anthology/Pages/AboutMePage/about_me_layout.dart';
import 'package:anthology/Pages/Footer/footer.dart';
import 'package:anthology/Widgets/skill_chip.dart';
import 'package:anthology/Widgets/skill_table.dart';
import 'package:anthology/app_attributes.dart';
import 'package:anthology/user_settings.dart';
import 'package:jotrockenmitlocken/Pages/ProjectsPage/projects_page.dart';
import 'package:jotrockenmitlocken/Pages/UnderTheHood/engineering_stats.dart';
import 'package:jotrockenmitlocken/Pages/UnderTheHood/under_the_hood_page.dart';

/// Who runs this site: the portrait and the contact beside the perfect day and the skills, which link to projects.
class AboutMePage extends StatelessWidget {
  const AboutMePage({
    super.key,
    required this.appAttributes,
    required this.footer,
  });

  final AppAttributes appAttributes;
  final Footer footer;

  @override
  Widget build(BuildContext context) {
    final UserSettings user = appAttributes.userSettings;
    return AboutMeLayout(
      appAttributes: appAttributes,
      footer: footer,
      facts: <Widget>[
        const PerfectDay(),
        FutureBuilder<EngineeringStats>(
          future: loadEngineeringStats(),
          initialData: loadedEngineeringStats,
          builder:
              (BuildContext context, AsyncSnapshot<EngineeringStats> stats) =>
                  SkillTable(
                    aboutMeFile: user.aboutMeFileFor(
                      Localizations.localeOf(context),
                    ),
                    userSettings: user,
                    projectsOf: (String skill) => <SkillProject>[
                      for (final SkillReference project
                          in stats.data?.behind(skill) ??
                              const <SkillReference>[])
                        SkillProject(
                          name: project.name,
                          description: project.description,
                          image: project.image,
                          onOpen: () => openUrl(project.url),
                        ),
                    ],
                  ),
        ),
      ],
    );
  }
}
