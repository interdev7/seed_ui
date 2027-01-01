import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seed_ui/seed_ui.dart';

/// Keeps the circles it is asked for, and lets the rest go by.
class _Circles implements Canvas {
  final List<Offset> centres = [];

  @override
  void drawCircle(Offset c, double radius, Paint paint) => centres.add(c);

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  testWidgets('a drop in the air is not shaken by the edge it left', (
    tester,
  ) async {
    const effect = TourLiquid(drops: 4);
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
                      child: ColoredBox(
                        key: target,
                        color: const Color(0xFF1677FF),
                        child: const SizedBox(width: 160, height: 40),
                      ),
                    ),
                    Tour(
                      controller: tour,
                      duration: Duration.zero,
                      shape: const StadiumBorder(),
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

    // The highlight of a drop is the only circle the effect draws, and moves
    // as the drop does. Each is followed from frame to frame.
    final tracks = <List<Offset>>[];
    var live = <List<Offset>>[];
    for (var frame = 0; frame < 500; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
      final box = tester.renderObject<RenderCustomPaint>(
        find.descendant(
          of: find.byWidget(effect),
          matching: find.byType(CustomPaint),
        ),
      );
      final canvas = _Circles();
      box.painter!.paint(canvas, box.size);
      final next = <List<Offset>>[];
      for (final c in canvas.centres) {
        final track = live
            .where((t) => (t.last - c).distance < 6 && !next.contains(t))
            .firstOrNull;
        if (track == null) {
          tracks.add([c]);
          next.add(tracks.last);
        } else {
          next.add(track..add(c));
        }
      }
      live = next;
    }

    var flights = 0;
    for (final track in tracks.where((t) => t.length > 165)) {
      flights++;
      // A throw changes its speed evenly; a shake changes it back and forth.
      // Well after the neck has broken, and before it touches down.
      for (var i = 66; i < 158; i++) {
        final jolt = track[i] - track[i - 1] * 2 + track[i - 2];
        expect(jolt.distance, lessThan(0.12), reason: 'frame $i of a flight');
      }
    }
    expect(flights, greaterThan(3));
  });
}
