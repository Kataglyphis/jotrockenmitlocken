import 'package:material_ui/material_ui.dart';

import 'package:jotrockenmitlocken/Pages/UnderTheHood/engineering_stats.dart';
import 'package:jotrockenmitlocken/l10n/app_localizations.dart';

/// A repository's checks on its default branch: an icon and a sentence, never colour alone.
class CheckStatus extends StatelessWidget {
  const CheckStatus({super.key, required this.repo});

  final RepoStats repo;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool dark = scheme.brightness == Brightness.dark;
    final int total = repo.checksPassed + repo.checksFailed;
    final bool green = total > 0 && repo.checksFailed == 0;
    final Color color = total == 0
        ? scheme.onSurfaceVariant
        : green
        ? (dark ? const Color(0xFF7FD69A) : const Color(0xFF1B6B36))
        : scheme.error;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(
          total == 0
              ? Icons.remove_circle_outline
              : green
              ? Icons.check_circle_outline
              : Icons.error_outline,
          size: 18,
          color: color,
        ),
        const SizedBox(width: 6),
        // Flexible: in a narrow column the sentence wraps instead of overflowing.
        Flexible(
          child: Text(
            total == 0
                ? l10n.hoodNoChecks
                : l10n.hoodChecksLine(repo.checksPassed, total),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }
}
