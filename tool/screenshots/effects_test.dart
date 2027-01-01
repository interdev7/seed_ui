// Draws the moving pictures in `doc/data_display/tour_effects.md`.
//
//     ./tool/shoot_effects.sh
//
// Each effect plays round a target of its own, on a page as dark as a tour's
// mask makes it and with no panel in the way. Every frame is a PNG; the script
// puts them together. Where an effect comes back to where it began, exactly
// one round is taken, so the picture loops without a seam.
@Timeout(Duration(minutes: 5))
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seed_ui/seed_ui.dart';
// ignore: implementation_imports
import 'package:seed_ui/src/components/data_display/tour_effects.dart'
    show TourSpotlightScope;

import 'harness.dart';

const _page = Size(300, 160);

/// How much more of the page is taken in where an effect needs the room.
const _wider = {'plane': 1.75, 'comic': 1.2};
const _frame = Duration(milliseconds: 40);

enum _Target { round, pill, field }

/// An effect, what it is drawn round, when the taking begins and how long it
/// goes on, in milliseconds.
typedef _Shot = (String, Widget, _Target, int, int);

const _shots = <_Shot>[
  ('pulse', TourPulse(), _Target.round, 2600, 2600),
  ('beam', TourBeam(), _Target.pill, 2400, 2400),
  ('sparkles', TourSparkles(), _Target.pill, 2200, 4400),
  ('arrow', TourArrow(), _Target.round, 0, 3300),
  ('marker', TourMarker(), _Target.field, 0, 2400),
  ('focus', TourFocus(), _Target.field, 0, 2200),
  ('orbit', TourOrbit(), _Target.round, 3600, 3600),
  ('lightning', TourLightning(), _Target.pill, 3200, 3200),
  ('rhythm', TourRhythm(), _Target.round, 2400, 2400),
  ('vine', TourVine(), _Target.pill, 0, 3600),
  ('stage', TourStage(), _Target.round, 0, 3400),
  ('plane', TourPlane(), _Target.field, 0, 3600),
  ('tap', TourTap(), _Target.round, 2200, 2200),
  ('countdown', TourCountdown(), _Target.round, 0, 4000),
  ('confetti', TourConfetti(), _Target.pill, 0, 2800),
  ('liquid', TourLiquid(), _Target.pill, 4200, 4200),
  ('portal', TourPortal(), _Target.round, 2800, 2800),
  ('fireflies', TourFireflies(), _Target.pill, 0, 5200),
  ('comic', TourComic(word: 'NEW!'), _Target.round, 0, 2200),
  ('snow', TourSnow(), _Target.pill, 5000, 5000),
  ('new_year', TourNewYear(), _Target.round, 4800, 4800),
  ('pixel', TourPixel(), _Target.field, 0, 2600),
  ('cat', TourCat(), _Target.pill, 0, 4600),
];

class _Plus extends CustomPainter {
  const _Plus();

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final pen = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(c - const Offset(6, 0), c + const Offset(6, 0), pen)
      ..drawLine(c - const Offset(0, 6), c + const Offset(0, 6), pen);
  }

  @override
  bool shouldRepaint(_Plus old) => false;
}

void main() {
  for (final (name, effect, target, from, length) in _shots) {
    testWidgets(name, (tester) async {
      debugDisableShadows = false;
      await loadFonts();
      final wider = _wider[name] ?? 1;
      final size = _page * wider, ratio = 2 / wider;
      tester.view.physicalSize = _page * 2;
      tester.view.devicePixelRatio = ratio;
      addTearDown(tester.view.reset);

      final (hole, shape) = switch (target) {
        _Target.round => (const Size(48, 48), const CircleBorder()),
        _Target.pill => (const Size(150, 44), const StadiumBorder()),
        _Target.field => (
          const Size(128, 44),
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        ),
      };
      final rect = Rect.fromCenter(
        // A little low: what rises from a target needs more room than what
        // falls from it.
        center: Offset(size.width / 2, size.height * 0.6),
        width: hole.width,
        height: hole.height,
      );
      final stay = AnimationController(
        vsync: tester,
        duration: Duration(milliseconds: length),
      );
      final art = GlobalKey();
      await tester.pumpWidget(
        ConfigProvider(
          theme: ThemeData(token: const SeedToken(fontFamily: 'Arial')),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: MediaQuery(
              data: MediaQueryData(size: size),
              child: RepaintBoundary(
                key: art,
                child: ClipRect(
                  child: ColoredBox(
                    color: const Color(0xFF4A4F57),
                    child: Stack(
                      children: [
                        Positioned.fromRect(
                          rect: rect,
                          child: DecoratedBox(
                            decoration: ShapeDecoration(
                              color: const Color(0xFFFFFFFF),
                              shape: shape,
                            ),
                            child: target == _Target.round
                                ? const Padding(
                                    padding: EdgeInsets.all(6),
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        color: Color(0xFF1677FF),
                                        shape: BoxShape.circle,
                                      ),
                                      child: CustomPaint(painter: _Plus()),
                                    ),
                                  )
                                : Center(
                                    child: Text(
                                      target == _Target.pill
                                          ? 'Ask the assistant'
                                          : 'Monthly report',
                                      style: const TextStyle(
                                        fontFamily: 'Arial',
                                        fontSize: 14,
                                        color: Color(0xFF1F1F1F),
                                      ),
                                    ),
                                  ),
                          ),
                        ),
                        Positioned.fromRect(
                          rect: rect,
                          child: TourSpotlightScope(
                            spotlight: TourSpotlight(
                              rect: rect,
                              shape: shape,
                              autoplay: stay,
                            ),
                            child: effect,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      stay.forward();
      await tester.pump();
      await tester.pump(Duration(milliseconds: from));

      final dir = Directory('tool/screenshots/out/effects/$name')
        ..createSync(recursive: true);
      final boundary =
          art.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      for (var i = 0; i < length ~/ _frame.inMilliseconds; i++) {
        await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: ratio);
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          image.dispose();
          File('${dir.path}/${i.toString().padLeft(3, '0')}.png')
              .writeAsBytesSync(data!.buffer.asUint8List());
        });
        await tester.pump(_frame);
      }
      await tester.pumpWidget(const SizedBox.shrink());
      stay.dispose();
      debugDisableShadows = true;
    });
  }
}
