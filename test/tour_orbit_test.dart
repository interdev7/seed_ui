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
  for (final size in const [Size(160, 40), Size(240, 240), Size(40, 160)]) {
    testWidgets('planets change smoothly as they come round a $size', (
      tester,
    ) async {
      const effect = TourOrbit(cycles: 2);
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
                        left: 250,
                        top: 100,
                        child: SizedBox.fromSize(key: target, size: size),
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

      List<(Offset, double)> planets() {
        final box = tester.renderObject<RenderCustomPaint>(
          find.descendant(
            of: find.byWidget(effect),
            matching: find.byType(CustomPaint),
          ),
        );
        final canvas = _Circles();
        box.painter!.paint(canvas, box.size);
        return canvas.all;
      }

      var before = planets();
      for (var i = 0; i < 500; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        final now = planets();
        // Whatever is drawn was there a frame ago, a little way back and all
        // but the same size: a rim does not pop up, nor does a planet.
        for (final (at, radius) in now) {
          expect(
            before.any(
              (b) => (b.$1 - at).distance < 9 && (b.$2 - radius).abs() < 0.35,
            ),
            isTrue,
            reason: 'frame $i, $at, $radius',
          );
        }
        before = now;
      }
      expect(tester.hasRunningAnimations, isFalse);
    });
  }
}
