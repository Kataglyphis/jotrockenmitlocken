import 'package:material_ui/material_ui.dart';

/// Fades a page in and lifts it a few pixels whenever it becomes the shown branch; still when the system asks for less motion.
///
/// The shell keeps every branch mounted in an IndexedStack and mutes the hidden ones' tickers, so a ticker
/// switching back on is the moment the page is shown again. Its state, scroll position included, is kept.
class PageEntrance extends StatefulWidget {
  const PageEntrance({super.key, required this.child});

  final Widget child;

  @override
  State<PageEntrance> createState() => _PageEntranceState();
}

class _PageEntranceState extends State<PageEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    value: 1,
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );
  bool _shown = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool shown = TickerMode.valuesOf(context).enabled;
    if (shown && !_shown) {
      if (MediaQuery.of(context).disableAnimations) {
        _controller.value = 1;
      } else {
        _controller.forward(from: 0);
      }
    }
    _shown = shown;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _curve,
      child: widget.child,
      builder: (BuildContext context, Widget? child) => Opacity(
        opacity: _curve.value,
        child: Transform.translate(
          offset: Offset(0, 12 * (1 - _curve.value)),
          child: child,
        ),
      ),
    );
  }
}
