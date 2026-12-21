import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Builds [child] only once it comes within [margin] (a share of the screen) of the enclosing scrollable's view,
/// and keeps it from then on; until then a plain box in the theme's colour holds its place.
///
/// For a picture far down a page that a visitor may never scroll to: the bytes are fetched when it is about to show,
/// not with the page. Without a scrollable above it, [child] is built at once.
class LoadWhenNear extends StatefulWidget {
  const LoadWhenNear({super.key, required this.child, this.margin = 0.25});

  final Widget child;

  /// How far ahead of the view to start, as a share of the view's height.
  final double margin;

  @override
  State<LoadWhenNear> createState() => _LoadWhenNearState();
}

class _LoadWhenNearState extends State<LoadWhenNear> {
  ScrollPosition? _position;
  bool _near = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_near) return;
    final ScrollPosition? position = Scrollable.maybeOf(context)?.position;
    if (position == null) {
      _near = true;
      return;
    }
    if (position != _position) {
      _position?.removeListener(_check);
      _position = position..addListener(_check);
    }
    // A taller window brings more of the page into view; the layout it brings comes first.
    MediaQuery.sizeOf(context);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void dispose() {
    _position?.removeListener(_check);
    super.dispose();
  }

  void _check() {
    if (!mounted || _near) return;
    final ScrollPosition? position = _position;
    final RenderObject? box = context.findRenderObject();
    if (position == null ||
        !position.hasPixels ||
        !position.hasViewportDimension ||
        box is! RenderBox ||
        !box.hasSize) {
      return;
    }
    final RenderAbstractViewport? viewport = RenderAbstractViewport.maybeOf(
      box,
    );
    if (viewport == null) return;
    final double start = viewport.getOffsetToReveal(box, 0).offset;
    final double ahead = position.viewportDimension * widget.margin;
    final double extent = position.axis == Axis.vertical
        ? box.size.height
        : box.size.width;
    if (start < position.pixels + position.viewportDimension + ahead &&
        start + extent > position.pixels - ahead) {
      _position?.removeListener(_check);
      _position = null;
      setState(() => _near = true);
    }
  }

  @override
  Widget build(BuildContext context) => _near
      ? widget.child
      : ColoredBox(color: Theme.of(context).colorScheme.surfaceContainerHigh);
}
