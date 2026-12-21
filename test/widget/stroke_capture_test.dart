// Keep the `_test.dart` suffix: package:test discovers nothing else, so a rename silently drops the suite.
import 'package:flutter_test/flutter_test.dart';
import 'package:jotrockenmitlocken/Pages/DigitPage/digit_page.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('a finger drawing down the pad draws, the page stays put', (
    WidgetTester tester,
  ) async {
    final ScrollController controller = ScrollController(
      initialScrollOffset: 200,
    );
    addTearDown(controller.dispose);
    final List<Offset> points = <Offset>[];
    await tester.pumpWidget(
      MaterialApp(
        home: ListView(
          controller: controller,
          children: <Widget>[
            const SizedBox(height: 400),
            StrokeCapture(
              onStart: points.add,
              onUpdate: points.add,
              child: const SizedBox(key: Key('pad'), width: 300, height: 300),
            ),
            const SizedBox(height: 1200),
          ],
        ),
      ),
    );
    // A "1": straight down, the way the page itself would scroll.
    await tester.drag(find.byKey(const Key('pad')), const Offset(0, 150));
    await tester.pumpAndSettle();
    expect(points, isNotEmpty);
    expect(points.last.dy - points.first.dy, greaterThan(100));
    expect(controller.offset, 200);
  });
}
