import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide ThemeData;
import 'package:seed_ui/seed_ui.dart';

const _first = Rect.fromLTWH(200, 200, 40, 40);
const _second = Rect.fromLTWH(420, 380, 160, 40);

/// Two targets — a square and a wide one — with a tour over them.
class _Page extends StatefulWidget {
  const _Page({
    this.shape,
    this.effect,
    this.second = const TourStep(title: Text('Second')),
    this.duration,
    this.onTap,
    this.reduced = false,
  });

  final ShapeBorder? shape;
  final TourSpotlightBuilder? effect;
  final TourStep second;
  final Duration? duration;
  final VoidCallback? onTap;
  final bool reduced;

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> {
  final _a = GlobalKey();
  final _b = GlobalKey();
  final tour = TourController();

  @override
  void dispose() {
    tour.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConfigProvider(
    child: MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(disableAnimations: widget.reduced),
        child: child!,
      ),
      home: Scaffold(
        body: Stack(
          children: [
            Positioned.fromRect(
              rect: _first,
              child: GestureDetector(
                key: _a,
                behavior: HitTestBehavior.opaque,
                onTap: widget.onTap,
              ),
            ),
            Positioned.fromRect(
              rect: _second,
              child: SizedBox(key: _b),
            ),
            Positioned(
              left: 0,
              top: 0,
              child: Tour(
                controller: tour,
                shape: widget.shape,
                spotlightBuilder: widget.effect,
                duration: widget.duration,
                steps: [
                  TourStep(target: _a, title: const Text('First')),
                  TourStep(
                    target: _b,
                    title: widget.second.title,
                    shape: widget.second.shape,
                    spotlightBuilder: widget.second.spotlightBuilder,
                    duration: widget.second.duration,
                    curve: widget.second.curve,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

Future<TourController> _open(WidgetTester tester, _Page page) async {
  await tester.pumpWidget(page);
  final tour = tester.state<_PageState>(find.byType(_Page)).tour..open();
  // Not pumpAndSettle: most effects never do.
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump();
  return tour;
}

void main() {
  TourSpotlight? seen;
  Widget spy(BuildContext context, TourSpotlight spotlight) {
    seen = spotlight;
    return const SizedBox.expand();
  }

  setUp(() => seen = null);

  group('shape', () {
    testWidgets('a circle holds the whole of a wide target', (tester) async {
      final tour = await _open(
        tester,
        _Page(shape: const CircleBorder(), effect: spy),
      );
      tour.goTo(1);
      await tester.pumpAndSettle();
      expect(seen!.rect.width, _second.width + 12);
      expect(seen!.rect.height, seen!.rect.width);
      expect(seen!.rect.center, _second.center);
    });

    testWidgets('taps follow the shape, not its bounds', (tester) async {
      var taps = 0;
      await _open(
        tester,
        _Page(shape: const CircleBorder(), onTap: () => taps++),
      );
      await tester.tapAt(_first.center);
      expect(taps, 1);
      expect(find.text('First'), findsOneWidget);

      // Inside the square round the circle, outside the circle.
      await tester.tapAt(_first.topLeft - const Offset(4, 4));
      await tester.pumpAndSettle();
      expect(find.text('First'), findsNothing);
    });

    testWidgets('a custom path shape is cut without complaint', (tester) async {
      await _open(tester, const _Page(shape: StarBorder()));
      expect(tester.takeException(), isNull);
    });

    testWidgets('one shape flows into the next, inside its own limits even on '
        'a curve that overshoots', (tester) async {
      final tour = await _open(
        tester,
        _Page(
          effect: spy,
          second: const TourStep(
            title: Text('Second'),
            shape: StadiumBorder(),
            curve: Curves.easeOutBack,
          ),
        ),
      );
      expect(seen!.shape, isA<RoundedRectangleBorder>());
      tour.goTo(1);
      final between = <ShapeBorder>{};
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        between.add(seen!.shape);
      }
      expect(tester.takeException(), isNull);
      expect(between.length, greaterThan(3));
      expect(seen!.shape, isA<StadiumBorder>());
    });
  });

  group('spotlightBuilder', () {
    testWidgets('is laid out over the hole and told the panel\'s side', (
      tester,
    ) async {
      await _open(
        tester,
        _Page(
          effect: (context, spotlight) {
            seen = spotlight;
            return const SizedBox.expand(key: Key('effect'));
          },
        ),
      );
      expect(tester.getRect(find.byKey(const Key('effect'))), seen!.rect);
      expect(seen!.rect, _first.inflate(6));
      expect(seen!.panelSide, AxisDirection.down);
      expect(seen!.travelling, isFalse);
    });

    testWidgets('takes no taps from the target', (tester) async {
      var taps = 0;
      await _open(
        tester,
        _Page(
          effect: (_, _) => const ColoredBox(color: Colors.red),
          onTap: () => taps++,
        ),
      );
      await tester.tapAt(_first.center);
      expect(taps, 1);
    });

    testWidgets('a step has the last word', (tester) async {
      final tour = await _open(
        tester,
        _Page(
          effect: (_, _) => const TourMarker(),
          second: TourStep(
            title: const Text('Second'),
            spotlightBuilder: (_, _) => const TourFocus(),
          ),
        ),
      );
      expect(find.byType(TourMarker), findsOneWidget);
      tour.goTo(1);
      await tester.pumpAndSettle();
      expect(find.byType(TourMarker), findsNothing);
      expect(find.byType(TourFocus), findsOneWidget);
    });
  });

  testWidgets('a step times its own journey', (tester) async {
    final tour = await _open(
      tester,
      _Page(
        effect: spy,
        duration: const Duration(milliseconds: 100),
        second: const TourStep(
          title: Text('Second'),
          duration: Duration(seconds: 1),
          curve: Curves.linear,
        ),
      ),
    );
    tour.goTo(1);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    final half = Offset.lerp(_first.center, _second.center, 0.5)!;
    expect((seen!.rect.center - half).distance, lessThan(1));
    expect(seen!.travelling, isTrue);

    await tester.pump(const Duration(milliseconds: 600));
    expect(seen!.travelling, isFalse);

    // Back to a step that says nothing: the tour's own time.
    tour.goTo(0);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    expect(seen!.rect.center, _first.center);
  });

  group('effects', () {
    final all = <String, Widget Function(int? cycles)>{
      'TourPulse': (n) => TourPulse(cycles: n),
      'TourBeam': (n) => TourBeam(cycles: n),
      'TourSparkles': (n) => TourSparkles(cycles: n),
      'TourArrow': (n) => TourArrow(cycles: n),
      'TourOrbit': (n) => TourOrbit(cycles: n),
      'TourLightning': (n) => TourLightning(cycles: n),
      'TourRhythm': (n) => TourRhythm(cycles: n),
      for (final g in TourGesture.values)
        'TourTap ${g.name}': (n) => TourTap(gesture: g, cycles: n),
      'TourLiquid': (n) => TourLiquid(cycles: n),
      'TourPortal': (n) => TourPortal(cycles: n),
      'TourFireflies': (n) => TourFireflies(cycles: n),
      'TourSnow': (n) => TourSnow(cycles: n),
      'TourCat': (n) => TourCat(cycles: n),
      'TourNewYear': (n) => TourNewYear(cycles: n),
    };
    final once = <String, Widget>{
      'TourMarker': const TourMarker(),
      'TourFocus': const TourFocus(),
      'TourVine': const TourVine(),
      'TourStage': const TourStage(),
      'TourPlane': const TourPlane(),
      'TourConfetti': const TourConfetti(),
      'TourComic': const TourComic(word: 'NEW!'),
      'TourPixel': const TourPixel(),
    };

    for (final MapEntry(key: name, value: make) in all.entries) {
      testWidgets('$name plays on, or for as long as it is told', (
        tester,
      ) async {
        await _open(tester, _Page(effect: (_, _) => make(null)));
        for (var i = 0; i < 40; i++) {
          await tester.pump(const Duration(milliseconds: 200));
        }
        expect(tester.takeException(), isNull);
        expect(tester.binding.hasScheduledFrame, isTrue);

        await tester.pumpWidget(const SizedBox());
        await _open(tester, _Page(effect: (_, _) => make(2)));
        await tester.pumpAndSettle();
        expect(tester.binding.hasScheduledFrame, isFalse);
      });
    }

    for (final MapEntry(key: name, value: effect) in once.entries) {
      testWidgets('$name plays once and the tour is idle again', (
        tester,
      ) async {
        await _open(tester, _Page(effect: (_, _) => effect));
        expect(tester.binding.hasScheduledFrame, isTrue);
        await tester.pumpAndSettle();
        expect(tester.binding.hasScheduledFrame, isFalse);
      });
    }

    testWidgets('none moves when the system asks for less motion', (
      tester,
    ) async {
      for (final effect in [
        for (final make in all.values) make(null),
        ...once.values,
      ]) {
        await _open(tester, _Page(reduced: true, effect: (_, _) => effect));
        await tester.pumpAndSettle();
        expect(tester.binding.hasScheduledFrame, isFalse);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('a frame of an effect rebuilds nothing', (tester) async {
      var builds = 0;
      await _open(
        tester,
        _Page(
          effect: (_, _) {
            builds++;
            return const TourPulse();
          },
        ),
      );
      final before = builds;
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(builds, before);
    });

    testWidgets('a step come back to plays its effect again', (tester) async {
      final tour = await _open(
        tester,
        _Page(effect: (_, _) => const TourMarker()),
      );
      await tester.pumpAndSettle();
      tour.goTo(1);
      await tester.pumpAndSettle();
      tour.goTo(0);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.binding.hasScheduledFrame, isTrue);
      await tester.pumpAndSettle();
    });
  });
}
