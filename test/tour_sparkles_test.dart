import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seed_ui/seed_ui.dart';

/// Keeps where each star is put and how large it is, and lets the rest go by.
class _Stars implements Canvas {
  final Map<Offset, double> sizes = {};
  Offset _at = Offset.zero;

  @override
  void translate(double dx, double dy) => _at = Offset(dx, dy);

  @override
  void scale(double sx, [double? sy]) => sizes[_at] = sx;

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  testWidgets('stars come up elsewhere every time, and of another size', (
    tester,
  ) async {
    const effect = TourSparkles(cycles: 6);
    final target = GlobalKey();
    final tour = TourController();
    addTearDown(tour.dispose);
    await tester.pumpWidget(
      ConfigProvider(
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Overlay(
            initialEntries: [
              OverlayEntry(
                builder: (_) => Stack(
                  children: [
                    Positioned(
                      left: 300,
                      top: 250,
                      child: SizedBox(key: target, width: 160, height: 40),
                    ),
                    Tour(
                      controller: tour,
                      duration: Duration.zero,
                      spotlightBuilder: (_, _) => effect,
                      steps: [TourStep(target: target)],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    tour.open();
    await tester.pump();
    await tester.pump();

    Map<Offset, double> stars() {
      final box = tester.renderObject<RenderCustomPaint>(
        find.descendant(
          of: find.byWidget(effect),
          matching: find.byType(CustomPaint),
        ),
      );
      final canvas = _Stars();
      box.painter!.paint(canvas, box.size);
      return canvas.sizes;
    }

    final largest = <Offset, double>{};
    var before = stars();
    for (var i = 0; i < 900; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      final now = stars();
      for (final at in {...before.keys, ...now.keys}) {
        final size = now[at] ?? 0;
        // None moves, appears or is gone while it can be seen.
        expect((size - (before[at] ?? 0)).abs(), lessThan(1.5));
        largest[at] = math.max(largest[at] ?? 0, size);
      }
      // Nor does one lie on another.
      final places = now.keys.toList();
      for (var a = 0; a < places.length; a++) {
        for (var b = a + 1; b < places.length; b++) {
          expect((places[a] - places[b]).distance, greaterThan(2));
        }
      }
      before = now;
    }

    // Nine stars, six times over and more, and no place twice: the first time
    // some are on their way out before they can be seen.
    expect(largest.length, greaterThan(9 * 6));
    final sizes = largest.values.toList()..sort();
    expect(sizes.last, greaterThan(sizes.first * 2));
    // At rest all of them are there.
    expect(tester.hasRunningAnimations, isFalse);
    expect(before.length, 9);
  });
}
