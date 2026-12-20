import 'package:material_ui/material_ui.dart';

/// Grows its child slightly while a mouse rests on it; clip it outside, so the growth stays inside the frame.
class HoverZoom extends StatefulWidget {
  const HoverZoom({super.key, required this.child, this.scale = 1.04});

  final Widget child;
  final double scale;

  @override
  State<HoverZoom> createState() => _HoverZoomState();
}

class _HoverZoomState extends State<HoverZoom> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final bool still = MediaQuery.of(context).disableAnimations;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedScale(
        scale: _hovered && !still ? widget.scale : 1,
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}
