import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seed_ui/seed_ui.dart';

/// Keeps the circles it is asked for, and lets the rest go by.
class _Circles implements Canvas {
  final List<(Offset, double)> all = [];

  @override
  void drawCircle(Offset c, double radius, Paint paint) => all.add((c, radius));

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  testWidgets(
    'drops of all sizes fall alike, and the edge does not shake them',
    (tester) async {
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
      const frame = 0.016;
      final tracks = <List<(Offset, double)>>[];
      var live = <List<(Offset, double)>>[];
      for (var i = 0; i < 1200; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        final box = tester.renderObject<RenderCustomPaint>(
          find.descendant(
            of: find.byWidget(effect),
            matching: find.byType(CustomPaint),
          ),
        );
        final canvas = _Circles();
        box.painter!.paint(canvas, box.size);
        final next = <List<(Offset, double)>>[];
        for (final (c, radius) in canvas.all) {
          Offset expected(List<(Offset, double)> t) =>
              t.length < 2 ? t.last.$1 : t.last.$1 * 2 - t[t.length - 2].$1;
          final track = live
              .where(
                (t) => (expected(t) - c).distance < 2.5 && !next.contains(t),
              )
              .firstOrNull;
          if (track == null) {
            tracks.add([(c, radius)]);
            next.add(tracks.last);
          } else {
            next.add(track..add((c, radius)));
          }
        }
        live = next;
      }

      // In the air the speed changes by the same amount at every frame, straight
      // down. Anything that hangs on to the edge, or is shaken by it, does not
      // keep to that.
      const pull = Offset(0, 420 * frame * frame);
      final sizes = <double>[];
      for (final track in tracks) {
        var run = 0, longest = 0;
        for (var i = 2; i < track.length; i++) {
          final change = track[i].$1 - track[i - 1].$1 * 2 + track[i - 2].$1;
          run = (change - pull).distance < 0.002 ? run + 1 : 0;
          if (run > longest) longest = run;
        }
        if (longest >= 20) {
          sizes.add(track.map((e) => e.$2).reduce(math.max));
        }
      }
      expect(sizes.length, greaterThan(10));
      expect(sizes.reduce(math.max), greaterThan(sizes.reduce(math.min) * 2));
    },
  );
}
