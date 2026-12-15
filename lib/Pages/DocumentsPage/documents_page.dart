import 'package:material_ui/material_ui.dart';
import 'package:anthology/Media/Files/file.dart';
import 'package:anthology/Media/Files/file_table.dart';
import 'package:anthology/Pages/Footer/footer.dart';
import 'package:anthology/Pages/content_page.dart';
import 'package:anthology/app_attributes.dart';
import 'package:jotrockenmitlocken/l10n/app_localizations.dart';

/// The CV in two languages and both theses, to open or download.
class DocumentPage extends StatelessWidget {
  const DocumentPage({
    super.key,
    required this.appAttributes,
    required this.footer,
  });

  final AppAttributes appAttributes;
  final Footer footer;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    return ContentPage(
      appAttributes: appAttributes,
      footer: footer,
      title: l10n.documents,
      intro: l10n.documentsIntro,
      builder: (_, _) => FileTable(
        docs: <File>[
          File(
            baseDir: 'assets/documents/cv/',
            title: 'CV_Jonas_Heinle_german.pdf',
            label: l10n.cvGerman,
            additionalInfo: 'PDF, 47 KB',
          ),
          File(
            baseDir: 'assets/documents/cv/',
            title: 'CV_Jonas_Heinle_english.pdf',
            label: l10n.cvEnglish,
            additionalInfo: 'PDF, 46 KB',
          ),
          File(
            baseDir: 'assets/documents/thesis/',
            title: 'Master_Thesis.pdf',
            label: l10n.masterThesis,
            additionalInfo: '${l10n.masterThesisTitle}\nPDF, 47 MB',
          ),
          File(
            baseDir: 'assets/documents/thesis/',
            title: 'Bachelor_Thesis.pdf',
            label: l10n.bachelorThesis,
            additionalInfo: '${l10n.bachelorThesisTitle}\nPDF, 33 MB',
          ),
        ],
      ),
    );
  }
}
