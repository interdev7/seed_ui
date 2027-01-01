import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/gestures.dart' show kSecondaryMouseButton;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide ThemeData;
import 'package:seed_ui/seed_ui.dart';

const _stay = Duration(seconds: 2);

Future<TourController> _open(
  WidgetTester tester, {
  List<TourStep>? steps,
  bool reader = false,
  List<int>? changes,
}) async {
  final target = GlobalKey();
  final tour = TourController();
  addTearDown(tour.dispose);
  await tester.pumpWidget(
    ConfigProvider(
      child: MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(accessibleNavigation: reader),
          child: child!,
        ),
        home: Scaffold(
          body: Stack(
            children: [
              Positioned(
                left: 300,
                top: 200,
                child: SizedBox(key: target, width: 80, height: 40),
              ),
              Tour(
                controller: tour,
                autoplay: _stay,
                duration: Duration.zero,
                onChanged: changes?.add,
                spotlightBuilder: (_, _) => const TourCountdown(),
                steps:
                    steps ??
                    [
                      for (final name in ['One', 'Two', 'Three'])
                        TourStep(target: target, title: Text(name)),
                    ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  tour.open();
  await tester.pump();
  await tester.pump();
  return tour;
}

/// Lets [time] go by a frame at a time.
Future<void> _wait(WidgetTester tester, Duration time) async {
  for (var t = Duration.zero; t < time; t += const Duration(milliseconds: 50)) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  testWidgets('moves on by itself, and waits on the last step', (tester) async {
    final changes = <int>[];
    final tour = await _open(tester, changes: changes);
    await _wait(tester, const Duration(milliseconds: 1700));
    expect(tour.current, 0);
    await _wait(tester, const Duration(milliseconds: 500));
    expect(tour.current, 1);
    await _wait(tester, const Duration(seconds: 10));
    expect(tour.current, 2);
    expect(tour.isOpen, isTrue);
    expect(changes, [1, 2]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a step reached by hand has the whole of its time', (
    tester,
  ) async {
    final tour = await _open(tester);
    await _wait(tester, const Duration(milliseconds: 1500));
    tour.next();
    await _wait(tester, const Duration(milliseconds: 1500));
    expect(tour.current, 1);
    await _wait(tester, const Duration(milliseconds: 800));
    expect(tour.current, 2);
  });

  testWidgets('a finger on the panel holds it, and lets it go on from there', (
    tester,
  ) async {
    final tour = await _open(tester);
    await _wait(tester, const Duration(milliseconds: 1000));
    final finger = await tester.startGesture(
      tester.getCenter(find.text('One')),
    );
    await _wait(tester, const Duration(seconds: 5));
    expect(tour.current, 0);
    await finger.up();
    await _wait(tester, const Duration(milliseconds: 700));
    expect(tour.current, 0);
    await _wait(tester, const Duration(milliseconds: 600));
    expect(tour.current, 1);
  });

  testWidgets('a pointer over the panel holds it', (tester) async {
    final tour = await _open(tester);
    final mouse = await tester.createGesture(
      kind: PointerDeviceKind.mouse,
      buttons: kSecondaryMouseButton,
    );
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.text('One')));
    await _wait(tester, const Duration(seconds: 5));
    expect(tour.current, 0);
    await mouse.moveTo(Offset.zero);
    await _wait(tester, const Duration(milliseconds: 2300));
    expect(tour.current, 1);
  });

  testWidgets('an app out of sight holds it', (tester) async {
    final tour = await _open(tester);
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await _wait(tester, const Duration(seconds: 5));
    expect(tour.current, 0);
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await _wait(tester, const Duration(milliseconds: 2300));
    expect(tour.current, 1);
  });

  testWidgets('a screen reader turns it off', (tester) async {
    final tour = await _open(tester, reader: true);
    await _wait(tester, const Duration(seconds: 5));
    expect(tour.current, 0);
  });

  testWidgets('a step may wait, or not let go', (tester) async {
    final tour = await _open(
      tester,
      steps: const [
        TourStep(title: Text('One'), autoplay: Duration.zero),
        TourStep(title: Text('Two'), nextButton: TourButton(disabled: true)),
        TourStep(title: Text('Three')),
      ],
    );
    await _wait(tester, const Duration(seconds: 5));
    expect(tour.current, 0);
    tour.next();
    await _wait(tester, const Duration(seconds: 5));
    expect(tour.current, 1);
  });

  testWidgets('a closed tour does not go on', (tester) async {
    final tour = await _open(tester);
    await _wait(tester, const Duration(milliseconds: 1000));
    tour.close();
    await _wait(tester, const Duration(seconds: 5));
    expect(tour.current, 0);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
}
