import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

/// Hands a finger's or a mouse's strokes over [child] to [onStart] and [onUpdate], in local coordinates.
class StrokeCapture extends StatelessWidget {
  const StrokeCapture({
    super.key,
    required this.onStart,
    required this.onUpdate,
    required this.child,
  });

  final ValueChanged<Offset> onStart;
  final ValueChanged<Offset> onUpdate;
  final Widget child;

  @override
  Widget build(BuildContext context) => RawGestureDetector(
    behavior: HitTestBehavior.opaque,
    gestures: <Type, GestureRecognizerFactory>{
      _EagerPan: GestureRecognizerFactoryWithHandlers<_EagerPan>(
        _EagerPan.new,
        (_EagerPan pan) => pan
          ..onStart = ((DragStartDetails d) => onStart(d.localPosition))
          ..onUpdate = ((DragUpdateDetails d) => onUpdate(d.localPosition)),
      ),
    },
    child: child,
  );
}

/// A pan that claims the pointer as it lands: the page's vertical scroll would otherwise win every stroke drawn
/// downwards, as a "1" is, on a touch screen.
class _EagerPan extends PanGestureRecognizer {
  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }
}
