import 'package:material_ui/material_ui.dart';
import 'package:anthology/Pages/AboutMePage/Widgets/about_me_table.dart';
import 'package:anthology/Pages/AboutMePage/Widgets/perfect_day_chart.dart';
import 'package:anthology/Pages/Footer/footer.dart';
import 'package:anthology/Pages/content_page.dart';
import 'package:anthology/Widgets/skill_table.dart';
import 'package:anthology/app_attributes.dart';
import 'package:anthology/user_settings.dart';

/// Who runs this site: the portrait and the contact beside the perfect day and the skills.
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
    final Widget person = AboutMeTable(userSettings: user);
    final Widget facts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const PerfectDay(),
        const SizedBox(height: 40),
        SkillTable(
          aboutMeFile: user.aboutMeFileFor(Localizations.localeOf(context)),
          userSettings: user,
        ),
      ],
    );
    return ContentPage(
      appAttributes: appAttributes,
      footer: footer,
      builder: (BuildContext context, bool wide) => wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(flex: 2, child: person),
                const SizedBox(width: 64),
                Expanded(flex: 3, child: facts),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[person, const SizedBox(height: 48), facts],
            ),
    );
  }
}
