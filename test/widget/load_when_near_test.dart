import 'package:flutter_test/flutter_test.dart';
import 'package:jotrockenmitlocken/Widgets/load_when_near.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('a far item builds only as the view nears it, and stays built', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final ScrollController scroll = ScrollController();
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: SingleChildScrollView(
          controller: scroll,
          child: Column(
            children: <Widget>[
              const LoadWhenNear(child: Text('near')),
              const SizedBox(height: 2000),
              const SizedBox(
                height: 100,
                child: LoadWhenNear(child: Text('far')),
              ),
              const SizedBox(height: 1000),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('near'), findsOneWidget);
    expect(find.text('far'), findsNothing);

    // 600 tall with a quarter's margin: the item at 2020 builds once the view's bottom passes 1870.
    scroll.jumpTo(1200);
    await tester.pump();
    expect(find.text('far'), findsNothing);
    scroll.jumpTo(1300);
    await tester.pump();
    expect(find.text('far'), findsOneWidget);

    scroll.jumpTo(0);
    await tester.pump();
    expect(find.text('far', skipOffstage: false), findsOneWidget);
  });

  testWidgets('without a scrollable the child builds at once', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: LoadWhenNear(child: Text('here'))),
    );
    expect(find.text('here'), findsOneWidget);
  });
}
