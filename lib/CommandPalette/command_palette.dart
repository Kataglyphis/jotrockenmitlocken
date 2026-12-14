import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// One thing the palette can do: go to a page or open a link.
class PaletteCommand {
  const PaletteCommand({
    required this.title,
    required this.icon,
    required this.run,
    this.keywords = const <String>[],
    this.detail,
  });

  final String title;
  final IconData icon;
  final VoidCallback run;

  /// Extra words a search matches, such as the route or the English name.
  final List<String> keywords;

  /// A second line, such as the route it opens.
  final String? detail;
}

/// The commands whose words contain every word of [query], best first: a title that starts with it, then any match.
List<PaletteCommand> filterCommands(
  List<PaletteCommand> commands,
  String query,
) {
  final List<String> words = query
      .toLowerCase()
      .split(RegExp(r'\s+'))
      .where((String w) => w.isNotEmpty)
      .toList();
  if (words.isEmpty) return commands;
  String haystack(PaletteCommand c) =>
      <String>[c.title, ...c.keywords, ?c.detail].join(' ').toLowerCase();
  final List<PaletteCommand> hits = commands
      .where((PaletteCommand c) => words.every(haystack(c).contains))
      .toList();
  final String first = words.first;
  hits.sort((PaletteCommand a, PaletteCommand b) {
    final int ra = a.title.toLowerCase().startsWith(first) ? 0 : 1;
    final int rb = b.title.toLowerCase().startsWith(first) ? 0 : 1;
    return ra - rb;
  });
  return hits;
}

/// Texts the palette shows, from the app's localizations.
class PaletteTexts {
  const PaletteTexts({required this.hint, required this.noMatch});

  final String hint;
  final String Function(String query) noMatch;
}

/// Wraps the app: Ctrl+K or Cmd+K opens a searchable list of [commands] over every page.
class CommandPalette extends StatefulWidget {
  const CommandPalette({
    super.key,
    required this.commands,
    required this.texts,
    required this.child,
  });

  /// Built on open, so it follows the current language and content.
  final List<PaletteCommand> Function(BuildContext context) commands;
  final PaletteTexts Function(BuildContext context) texts;
  final Widget child;

  /// Opens the palette above [context], for a button that offers it.
  static void open(BuildContext context) =>
      context.findAncestorStateOfType<_CommandPaletteState>()?._open();

  @override
  State<CommandPalette> createState() => _CommandPaletteState();
}

class _CommandPaletteState extends State<CommandPalette> {
  final TextEditingController _query = TextEditingController();
  final FocusNode _field = FocusNode();
  bool _isOpen = false;
  int _selected = 0;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    _query.dispose();
    _field.dispose();
    super.dispose();
  }

  // A global handler, not Shortcuts: the routed pages own the focus, and their fields must not swallow Ctrl+K.
  bool _onKey(KeyEvent event) {
    if (event is! KeyDownEvent) return false;
    final HardwareKeyboard keys = HardwareKeyboard.instance;
    if (event.logicalKey == LogicalKeyboardKey.keyK &&
        (keys.isControlPressed || keys.isMetaPressed)) {
      _isOpen ? _close() : _open();
      return true;
    }
    if (!_isOpen) return false;
    if (event.logicalKey == LogicalKeyboardKey.escape) {
      _close();
      return true;
    }
    return false;
  }

  void _open() {
    setState(() {
      _isOpen = true;
      _selected = 0;
      _query.clear();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _field.requestFocus());
  }

  void _close() => setState(() => _isOpen = false);

  void _run(PaletteCommand command) {
    _close();
    command.run();
  }

  @override
  Widget build(BuildContext context) {
    // Expand: the palette covers the whole app, whatever size the wrapped child reports.
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        widget.child,
        if (_isOpen) Positioned.fill(child: _buildPalette(context)),
      ],
    );
  }

  Widget _buildPalette(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final PaletteTexts texts = widget.texts(context);
    final List<PaletteCommand> hits = filterCommands(
      widget.commands(context),
      _query.text,
    );
    final int selected = hits.isEmpty ? 0 : _selected.clamp(0, hits.length - 1);
    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: GestureDetector(
              onTap: _close,
              child: ColoredBox(color: Colors.black.withValues(alpha: 0.45)),
            ),
          ),
          Align(
            alignment: const Alignment(0, -0.55),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600, maxHeight: 460),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Material(
                  color: scheme.surfaceContainerHigh,
                  elevation: 12,
                  borderRadius: BorderRadius.circular(8),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      CallbackShortcuts(
                        bindings: <ShortcutActivator, VoidCallback>{
                          const SingleActivator(
                            LogicalKeyboardKey.arrowDown,
                          ): () => setState(
                            () => _selected = (_selected + 1).clamp(
                              0,
                              hits.isEmpty ? 0 : hits.length - 1,
                            ),
                          ),
                          const SingleActivator(
                            LogicalKeyboardKey.arrowUp,
                          ): () => setState(
                            () => _selected = (_selected - 1).clamp(
                              0,
                              hits.isEmpty ? 0 : hits.length - 1,
                            ),
                          ),
                        },
                        child: TextField(
                          controller: _query,
                          focusNode: _field,
                          autofocus: true,
                          onChanged: (_) => setState(() => _selected = 0),
                          onSubmitted: (_) {
                            if (hits.isNotEmpty) _run(hits[selected]);
                          },
                          decoration: InputDecoration(
                            hintText: texts.hint,
                            prefixIcon: const Icon(Icons.search),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.all(18),
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      Flexible(
                        child: hits.isEmpty
                            ? Padding(
                                padding: const EdgeInsets.all(24),
                                child: Text(texts.noMatch(_query.text)),
                              )
                            : ListView.builder(
                                shrinkWrap: true,
                                itemCount: hits.length,
                                itemBuilder: (BuildContext context, int i) {
                                  final PaletteCommand c = hits[i];
                                  return ListTile(
                                    selected: i == selected,
                                    selectedTileColor: scheme.primary
                                        .withValues(alpha: 0.14),
                                    leading: Icon(c.icon),
                                    title: Text(c.title),
                                    subtitle: c.detail == null
                                        ? null
                                        : Text(c.detail!),
                                    onTap: () => _run(c),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
