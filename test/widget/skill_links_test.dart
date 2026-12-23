// A browser test serves no asset to rootBundle, so the page has its real numbers on the VM only.
@TestOn('vm')
library;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:jotrockenmitlocken/Pages/UnderTheHood/engineering_stats.dart';
import 'package:jotrockenmitlocken/Pages/UnderTheHood/under_the_hood_page.dart';
import 'package:jotrockenmitlocken/main.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 200)),
  );
  await tester.pump();
}

void main() {
  testWidgets('a skill on the about-me page opens its project on GitHub', (
    WidgetTester tester,
  ) async {
    final List<String> opened = <String>[];
    const MethodChannel launcher = MethodChannel(
      'plugins.flutter.io/url_launcher',
    );
    final TestDefaultBinaryMessenger messenger =
        tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(launcher, (MethodCall call) async {
      if (call.method == 'launch') {
        opened.add((call.arguments as Map<Object?, Object?>)['url']! as String);
      }
      return true;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(launcher, null));
    tester.view.physicalSize = const Size(1280, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await tester.pumpWidget(const App());
      await Future<void>.delayed(const Duration(seconds: 1));
    });
    await _settle(tester);
    GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/aboutMe');
    await _settle(tester);
    await _settle(tester);

    final Finder skill = find.text('C++');
    await tester.ensureVisible(skill);
    await tester.pump(const Duration(seconds: 1));
    final TestGesture mouse = await tester.createGesture(
      kind: PointerDeviceKind.mouse,
    );
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(skill));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 500));

    final SkillReference project = loadedEngineeringStats!.behind('C++').first;
    expect(find.text(project.name), findsOneWidget);
    await tester.tap(find.text(project.name));
    await tester.pump();
    expect(opened, <String>[project.url]);
    await tester.pump(const Duration(seconds: 1));
  });
}
