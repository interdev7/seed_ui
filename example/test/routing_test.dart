import 'dart:io';

import 'package:material_ui/material_ui.dart'
    hide
        ThemeData,
        Checkbox,
        Radio,
        RadioGroup,
        Switch,
        Tooltip,
        Drawer,
        Divider;
import 'package:flutter_test/flutter_test.dart';
import 'package:seed_ui/seed_ui.dart' show TourCat, TourLiquid, TourNewYear;
import 'package:seed_ui_example/main.dart';

/// The gallery always has something animating — a spinner, a countdown — so
/// `pumpAndSettle` never returns. A few frames are enough to route.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('a demo page has home beneath it, so Back returns there', (
    tester,
  ) async {
    // The demo routes are children of home, not siblings: as siblings, `go`
    // replaced the stack and the system Back left the app.
    await tester.pumpWidget(const DemoApp());
    await _settle(tester);

    // Brought into view first: the list of demos is longer than the test
    // window, and it grows every time the kit does.
    await tester.ensureVisible(find.text('Button').first);
    await _settle(tester);
    await tester.tap(find.text('Button').first);
    await _settle(tester);
    // A variant name only the Button demo shows: the list tile's 'Button' is
    // still in the tree behind the demo, and while the page transition runs
    // it is even on screen — it proves nothing about the demo.
    expect(find.text('solid'), findsWidgets, reason: 'the demo opened');

    final context = tester.element(find.byType(Navigator).last);
    expect(
      Navigator.of(context).canPop(),
      isTrue,
      reason: 'nothing to pop back to means Back leaves the app',
    );

    Navigator.of(context).pop();
    await _settle(tester);
    // Home comes back where it was left, which is partway down a list longer
    // than the window, so the marker at the top has to be scrolled back to.
    await tester.scrollUntilVisible(
      find.text('New Year Theme 🎄'),
      -300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('New Year Theme 🎄'), findsOneWidget, reason: 'home');
  });

  testWidgets('a demo opened cold can still go back', (tester) async {
    // A deep link has no history of its own; the branch is what gives it one.
    await tester.pumpWidget(const DemoApp(initialLocation: '/demo/button'));
    await _settle(tester);

    final context = tester.element(find.byType(Navigator).last);
    expect(Navigator.of(context).canPop(), isTrue);

    Navigator.of(context).pop();
    await _settle(tester);
    expect(find.text('New Year Theme 🎄'), findsOneWidget);
  });

  testWidgets('a link that names an effect opens with it playing', (
    tester,
  ) async {
    for (final (name, effect) in [
      ('cat', TourCat),
      ('new_year', TourNewYear),
      ('TourLiquid', TourLiquid),
    ]) {
      await tester.pumpWidget(
        DemoApp(
          key: ValueKey(name),
          initialLocation: '/demo/tour?effect=$name',
        ),
      );
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.byType(effect), findsOneWidget, reason: name);
      final window = Offset.zero & const Size(800, 600);
      expect(
        window.overlaps(tester.getRect(find.byType(effect))),
        isTrue,
        reason: 'the target of $name is scrolled to',
      );
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('every effect the document links to is there', (tester) async {
    final doc = File('../doc/data_display/tour_effects.md').readAsStringSync();
    final links = RegExp(r'\[`(Tour\w+)`\]\(\S+/demo/tour\?effect=(\w+)\)');
    final found = links.allMatches(doc).toList();
    expect(found, hasLength(23));
    for (final link in found) {
      await tester.pumpWidget(
        DemoApp(
          key: ValueKey(link[2]),
          initialLocation: '/demo/tour?effect=${link[2]}',
        ),
      );
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(
        find.byWidgetPredicate((w) => '${w.runtimeType}' == link[1]),
        findsOneWidget,
        reason: link[0],
      );
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('a link to no demo or no effect opens what there is', (
    tester,
  ) async {
    await tester.pumpWidget(const DemoApp(initialLocation: '/demo/nothing'));
    await _settle(tester);
    expect(find.text('New Year Theme 🎄'), findsOneWidget, reason: 'the list');

    await tester.pumpWidget(
      const DemoApp(
        key: ValueKey('tour'),
        initialLocation: '/demo/tour?effect=dragon',
      ),
    );
    await _settle(tester);
    expect(find.text('Play them all'), findsOneWidget);
    expect(find.text('Next'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
