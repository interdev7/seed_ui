import 'dart:math' as math;
import 'dart:ui' as ui show Gradient;
import 'dart:ui' show PathMetric, PointMode;

import 'package:flutter/widgets.dart';

import '../../theme/config_provider.dart';

/// The hole a tour cuts over a step's target, as handed to
/// `Tour.spotlightBuilder`.
@immutable
class TourSpotlight {
  /// Creates a [TourSpotlight].
  const TourSpotlight({
    required this.rect,
    required this.shape,
    this.travelling = false,
    this.panelSide,
    this.autoplay,
  });

  /// The bounds of the hole, in the overlay's coordinates.
  final Rect rect;

  /// The shape of the hole — part way between two steps' while travelling.
  final ShapeBorder shape;

  /// Whether the spotlight is still on its way to this step. The built-in
  /// effects wait for it to arrive.
  final bool travelling;

  /// Which side of the target the panel settled on; null while it is not
  /// known, and for a panel in the middle of the screen.
  final AxisDirection? panelSide;

  /// How far through its stay the step is, from 0 to 1, where the tour moves
  /// on by itself. Null where it waits for the reader.
  final Animation<double>? autoplay;

  /// The spotlight of the nearest tour, for an effect that is a widget of its
  /// own. Only found below a `spotlightBuilder`.
  static TourSpotlight of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<TourSpotlightScope>();
    assert(
      scope != null,
      'No TourSpotlight found: a tour effect belongs in a spotlightBuilder.',
    );
    return scope!.spotlight;
  }

  /// The hole's outline, [inflate] pixels further out, in the coordinates of
  /// the widget the builder returns — whose origin is the hole's top left.
  Path outline({double inflate = 0, TextDirection? textDirection}) {
    var border = shape;
    if (inflate != 0 && border is RoundedRectangleBorder) {
      // Parallel curves: the corner opens with the distance, or the outline
      // further out reads as a different shape.
      final r = border.borderRadius.resolve(textDirection ?? TextDirection.ltr);
      border = RoundedRectangleBorder(
        borderRadius: r + BorderRadius.circular(math.max(0, inflate)),
      );
    }
    return border.getOuterPath(
      (Offset.zero & rect.size).inflate(inflate),
      textDirection: textDirection,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TourSpotlight &&
          rect == other.rect &&
          shape == other.shape &&
          travelling == other.travelling &&
          panelSide == other.panelSide &&
          autoplay == other.autoplay;

  @override
  int get hashCode => Object.hash(rect, shape, travelling, panelSide, autoplay);
}

/// Hands the spotlight to the effects below it.
class TourSpotlightScope extends InheritedWidget {
  /// Creates a [TourSpotlightScope].
  const TourSpotlightScope({
    super.key,
    required this.spotlight,
    required super.child,
  });

  /// The spotlight handed down.
  final TourSpotlight spotlight;

  @override
  bool updateShouldNotify(TourSpotlightScope old) => spotlight != old.spotlight;
}

/// Waves that leave the edge of the spotlight and fade on the way out — for a
/// button that is new.
///
/// ![TourPulse](https://raw.githubusercontent.com/interdev7/seed_ui/main/doc/effects/pulse.webp)
class TourPulse extends StatelessWidget {
  /// Creates a [TourPulse].
  const TourPulse({
    super.key,
    this.color,
    this.waves = 3,
    this.spread = 32,
    this.duration = const Duration(milliseconds: 2600),
    this.cycles,
  }) : assert(waves > 0, 'a pulse needs a wave'),
       assert(cycles == null || cycles > 0, 'cycles must be positive');

  /// The waves' colour. Null takes the accent.
  final Color? color;

  /// How many waves are on their way at once.
  final int waves;

  /// How far a wave gets, in logical pixels.
  final double spread;

  /// How long one wave lives.
  final Duration duration;

  /// How many times it plays before coming to rest. Null never does.
  final int? cycles;

  @override
  Widget build(BuildContext context) => _Effect(
    duration: duration,
    cycles: cycles,
    color: color,
    painter: (scene) => _PulsePainter(scene, waves, spread),
  );
}

/// A streak of light that runs round the edge of the spotlight.
///
/// ![TourBeam](https://raw.githubusercontent.com/interdev7/seed_ui/main/doc/effects/beam.webp)
class TourBeam extends StatelessWidget {
  /// Creates a [TourBeam].
  const TourBeam({
    super.key,
    this.color,
    this.strokeWidth = 3,
    this.length = 0.35,
    this.duration = const Duration(milliseconds: 2400),
    this.cycles,
  }) : assert(length > 0 && length <= 1, 'length is a share of the outline'),
       assert(cycles == null || cycles > 0, 'cycles must be positive');

  /// The light's colour. Null takes the accent.
  final Color? color;

  /// How thick the streak is at its head.
  final double strokeWidth;

  /// How much of the outline the streak covers, from 0 to 1.
  final double length;

  /// How long one lap takes.
  final Duration duration;

  /// How many laps it runs before coming to rest. Null never does.
  final int? cycles;

  @override
  Widget build(BuildContext context) => _Effect(
    duration: duration,
    cycles: cycles,
    color: color,
    painter: (scene) => _BeamPainter(scene, strokeWidth, length),
  );
}

/// Four-pointed stars that twinkle round the spotlight — for something a
/// little magical.
///
/// Each comes up somewhere else every time, and of another size.
///
/// ![TourSparkles](https://raw.githubusercontent.com/interdev7/seed_ui/main/doc/effects/sparkles.webp)
class TourSparkles extends StatelessWidget {
  /// Creates a [TourSparkles].
  const TourSparkles({
    super.key,
    this.color,
    this.count = 9,
    this.size = 11,
    this.duration = const Duration(milliseconds: 2200),
    this.cycles,
  }) : assert(count > 0, 'sparkles need a star'),
       assert(cycles == null || cycles > 0, 'cycles must be positive');

  /// The stars' colour; every other one is a lighter shade of it. Null takes
  /// the accent.
  final Color? color;

  /// How many stars there are.
  final int count;

  /// The radius of the largest star.
  final double size;

  /// How long a star takes to come and go.
  final Duration duration;

  /// How many times they twinkle before coming to rest. Null never do.
  final int? cycles;

  @override
  Widget build(BuildContext context) => _Effect(
    duration: duration,
    cycles: cycles,
    color: color,
    painter: (scene) => _SparklesPainter(scene, count, size),
  );
}

/// A hand-drawn arrow that loops its way to the target, then nudges it.
///
/// It comes from the side the panel is not on.
///
/// ![TourArrow](https://raw.githubusercontent.com/interdev7/seed_ui/main/doc/effects/arrow.webp)
class TourArrow extends StatelessWidget {
  /// Creates a [TourArrow].
  const TourArrow({
    super.key,
    this.color,
    this.strokeWidth = 3.5,
    this.from,
    this.duration = const Duration(milliseconds: 1100),
    this.cycles,
  }) : assert(cycles == null || cycles > 0, 'cycles must be positive');

  /// The arrow's colour. Null takes the accent.
  final Color? color;

  /// How thick the line is.
  final double strokeWidth;

  /// Which side of the target it comes from. Null finds one with room, away
  /// from the panel.
  final AxisDirection? from;

  /// How long it takes to draw, and then to nudge once.
  final Duration duration;

  /// How many times it plays before coming to rest, the drawing being the
  /// first. Null never does.
  final int? cycles;

  @override
  Widget build(BuildContext context) => _Effect(
    duration: duration,
    cycles: cycles,
    color: color,
    painter: (scene) => _ArrowPainter(scene, strokeWidth, from),
  );
}

/// A loop round the target, drawn once as if with a marker. Nothing moves
/// after that.
///
/// ![TourMarker](https://raw.githubusercontent.com/interdev7/seed_ui/main/doc/effects/marker.webp)
class TourMarker extends StatelessWidget {
  /// Creates a [TourMarker].
  const TourMarker({
    super.key,
    this.color,
    this.strokeWidth = 3.5,
    this.duration = const Duration(milliseconds: 1000),
  });

  /// The ink. Null takes the accent.
  final Color? color;

  /// How thick the marker is.
  final double strokeWidth;

  /// How long the loop takes to draw.
  final Duration duration;

  @override
  Widget build(BuildContext context) => _Effect(
    duration: duration,
    cycles: 1,
    color: color,
    painter: (scene) => _MarkerPainter(scene, strokeWidth),
  );
}

/// A camera's focus brackets, which close on the target and lock with a flash.
/// Nothing moves after that.
///
/// ![TourFocus](https://raw.githubusercontent.com/interdev7/seed_ui/main/doc/effects/focus.webp)
class TourFocus extends StatelessWidget {
  /// Creates a [TourFocus].
  const TourFocus({
    super.key,
    this.color,
    this.strokeWidth = 3,
    this.distance = 44,
    this.duration = const Duration(milliseconds: 900),
  });

  /// The brackets' colour. Null takes the accent.
  final Color? color;

  /// How thick the brackets are.
  final double strokeWidth;

  /// How far out they start, in logical pixels.
  final double distance;

  /// How long they take to lock.
  final Duration duration;

  @override
  Widget build(BuildContext context) => _Effect(
    duration: duration,
    cycles: 1,
    color: color,
    painter: (scene) => _FocusPainter(scene, strokeWidth, distance),
  );
}

/// Little planets on tilted orbits. They pass behind the target and come round
/// in front of it.
///
/// ![TourOrbit](https://raw.githubusercontent.com/interdev7/seed_ui/main/doc/effects/orbit.webp)
class TourOrbit extends StatelessWidget {
  /// Creates an [TourOrbit].
  const TourOrbit({
    super.key,
    this.color,
    this.count = 3,
    this.size = 5,
    this.duration = const Duration(milliseconds: 3600),
    this.cycles,
  }) : assert(count > 0, 'an orbit needs a planet'),
       assert(cycles == null || cycles > 0, 'cycles must be positive');

  /// The planets' colour. Null takes the accent.
  final Color? color;

  /// How many planets there are, each on an orbit of its own.
  final int count;

  /// The radius of a planet.
  final double size;

  /// How long one turn takes.
  final Duration duration;

  /// How many times it plays before coming to rest. Null never does.
  final int? cycles;

  @override
  Widget build(BuildContext context) => _Effect(
    duration: duration,
    cycles: cycles,
    color: color,
    painter: (scene) => _OrbitPainter(scene, count, size),
  );
}

/// Electric arcs that crackle along the edge of the spotlight.
///
/// Each strike swells and dies away rather than blinking, and with the defaults
/// there are fewer than three a second — the limit accessibility guidelines set
/// for flashes.
///
/// ![TourLightning](https://raw.githubusercontent.com/interdev7/seed_ui/main/doc/effects/lightning.webp)
class TourLightning extends StatelessWidget {
  /// Creates a [TourLightning].
  const TourLightning({
    super.key,
    this.color,
    this.bolts = 3,
    this.strokeWidth = 2,
    this.duration = const Duration(milliseconds: 1600),
    this.cycles,
  }) : assert(bolts > 0, 'lightning needs a bolt'),
       assert(cycles == null || cycles > 0, 'cycles must be positive');

  /// The colour round the arcs' white core. Null takes the accent.
  final Color? color;

  /// How many arcs strike in one [duration].
  final int bolts;

  /// How thick an arc is.
  final double strokeWidth;

  /// How long one arc lives.
  final Duration duration;

  /// How many times it plays before coming to rest. Null never does.
  final int? cycles;

  @override
  Widget build(BuildContext context) => _Effect(
    duration: duration,
    cycles: cycles,
    color: color,
    painter: (scene) => _LightningPainter(scene, bolts, strokeWidth),
  );
}

/// An equaliser wrapped round the spotlight, its bars dancing to a beat — for
/// anything that plays, records or listens.
///
/// ![TourRhythm](https://raw.githubusercontent.com/interdev7/seed_ui/main/doc/effects/rhythm.webp)
class TourRhythm extends StatelessWidget {
  /// Creates a [TourRhythm].
  const TourRhythm({
    super.key,
    this.color,
    this.height = 18,
    this.strokeWidth = 3,
    this.duration = const Duration(milliseconds: 2400),
    this.cycles,
  }) : assert(strokeWidth > 0, 'a bar needs a thickness'),
       assert(cycles == null || cycles > 0, 'cycles must be positive');

  /// The bars' colour; every other one is a lighter shade of it. Null takes the accent.
  final Color? color;

  /// How tall a bar gets.
  final double height;

  /// How thick a bar is. The gap between two is a little more.
  final double strokeWidth;

  /// How long the rhythm takes to come round.
  final Duration duration;

  /// How many times it plays before coming to rest. Null never does.
  final int? cycles;

  @override
  Widget build(BuildContext context) => _Effect(
    duration: duration,
    cycles: cycles,
    color: color,
    painter: (scene) => _RhythmPainter(scene, height, strokeWidth),
  );
}

/// A vine that grows round the spotlight from both sides, puts out leaves and
/// comes into flower. Nothing moves after that.
///
/// ![TourVine](https://raw.githubusercontent.com/interdev7/seed_ui/main/doc/effects/vine.webp)
class TourVine extends StatelessWidget {
  /// Creates a [TourVine].
  const TourVine({
    super.key,
    this.color,
    this.strokeWidth = 2.5,
    this.size = 12,
    this.duration = const Duration(milliseconds: 2200),
  }) : assert(size > 0, 'a leaf needs a size');

  /// The vine's colour; the flowers are a lighter shade of it. Null takes the accent.
  final Color? color;

  /// How thick the stem is.
  final double strokeWidth;

  /// How long a leaf is.
  final double size;

  /// How long it takes to grow.
  final Duration duration;

  @override
  Widget build(BuildContext context) => _Effect(
    duration: duration,
    cycles: 1,
    color: color,
    painter: (scene) => _VinePainter(scene, strokeWidth, size),
  );
}

/// Two stage lights that sweep the screen, find the target and lock on it.
/// Nothing moves after that.
///
/// ![TourStage](https://raw.githubusercontent.com/interdev7/seed_ui/main/doc/effects/stage.webp)
class TourStage extends StatelessWidget {
  /// Creates a [TourStage].
  const TourStage({
    super.key,
    this.color,
    this.intensity = 0.5,
    this.duration = const Duration(milliseconds: 1900),
  }) : assert(intensity >= 0 && intensity <= 1, 'intensity is from 0 to 1');

  /// The tint of the light. Null takes the accent.
  final Color? color;

  /// How strong the light is at the lamp, from 0 to 1.
  final double intensity;

  /// How long the search takes.
  final Duration duration;

  @override
  Widget build(BuildContext context) => _Effect(
    duration: duration,
    cycles: 1,
    color: color,
    painter: (scene) => _StagePainter(scene, intensity),
  );
}

/// A paper plane that circles in, leaving a dashed trail, and comes to rest
/// beside the target. Nothing moves after that.
///
/// ![TourPlane](https://raw.githubusercontent.com/interdev7/seed_ui/main/doc/effects/plane.webp)
class TourPlane extends StatelessWidget {
  /// Creates a [TourPlane].
  const TourPlane({
    super.key,
    this.color,
    this.size = 14,
    this.strokeWidth = 2,
    this.duration = const Duration(milliseconds: 2400),
  }) : assert(size > 0, 'a plane needs a size');

  /// The colour of the plane and its trail. Null takes the accent.
  final Color? color;

  /// Half the length of the plane.
  final double size;

  /// How thick the trail is.
  final double strokeWidth;

  /// How long the flight takes.
  final Duration duration;

  @override
  Widget build(BuildContext context) => _Effect(
    duration: duration,
    cycles: 1,
    color: color,
    painter: (scene) => _PlanePainter(scene, size, strokeWidth),
  );
}

/// A burst of confetti from behind the target — for the last step, when it is
/// all done. It falls and is gone; nothing is left moving, or drawn.
///
/// ![TourConfetti](https://raw.githubusercontent.com/interdev7/seed_ui/main/doc/effects/confetti.webp)
class TourConfetti extends StatelessWidget {
  /// Creates a [TourConfetti].
  const TourConfetti({
    super.key,
    this.colors,
    this.count = 70,
    this.duration = const Duration(milliseconds: 2600),
  }) : assert(count > 0, 'confetti needs a piece');

  /// The colours of the pieces. Null takes a festive set of the kit's own.
  final List<Color>? colors;

  /// How many pieces fly.
  final int count;

  /// How long it takes to fall.
  final Duration duration;

  @override
  Widget build(BuildContext context) => _Effect(
    duration: duration,
    cycles: 1,
    color: null,
    painter: (scene) => _ConfettiPainter(scene, colors, count),
  );
}

/// What the hand of a [TourTap] shows.
enum TourGesture {
  /// One tap.
  tap,

  /// Two in quick succession.
  doubleTap,

  /// A press that is held, with a ring that fills round the finger.
  hold,

  /// A swipe towards the top.
  swipeUp,

  /// A swipe towards the bottom.
  swipeDown,

  /// A swipe to the left.
  swipeLeft,

  /// A swipe to the right.
  swipeRight,
}

/// A hand that shows what to do with the target: tap it, hold it, swipe it.
///
/// ![TourTap](https://raw.githubusercontent.com/interdev7/seed_ui/main/doc/effects/tap.webp)
class TourTap extends StatelessWidget {
  /// Creates a [TourTap].
  const TourTap({
    super.key,
    this.color,
    this.gesture = TourGesture.tap,
    this.size = 44,
    this.duration = const Duration(milliseconds: 2200),
    this.cycles,
  }) : assert(size > 0, 'a hand needs a size'),
       assert(cycles == null || cycles > 0, 'cycles must be positive');

  /// The hand's outline and the mark it leaves; the hand itself is white. Null
  /// takes the accent.
  final Color? color;

  /// What the hand does.
  final TourGesture gesture;

  /// How tall the hand is.
  final double size;

  /// How long the gesture takes, with the hand coming and going.
  final Duration duration;

  /// How many times it plays before coming to rest. Null never does.
  final int? cycles;

  @override
  Widget build(BuildContext context) => _Effect(
    duration: duration,
    cycles: cycles,
    color: color,
    painter: (scene) => _TapPainter(scene, gesture, size),
  );
}

/// The edge of the spotlight as a liquid: it sways and catches the light, and
/// lets go of drops, each on a neck that stretches, breaks and springs back.
///
/// The drops are of all sizes and obey gravity: those thrown from the top fall
/// in an arc, sink into the liquid again and send rings along it, or miss it
/// and fall past; underneath they drip. A big one is thrown lower, trembles
/// slower and makes more of a splash.
///
/// ![TourLiquid](https://raw.githubusercontent.com/interdev7/seed_ui/main/doc/effects/liquid.webp)
class TourLiquid extends StatelessWidget {
  /// Creates a [TourLiquid].
  const TourLiquid({
    super.key,
    this.color,
    this.amplitude = 8,
    this.drops = 4,
    this.duration = const Duration(milliseconds: 4200),
    this.cycles,
  }) : assert(drops >= 0, 'drops cannot be negative'),
       assert(cycles == null || cycles > 0, 'cycles must be positive');

  /// The effect's colour. Null takes the accent.
  final Color? color;

  /// How far the edge sways.
  final double amplitude;

  /// How many drops leave it in one [duration].
  final int drops;

  /// How long the edge takes to come back to where it was. Drops fall no slower
  /// for a longer one.
  final Duration duration;

  /// How many times it plays before coming to rest. Null never does.
  final int? cycles;

  @override
  Widget build(BuildContext context) => _Effect(
    duration: duration,
    cycles: cycles,
    color: color,
    painter: (scene) => _LiquidPainter(scene, amplitude, drops, duration),
  );
}

/// Particles drawn into the target along a spiral, as if it were a way through.
///
/// ![TourPortal](https://raw.githubusercontent.com/interdev7/seed_ui/main/doc/effects/portal.webp)
class TourPortal extends StatelessWidget {
  /// Creates a [TourPortal].
  const TourPortal({
    super.key,
    this.color,
    this.count = 80,
    this.spread = 90,
    this.duration = const Duration(milliseconds: 2800),
    this.cycles,
  }) : assert(count > 0, 'a portal needs a particle'),
       assert(cycles == null || cycles > 0, 'cycles must be positive');

  /// The effect's colour. Null takes the accent.
  final Color? color;

  /// How many particles are on their way at once.
  final int count;

  /// How far out they come from.
  final double spread;

  /// How long a particle takes to fall in.
  final Duration duration;

  /// How many times it plays before coming to rest. Null never does.
  final int? cycles;

  @override
  Widget build(BuildContext context) => _Effect(
    duration: duration,
    cycles: cycles,
    color: color,
    painter: (scene) => _PortalPainter(scene, count, spread),
  );
}

/// Fireflies that gather out of the dark, settle on the edge and glimmer.
///
/// ![TourFireflies](https://raw.githubusercontent.com/interdev7/seed_ui/main/doc/effects/fireflies.webp)
class TourFireflies extends StatelessWidget {
  /// Creates a [TourFireflies].
  const TourFireflies({
    super.key,
    this.color,
    this.count = 14,
    this.size = 2.6,
    this.duration = const Duration(milliseconds: 5200),
    this.cycles,
  }) : assert(count > 0, 'there must be a firefly'),
       assert(cycles == null || cycles > 0, 'cycles must be positive');

  /// The light. Null takes a warm yellow, whatever the accent.
  final Color? color;

  /// How many there are.
  final int count;

  /// The radius of one, without its glow.
  final double size;

  /// How long they take to gather, and then to glimmer.
  final Duration duration;

  /// How many times it plays before coming to rest. Null never does.
  final int? cycles;

  @override
  Widget build(BuildContext context) => _Effect(
    duration: duration,
    cycles: cycles,
    color: color ?? const Color(0xFFFFD45E),
    painter: (scene) => _FirefliesPainter(scene, count, size),
  );
}

/// A comic-book burst behind the target, with a word of your own beside it.
/// Nothing moves after that.
///
/// ![TourComic](https://raw.githubusercontent.com/interdev7/seed_ui/main/doc/effects/comic.webp)
class TourComic extends StatelessWidget {
  /// Creates a [TourComic].
  const TourComic({
    super.key,
    this.color,
    this.word,
    this.duration = const Duration(milliseconds: 800),
  });

  /// The effect's colour. Null takes the accent.
  final Color? color;

  /// What is shouted — 'NEW!', 'POW!' — on the side the panel is not on. It is a
  /// picture of a word and is not read out, so say it in the step as well. Null
  /// leaves the burst alone.
  final String? word;

  /// How long the burst takes to land.
  final Duration duration;

  @override
  Widget build(BuildContext context) => _Effect(
    duration: duration,
    cycles: 1,
    color: color,
    painter: (scene) => _ComicPainter(
      scene,
      word,
      context.softToken.fontFamily,
      context.softToken.fontFamilyFallback,
    ),
  );
}

/// Snow that falls past the target and settles on top of it.
///
/// ![TourSnow](https://raw.githubusercontent.com/interdev7/seed_ui/main/doc/effects/snow.webp)
class TourSnow extends StatelessWidget {
  /// Creates a [TourSnow].
  const TourSnow({
    super.key,
    this.color,
    this.count = 44,
    this.depth = 9,
    this.duration = const Duration(milliseconds: 5000),
    this.cycles,
  }) : assert(count > 0, 'snow needs a flake'),
       assert(cycles == null || cycles > 0, 'cycles must be positive');

  /// The snow. Null is white, whatever the accent.
  final Color? color;

  /// How many flakes are in the air.
  final int count;

  /// How deep it settles over the first [duration].
  final double depth;

  /// How long it takes to settle.
  final Duration duration;

  /// How many times it plays before coming to rest. Null never does.
  final int? cycles;

  @override
  Widget build(BuildContext context) => _Effect(
    duration: duration,
    cycles: cycles,
    color: color ?? const Color(0xFFFFFFFF),
    painter: (scene) => _SnowPainter(scene, count, depth),
  );
}

/// An outline that puts itself together out of pixels, like an old game.
/// Nothing moves after that.
///
/// ![TourPixel](https://raw.githubusercontent.com/interdev7/seed_ui/main/doc/effects/pixel.webp)
class TourPixel extends StatelessWidget {
  /// Creates a [TourPixel].
  const TourPixel({
    super.key,
    this.color,
    this.size = 6,
    this.duration = const Duration(milliseconds: 1300),
  }) : assert(size > 0, 'a pixel needs a size');

  /// The effect's colour. Null takes the accent.
  final Color? color;

  /// The side of a pixel.
  final double size;

  /// How long it takes to come together.
  final Duration duration;

  @override
  Widget build(BuildContext context) => _Effect(
    duration: duration,
    cycles: 1,
    color: color,
    painter: (scene) => _PixelPainter(scene, size),
  );
}

/// A cat that looks out from behind the target, rests its paws on the edge and
/// pats it. It comes out on the side the panel is not on.
///
/// ![TourCat](https://raw.githubusercontent.com/interdev7/seed_ui/main/doc/effects/cat.webp)
class TourCat extends StatelessWidget {
  /// Creates a [TourCat].
  const TourCat({
    super.key,
    this.color,
    this.size = 46,
    this.duration = const Duration(milliseconds: 4600),
    this.cycles,
  }) : assert(size > 0, 'a cat needs a size'),
       assert(cycles == null || cycles > 0, 'cycles must be positive');

  /// The cat's fur. Null is ginger, whatever the accent.
  final Color? color;

  /// How wide the cat is.
  final double size;

  /// How long it stays, from ears up to ears down.
  final Duration duration;

  /// How many times it plays before coming to rest. Null never does.
  final int? cycles;

  @override
  Widget build(BuildContext context) => _Effect(
    duration: duration,
    cycles: cycles,
    color: color ?? const Color(0xFFF3A04B),
    painter: (scene) => _CatPainter(scene, size),
  );
}

/// The New Year: a string of coloured lights round the target, a red hat on its
/// corner and fireworks over it.
///
/// ![TourNewYear](https://raw.githubusercontent.com/interdev7/seed_ui/main/doc/effects/new_year.webp)
class TourNewYear extends StatelessWidget {
  /// Creates a [TourNewYear].
  const TourNewYear({
    super.key,
    this.colors,
    this.hat = true,
    this.fireworks = 3,
    this.duration = const Duration(milliseconds: 4800),
    this.cycles,
  }) : assert(fireworks >= 0, 'fireworks cannot be negative'),
       assert(cycles == null || cycles > 0, 'cycles must be positive');

  /// The colours of the lights and the fireworks. Null takes a festive set of
  /// the kit's own.
  final List<Color>? colors;

  /// Whether the target wears a hat.
  final bool hat;

  /// How many fireworks go up in one [duration]. None leaves the sky alone.
  final int fireworks;

  /// How long the lights take to go through their pattern.
  final Duration duration;

  /// How many times it plays before coming to rest. Null never does.
  final int? cycles;

  @override
  Widget build(BuildContext context) => _Effect(
    duration: duration,
    cycles: cycles,
    color: null,
    painter: (scene) => _NewYearPainter(scene, colors, hat, fireworks),
  );
}

/// A ring round the target that runs out as the step's time does, where the
/// tour moves on by itself — see `Tour.autoplay`.
///
/// It keeps the tour's own time, so it stands still while the tour is held. On
/// a step that waits for the reader the ring stays whole.
///
/// ![TourCountdown](https://raw.githubusercontent.com/interdev7/seed_ui/main/doc/effects/countdown.webp)
class TourCountdown extends StatelessWidget {
  /// Creates a [TourCountdown].
  const TourCountdown({super.key, this.color, this.strokeWidth = 4})
    : assert(strokeWidth > 0, 'a ring needs a thickness');

  /// The ring's colour. Null takes the accent.
  final Color? color;

  /// How thick the ring is.
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final spotlight = TourSpotlight.of(context);
    if (spotlight.travelling) return const SizedBox.expand();
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: _CountdownPainter(
          _Scene(
            clock:
                (reduced ? null : spotlight.autoplay) ??
                kAlwaysDismissedAnimation,
            cycles: 1,
            spotlight: spotlight,
            screen: MediaQuery.sizeOf(context),
            textDirection: Directionality.maybeOf(context),
            color: color ?? context.softToken.primary.base,
          ),
          strokeWidth,
        ),
      ),
    );
  }
}

/// What a painter is given: where it is, its ink and its clock.
@immutable
class _Scene {
  const _Scene({
    required this.clock,
    required this.cycles,
    required this.spotlight,
    required this.screen,
    required this.textDirection,
    required this.color,
  });

  final Animation<double> clock;
  final int? cycles;
  final TourSpotlight spotlight;
  final Size screen;
  final TextDirection? textDirection;
  final Color color;

  /// Whether the effect has come to rest, or was never to move.
  bool get still => !clock.isAnimating;

  /// Cycles played so far.
  double get time => clock.value;

  /// From 0 to 1 over the last cycle, so an effect eases into its rest
  /// instead of jumping to it.
  double get settling {
    if (still) return 1;
    final n = cycles;
    return n == null ? 0 : (time - (n - 1)).clamp(0.0, 1.0);
  }

  Path outline([double inflate = 0]) =>
      spotlight.outline(inflate: inflate, textDirection: textDirection);

  @override
  bool operator ==(Object other) =>
      other is _Scene &&
      clock == other.clock &&
      cycles == other.cycles &&
      spotlight == other.spotlight &&
      screen == other.screen &&
      textDirection == other.textDirection &&
      color == other.color;

  @override
  int get hashCode =>
      Object.hash(clock, cycles, spotlight, screen, textDirection, color);
}

/// Counts cycles at an even pace, for ever or up to [cycles].
class _CycleSimulation extends Simulation {
  _CycleSimulation(Duration duration, this.cycles)
    : _seconds = math.max(
        1e-3,
        duration.inMicroseconds / Duration.microsecondsPerSecond,
      );

  final double _seconds;
  final int? cycles;

  @override
  double x(double time) =>
      math.min(time / _seconds, cycles?.toDouble() ?? double.infinity);

  @override
  double dx(double time) => 1 / _seconds;

  @override
  bool isDone(double time) => cycles != null && time / _seconds >= cycles!;
}

/// Runs a painter's clock.
///
/// A frame of an effect repaints its own layer and nothing else: the clock is
/// the painter's `repaint`, so no widget is rebuilt, and the boundary keeps
/// the mask and the page out of it. At rest the clock stops, and the tour
/// asks for no frames.
class _Effect extends StatefulWidget {
  const _Effect({
    required this.duration,
    required this.cycles,
    required this.color,
    required this.painter,
  });

  final Duration duration;
  final int? cycles;
  final Color? color;
  final _EffectPainter Function(_Scene scene) painter;

  @override
  State<_Effect> createState() => _EffectState();
}

class _EffectState extends State<_Effect> with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController.unbounded(
    vsync: this,
  );
  bool _started = false;
  bool _reduced = false;

  void _start() {
    _started = true;
    if (_reduced) {
      _clock.stop();
    } else {
      _clock.animateWith(_CycleSimulation(widget.duration, widget.cycles));
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final changed = reduced != _reduced;
    _reduced = reduced;
    if (TourSpotlight.of(context).travelling) return;
    if (!_started || changed) _start();
  }

  @override
  void didUpdateWidget(_Effect old) {
    super.didUpdateWidget(old);
    if (_started &&
        (old.duration != widget.duration || old.cycles != widget.cycles)) {
      _start();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final spotlight = TourSpotlight.of(context);
    if (!_started) return const SizedBox.expand();
    return RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: widget.painter(
          _Scene(
            clock: _clock,
            cycles: widget.cycles,
            spotlight: spotlight,
            screen: MediaQuery.sizeOf(context),
            textDirection: Directionality.maybeOf(context),
            color: widget.color ?? context.softToken.primary.base,
          ),
        ),
      ),
    );
  }
}

/// Paints in the hole's own coordinates, and is free to leave them.
///
/// What does not change from frame to frame — outlines, their metrics — is
/// worked out once per painter, and a painter lives until the spotlight moves.
abstract class _EffectPainter extends CustomPainter {
  _EffectPainter(this.scene) : super(repaint: scene.clock);

  final _Scene scene;

  /// What tells two painters of one kind apart, beside the scene.
  List<Object?> get look;

  Paint stroke(double width, double alpha) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = width
    ..color = fade(scene.color, alpha);

  static const _white = Color(0xFFFFFFFF);

  /// A lighter shade of the ink.
  late final Color light = Color.lerp(scene.color, _white, 0.6)!;

  /// The middle of the hole.
  late final Offset centre = scene.spotlight.rect.size.center(Offset.zero);

  /// Everything but the hole, for what must not be drawn over the target.
  late final Path outside = Path()
    ..fillType = PathFillType.evenOdd
    ..addRect((Offset.zero & scene.spotlight.rect.size).inflate(4000))
    ..addPath(scene.outline(), Offset.zero);

  /// From 0 to 1 over the first moments, so nothing pops up.
  double get arriving => scene.still ? 1 : math.min(1, scene.time * 4);

  /// A number from 0 to 1 that looks random and is the same every time.
  static double noise(num seed) {
    final v = math.sin(seed * 12.9898 + 4.1414) * 43758.5453;
    return v - v.floorToDouble();
  }

  /// A point of [metric] and the way out of the hole there.
  (Offset, Offset) spot(PathMetric metric, double offset) {
    final at = metric.getTangentForOffset(offset % metric.length)!;
    final n = Offset(-at.vector.dy, at.vector.dx);
    final d = at.position - centre;
    return (at.position, n.dx * d.dx + n.dy * d.dy < 0 ? -n : n);
  }

  /// A stretch of the outline, over the seam where it has to cross it.
  Path arc(PathMetric metric, double from, double to) {
    final total = metric.length;
    if (from >= 0) return metric.extractPath(from, to);
    if (to <= 0) return metric.extractPath(from + total, to + total);
    return metric.extractPath(from + total, total)
      ..addPath(metric.extractPath(0, to), Offset.zero);
  }

  /// How far the hole's edge is from [aim], going [away].
  double edgeFrom(Offset aim, Offset away) {
    final hole = scene.outline();
    var inside = 0.0, outside = scene.spotlight.rect.longestSide;
    for (var i = 0; i < 10; i++) {
      final mid = (inside + outside) / 2;
      hole.contains(aim + away * mid) ? inside = mid : outside = mid;
    }
    return outside;
  }

  /// How far along [edge] its lowest point is — or its highest — nearest the
  /// middle.
  double pole(PathMetric edge, {bool top = false}) {
    var best = 0.0, score = double.negativeInfinity;
    for (var i = 0; i < 90; i++) {
      final at = edge.length * i / 90;
      final p = edge.getTangentForOffset(at)!.position;
      final s = (top ? -p.dy : p.dy) - (p.dx - centre.dx).abs() * 0.1;
      if (s > score) (best, score) = (at, s);
    }
    return best;
  }

  /// [count] points evenly round the hole, [inflate] pixels out, each with the
  /// way out there, from the lowest on.
  List<(Offset, Offset)> ring(double inflate, int count) {
    final edge = scene.outline(inflate).computeMetrics().firstOrNull;
    if (edge == null) return const [];
    final from = pole(edge);
    return [
      for (var i = 0; i < count; i++)
        spot(edge, from + edge.length * i / count),
    ];
  }

  /// The length of the hole's edge.
  late final double around =
      scene.outline().computeMetrics().firstOrNull?.length ?? 0;

  /// A closed line through [points], rounded off between them.
  static Path smooth(List<Offset> points) {
    final n = points.length;
    final start = (points[n - 1] + points[0]) / 2;
    final path = Path()..moveTo(start.dx, start.dy);
    for (var i = 0; i < n; i++) {
      final p = points[i], mid = (p + points[(i + 1) % n]) / 2;
      path.quadraticBezierTo(p.dx, p.dy, mid.dx, mid.dy);
    }
    return path..close();
  }

  /// From 0 to 1 as [v] goes from [a] to [b], eased at both ends.
  static double ramp(double v, double a, double b) =>
      Curves.easeInOut.transform(((v - a) / (b - a)).clamp(0.0, 1.0));

  static Color fade(Color c, double alpha) =>
      c.withValues(alpha: c.a * alpha.clamp(0.0, 1.0));

  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(covariant _EffectPainter old) {
    if (old.scene != scene) return true;
    final a = look, b = old.look;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return true;
    }
    return false;
  }
}

class _PulsePainter extends _EffectPainter {
  _PulsePainter(super.scene, this.waves, this.spread);

  final int waves;
  final double spread;

  @override
  List<Object?> get look => [waves, spread];

  late final Path _hole = scene.outline();

  @override
  void paint(Canvas canvas, Size size) {
    if (!scene.still) {
      for (var i = 0; i < waves; i++) {
        final age = scene.time - i / waves;
        if (age < 0) continue;
        // No wave sets off that would not get there before the clock stops.
        final n = scene.cycles;
        if (n != null && age.floor() + i / waves > n - 1) continue;
        final life = age - age.floor();
        // The wave is the band between itself and the hole, so the target is
        // never tinted.
        canvas.drawPath(
          Path()
            ..fillType = PathFillType.evenOdd
            ..addPath(
              scene.outline(spread * Curves.easeOut.transform(life)),
              Offset.zero,
            )
            ..addPath(_hole, Offset.zero),
          Paint()..color = _EffectPainter.fade(scene.color, 0.45 * (1 - life)),
        );
      }
    }
    canvas.drawPath(_hole, stroke(2, 1));
  }
}

class _BeamPainter extends _EffectPainter {
  _BeamPainter(super.scene, this.width, this.length);

  final double width;
  final double length;

  @override
  List<Object?> get look => [width, length];

  static const _pieces = 12;

  late final Path _outline = scene.outline();
  late final PathMetric? _metric = _outline.computeMetrics().firstOrNull;

  @override
  void paint(Canvas canvas, Size size) {
    final rest = scene.settling;
    canvas.drawPath(_outline, stroke(width, 0.22 + 0.78 * rest));
    final metric = _metric;
    if (metric == null || rest >= 1) return;

    final total = metric.length;
    final head = scene.time % 1 * total;
    final piece = total * length / _pieces;
    // From the tail up, so the bright head lies over what trails it.
    for (var i = _pieces - 1; i >= 0; i--) {
      final strength = (1 - i / _pieces) * (1 - rest);
      final part = arc(metric, head - piece * (i + 1), head - piece * i);
      // Flat ends: round ones overlap at every join and read as beads.
      canvas
        ..drawPath(
          part,
          stroke(width * 4, 0.3 * strength)..strokeCap = StrokeCap.butt,
        )
        ..drawPath(
          part,
          stroke(width * (0.5 + strength / 2), strength)
            ..strokeCap = StrokeCap.butt,
        );
    }
    final tip = metric.getTangentForOffset(head)?.position;
    if (tip != null) {
      canvas.drawCircle(
        tip,
        width * 0.9,
        Paint()..color = _EffectPainter.fade(_EffectPainter._white, 1 - rest),
      );
    }
  }
}

class _SparklesPainter extends _EffectPainter {
  _SparklesPainter(super.scene, this.count, this.radius);

  final int count;
  final double radius;

  @override
  List<Object?> get look => [count, radius];

  /// A star of radius 1.
  static final Path _star = Path()
    ..moveTo(0, -1)
    ..quadraticBezierTo(0.12, -0.12, 1, 0)
    ..quadraticBezierTo(0.12, 0.12, 0, 1)
    ..quadraticBezierTo(-0.12, 0.12, -1, 0)
    ..quadraticBezierTo(-0.12, -0.12, 0, -1)
    ..close();

  late final PathMetric? _round = scene
      .outline(radius)
      .computeMetrics()
      .firstOrNull;

  /// How far into its life star [i] is when the clock starts. Steps of the
  /// golden ratio never bunch up, so they do not come up together.
  static double _phase(int i) => 0.2 + 0.8 * ((i * 0.6180339887) % 1);

  /// Where star [i] comes up for the [turn]th time: anywhere round the outline
  /// and at any distance, but never on top of another.
  ///
  /// There are twice as many stretches of outline as stars. All that are on
  /// the same turn are dealt different ones, and those a turn ahead take the
  /// stretches in between.
  Offset? _place(int i, int turn) {
    final round = _round;
    if (round == null) return null;
    final dealt = (_EffectPainter.noise(turn * 5 + 2) * count).floor();
    final stretch = 2 * ((i + dealt) % count) + turn % 2;
    final chance = _EffectPainter.noise(turn * 131 + i * 7 + 3);
    final along = (stretch + 0.1 + 0.8 * chance) / (2 * count);
    final at = round.getTangentForOffset(along * round.length)?.position;
    if (at == null) return null;
    final off = _EffectPainter.noise(turn * 71 + i * 13 + 11);
    return at + _outward(at) * (radius * 2 * off);
  }

  Offset _outward(Offset p) {
    final d = p - scene.spotlight.rect.size.center(Offset.zero);
    return d.distance == 0 ? Offset.zero : d / d.distance;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final time = scene.time, last = scene.cycles;
    for (var i = 0; i < count; i++) {
      final phase = _phase(i), age = time + phase;
      final turn = age.floor(), life = age - turn;
      var grown = math.sin(life * math.pi) * math.min(1.0, time * 4);
      if (scene.still) {
        grown = 1;
      } else if (last != null && turn >= last) {
        // Its last time up: it stays.
        grown = math.max(
          grown,
          Curves.easeOut.transform(math.min(1, life / phase)),
        );
      }
      if (grown <= 0.01) continue;
      final at = _place(i, turn);
      if (at == null) continue;
      // Another size every time, and more small ones than large.
      final chance = _EffectPainter.noise(turn * 37 + i * 17 + 29);
      final full = radius * (0.35 + 0.65 * math.pow(chance, 1.3));
      canvas
        ..save()
        ..translate(at.dx, at.dy)
        ..rotate((1 - grown) * 0.9)
        ..scale(full * grown)
        ..drawPath(
          _star,
          Paint()
            ..color = _EffectPainter.fade(
              i.isEven ? scene.color : light,
              grown,
            ),
        )
        ..restore();
    }
  }
}

class _ArrowPainter extends _EffectPainter {
  _ArrowPainter(super.scene, this.width, this.from);

  final double width;
  final AxisDirection? from;

  @override
  List<Object?> get look => [width, from];

  /// The room the arrow takes, away from the target and across.
  static const _reach = 104.0;
  static const _across = 58.0;

  /// The share of the drawing the line takes; the head has the rest.
  static const _landing = 0.84;

  double? _reached;

  /// Pointing right, its tip at the origin: a swoop, a curl and a landing.
  static final PathMetric _line =
      (Path()
            ..moveTo(-96, -40)
            ..cubicTo(-74, -58, -38, -50, -40, -28)
            ..cubicTo(-42, -12, -64, -16, -60, -32)
            ..cubicTo(-55, -50, -34, -12, 0, 0))
          .computeMetrics()
          .first;

  /// The side it comes from: asked for, or opposite the panel, or wherever
  /// there is most room that the panel has not taken.
  late final AxisDirection _side = from ?? _pick();

  AxisDirection _pick() {
    final r = scene.spotlight.rect;
    final room = {
      AxisDirection.up: r.top,
      AxisDirection.down: scene.screen.height - r.bottom,
      AxisDirection.left: r.left,
      AxisDirection.right: scene.screen.width - r.right,
    };
    final panel = scene.spotlight.panelSide;
    if (panel != null) {
      final opposite = flipAxisDirection(panel);
      if (room[opposite]! >= _reach) return opposite;
      room.remove(panel);
    }
    return room.entries.reduce((a, b) => b.value > a.value ? b : a).key;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final rect = scene.spotlight.rect;
    // What it aims at: inside the target, as deep as the target is thin, so on
    // a wide one it is not the far middle.
    final deep = size.shortestSide / 2;
    final (Offset aim, double turn) = switch (_side) {
      AxisDirection.left => (Offset(deep, size.height / 2), 0.0),
      AxisDirection.up => (Offset(size.width / 2, deep), math.pi / 2),
      AxisDirection.right => (
        Offset(size.width - deep, size.height / 2),
        math.pi,
      ),
      AxisDirection.down => (
        Offset(size.width / 2, size.height - deep),
        -math.pi / 2,
      ),
    };
    // The line bows to its own left; near an edge of the screen it is turned
    // over, so the curl stays on it.
    final bows = switch (_side) {
      AxisDirection.left => rect.center.dy >= _across,
      AxisDirection.up => scene.screen.width - rect.center.dx >= _across,
      AxisDirection.right => scene.screen.height - rect.center.dy >= _across,
      AxisDirection.down => rect.center.dx >= _across,
    };

    final drawn = scene.still ? 1.0 : math.min(1.0, scene.time);
    final ink = Curves.easeInOut.transform(math.min(1, drawn / _landing));
    final nudge = scene.still || scene.time < 1
        ? 0.0
        : math.sin(scene.time % 1 * math.pi);

    // It lands at a slant, so the tip stands off the aim along that slant:
    // over the middle of the edge it would point past the target.
    final angle = _line.getTangentForOffset(_line.length)!.vector.direction;
    final away = Offset.fromDirection(turn + (bows ? angle : -angle) + math.pi);
    final tip =
        aim + away * ((_reached ??= edgeFrom(aim, away)) + 8 + 8 * nudge);

    canvas
      ..save()
      ..translate(tip.dx, tip.dy)
      ..rotate(turn)
      ..scale(1, bows ? 1 : -1);
    final pen = stroke(width, 1);
    if (ink > 0) canvas.drawPath(_line.extractPath(0, _line.length * ink), pen);

    // The head opens once the line has landed.
    final open = ((drawn - _landing) / (1 - _landing)).clamp(0.0, 1.0);
    if (open > 0) {
      for (final side in const [-1, 1]) {
        canvas.drawLine(
          Offset.zero,
          Offset.fromDirection(angle + math.pi + side * 0.55, 17 * open),
          pen,
        );
      }
    }
    canvas.restore();
  }
}

class _MarkerPainter extends _EffectPainter {
  _MarkerPainter(super.scene, this.width);

  final double width;

  @override
  List<Object?> get look => [width];

  /// Two laps and a bit by an unsteady hand, clear of the hole throughout.
  late final PathMetric? _loop = _draw().computeMetrics().firstOrNull;

  Path _draw() {
    final size = scene.spotlight.rect.size;
    final c = size.center(Offset.zero);
    final round = scene.spotlight.shape is CircleBorder;
    const steps = 72;
    const laps = 2.12;
    Offset at(int i) {
      final done = i / steps;
      final a = -2.2 + done * laps * 2 * math.pi;
      // Round a circle a ring; round anything else a squarish ellipse, since a
      // true one has to stand far off a wide button to clear its corners.
      double bend(double v) =>
          round ? v : v.sign * math.pow(v.abs(), 0.55).toDouble();
      final sway = 9 + 5 * done + 2.5 * math.sin(a * 1.3 + 1);
      return c +
          Offset(
            bend(math.cos(a)) * (size.width / 2 * 1.06 + sway),
            bend(math.sin(a)) * (size.height / 2 * 1.06 + sway) -
                3 * math.sin(a / 2),
          );
    }

    final path = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < steps; i++) {
      final p = at(i), mid = (p + at(i + 1)) / 2;
      path.quadraticBezierTo(p.dx, p.dy, mid.dx, mid.dy);
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final loop = _loop;
    if (loop == null) return;
    final ink = scene.still
        ? 1.0
        : Curves.easeInOutCubic.transform(scene.time.clamp(0.0, 1.0));
    if (ink == 0) return;
    canvas.drawPath(loop.extractPath(0, loop.length * ink), stroke(width, 1));
  }
}

class _FocusPainter extends _EffectPainter {
  _FocusPainter(super.scene, this.width, this.distance);

  final double width;
  final double distance;

  @override
  List<Object?> get look => [width, distance];

  /// The share of the time spent closing in; the rest is the flash.
  static const _closing = 0.65;
  static const _clear = 6.0;

  late final Path _hole = scene.outline();

  @override
  void paint(Canvas canvas, Size size) {
    final time = scene.still ? 1.0 : scene.time.clamp(0.0, 1.0);
    final close = math.min(1.0, time / _closing);
    final out = _clear + distance * (1 - Curves.easeOutBack.transform(close));
    final r = (Offset.zero & size).inflate(out);
    final arm = (size.shortestSide * 0.3).clamp(10.0, 26.0);
    const corner = Radius.circular(7);

    canvas.drawPath(
      Path()
        ..moveTo(r.left, r.top + arm)
        ..lineTo(r.left, r.top + 7)
        ..arcToPoint(Offset(r.left + 7, r.top), radius: corner)
        ..lineTo(r.left + arm, r.top)
        ..moveTo(r.right - arm, r.top)
        ..lineTo(r.right - 7, r.top)
        ..arcToPoint(Offset(r.right, r.top + 7), radius: corner)
        ..lineTo(r.right, r.top + arm)
        ..moveTo(r.right, r.bottom - arm)
        ..lineTo(r.right, r.bottom - 7)
        ..arcToPoint(Offset(r.right - 7, r.bottom), radius: corner)
        ..lineTo(r.right - arm, r.bottom)
        ..moveTo(r.left + arm, r.bottom)
        ..lineTo(r.left + 7, r.bottom)
        ..arcToPoint(Offset(r.left, r.bottom - 7), radius: corner)
        ..lineTo(r.left, r.bottom - arm),
      stroke(width, close),
    );

    final flash = (time - _closing) / (1 - _closing);
    if (flash > 0 && flash < 1) {
      canvas.drawPath(_hole, stroke(2 + 8 * flash, 0.8 * (1 - flash)));
    }
  }
}

class _OrbitPainter extends _EffectPainter {
  _OrbitPainter(super.scene, this.count, this.radius);

  final int count;
  final double radius;

  @override
  List<Object?> get look => [count, radius];

  /// How much of its orbit a planet trails behind it, in radians.
  static const _tail = 0.75;

  late final Size _hole = scene.spotlight.rect.size;

  /// Half the length of each orbit. Its ends have to be clear of the target,
  /// whichever way it lies: that is where a planet passes from behind it to the
  /// front.
  late final List<double> _long = [
    for (var i = 0; i < count; i++)
      math.min(
            _hole.width / 2 / math.max(1e-6, math.cos(_tilt(i)).abs()),
            _hole.height / 2 / math.max(1e-6, math.sin(_tilt(i)).abs()),
          ) +
          23 +
          radius,
  ];
  late final double _short = _hole.shortestSide / 2 * 0.55 + 6;

  /// Orbits fan out like an atom's round a square, and lie nearly flat along
  /// a wide target, where the same fan would take half the screen.
  double _tilt(int i) {
    final along = _hole.height > _hole.width ? math.pi / 2 : 0.0;
    if (count == 1) {
      return along - 0.35 * _hole.shortestSide / _hole.longestSide;
    }
    final fan = math.pi * (1 - 1 / count) * (i / (count - 1) - 0.5);
    return along + fan * _hole.shortestSide / _hole.longestSide;
  }

  late final Path _rings = () {
    final path = Path();
    for (var i = 0; i < count; i++) {
      final m = Matrix4.translationValues(centre.dx, centre.dy, 0)
        ..rotateZ(_tilt(i));
      path.addPath(
        Path()..addOval(
          Rect.fromCenter(
            center: Offset.zero,
            width: _long[i] * 2,
            height: _short * 2,
          ),
        ),
        Offset.zero,
        matrix4: m.storage,
      );
    }
    return path;
  }();

  Offset _at(int i, double angle) {
    final x = math.cos(angle) * _long[i], y = math.sin(angle) * _short;
    final t = _tilt(i), c = math.cos(t), s = math.sin(t);
    return centre + Offset(x * c - y * s, x * s + y * c);
  }

  /// What planet [i] trails from [from] to [to], when it is at [head] itself:
  /// one shape that narrows to nothing and fades on the way.
  void _trail(Canvas canvas, int i, double from, double to, double head) {
    const pieces = 14;
    final left = <Offset>[], right = <Offset>[];
    for (var k = 0; k <= pieces; k++) {
      final a = from + (to - from) * k / pieces;
      final at = _at(i, a);
      final run = _at(i, a + 0.01) - _at(i, a - 0.01);
      final side = Offset(-run.dy, run.dx) / math.max(1e-6, run.distance);
      final wide =
          radius * _near(a) * 0.8 * math.max(0, 1 - (head - a) / _tail);
      left.add(at + side * wide);
      right.add(at - side * wide);
    }
    final c = _at(i, head);
    canvas.drawPath(
      Path()..addPolygon([...left, ...right.reversed], true),
      Paint()
        ..shader = ui.Gradient.radial(
          c,
          math.max(1, (_at(i, head - _tail) - c).distance),
          [
            _EffectPainter.fade(scene.color, 0.6 * arriving),
            _EffectPainter.fade(scene.color, 0),
          ],
        ),
    );
  }

  /// Nearer is larger.
  static double _near(double angle) => 0.85 + 0.3 * math.sin(angle);

  void _planets(Canvas canvas, {required bool front}) {
    // The last turn slows down to a stop, and the trail catches up.
    final rest = scene.settling;
    final turned = scene.still
        ? 0.0
        : scene.time + rest * rest - rest * rest * rest;
    final tail = _tail * (1 - _EffectPainter.ramp(rest, 0.5, 1));
    for (var i = 0; i < count; i++) {
      // At rest they stand at the ends of their orbits, clear of the target.
      // From opposite ends, so they are never all behind it at once.
      final angle = (i.isEven ? -0.3 : math.pi - 0.3) + turned * 2 * math.pi;
      if (tail > 0.01) {
        // A planet that has come round still trails from the other side.
        final end = (angle / math.pi).floor() * math.pi;
        final from = angle - tail;
        for (final (a, b) in [
          if (from < end) (from, end),
          (math.max(from, end), angle),
        ]) {
          if (math.sin((a + b) / 2) >= 0 == front) {
            _trail(canvas, i, a, b, angle);
          }
        }
      }
      final height = math.sin(angle);
      if (height >= 0 != front) continue;
      final at = _at(i, angle), size = radius * _near(angle);
      if (front) {
        // A rim, or it is lost against a target of its own colour. It grows
        // on the way round.
        canvas.drawCircle(
          at,
          size + 1.5 * _EffectPainter.ramp(height, 0, 0.5),
          Paint()..color = _EffectPainter.fade(_EffectPainter._white, arriving),
        );
      }
      canvas.drawCircle(
        at,
        size,
        Paint()
          ..color = _EffectPainter.fade(
            i.isOdd ? light : scene.color,
            arriving,
          ),
      );
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..clipPath(outside)
      ..drawPath(_rings, stroke(1.25, 0.55 * arriving));
    _planets(canvas, front: false);
    canvas.restore();
    _planets(canvas, front: true);
  }
}

class _LightningPainter extends _EffectPainter {
  _LightningPainter(super.scene, this.bolts, this.width);

  final int bolts;
  final double width;

  @override
  List<Object?> get look => [bolts, width];

  static const _joints = 16;

  late final Path _hole = scene.outline();
  late final PathMetric? _edge = scene.outline(5).computeMetrics().firstOrNull;

  /// One arc, [life] of the way through: it writhes between two shapes, and
  /// forks outwards from its middle.
  void _strike(
    Canvas canvas,
    PathMetric edge,
    int seed,
    double life,
    double a,
  ) {
    if (a <= 0.01) return;
    final span = math.max(70.0, edge.length * 0.3);
    final from = _EffectPainter.noise(seed) * edge.length;
    final path = Path();
    for (var j = 0; j <= _joints; j++) {
      final (p, out) = spot(edge, from + span * j / _joints);
      final n = _EffectPainter.noise(seed * 31 + j);
      final m = _EffectPainter.noise(seed * 57 + j);
      final off = (n + (m - n) * life) * 13 * math.sin(j / _joints * math.pi);
      final q = p + out * off;
      j == 0 ? path.moveTo(q.dx, q.dy) : path.lineTo(q.dx, q.dy);
    }
    final (root, out) = spot(edge, from + span * 0.5);
    final along = Offset(-out.dy, out.dx);
    path.moveTo(root.dx + out.dx * 6, root.dy + out.dy * 6);
    for (var j = 1; j <= 4; j++) {
      final sway = (_EffectPainter.noise(seed * 91 + j) - 0.5) * 16 + j * 3;
      final q = root + out * (6 + j * 6.5) + along * sway;
      path.lineTo(q.dx, q.dy);
    }
    canvas
      ..drawPath(path, stroke(width * 4.5, 0.3 * a))
      ..drawPath(path, stroke(width * 2, 0.95 * a))
      ..drawPath(
        path,
        stroke(width * 0.8, 1)
          ..color = _EffectPainter.fade(_EffectPainter._white, a),
      );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final rest = scene.settling;
    canvas.drawPath(_hole, stroke(width, 0.6 + 0.4 * rest));
    final edge = _edge;
    if (edge == null) return;
    for (var i = 0; i < bolts; i++) {
      // The still picture, which the last cycle fades to.
      _strike(canvas, edge, i * 7 + 3, 0, rest);
      if (rest == 1) continue;
      final age = scene.time + i / bolts;
      final life = age % 1;
      final swell = life < 0.12 ? life / 0.12 : 1 - (life - 0.12) / 0.88;
      _strike(
        canvas,
        edge,
        age.floor() * bolts + i + 11,
        life,
        swell * arriving * (1 - rest),
      );
    }
  }
}

class _RhythmPainter extends _EffectPainter {
  _RhythmPainter(super.scene, this.height, this.width);

  final double height;
  final double width;

  @override
  List<Object?> get look => [height, width];

  /// Where each bar stands and which way it grows.
  late final List<(Offset, Offset)> _bars = () {
    final edge = scene.outline(5).computeMetrics().firstOrNull;
    if (edge == null) return const <(Offset, Offset)>[];
    // An even number, so the two shades alternate across the seam as well.
    final n = (edge.length / (width * 2.4) / 2).floor().clamp(4, 80) * 2;
    return [for (var i = 0; i < n; i++) spot(edge, edge.length * i / n)];
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final t = scene.time * 2 * math.pi;
    final dark = <Offset>[], pale = <Offset>[];
    for (var i = 0; i < _bars.length; i++) {
      final (p, out) = _bars[i];
      // Whole turns only, so the rhythm meets itself where it comes round.
      final a = math.sin(4 * t + _EffectPainter.noise(i) * 2 * math.pi);
      final b = math.sin(3 * t + _EffectPainter.noise(i + 500) * 2 * math.pi);
      final level = math.pow((2 + a + b) / 4, 1.4) * arriving;
      (i.isEven ? dark : pale)
        ..add(p)
        ..add(p + out * (1 + (height - 1) * level));
    }
    // One call for each shade, however many bars there are.
    canvas
      ..drawPoints(PointMode.lines, dark, stroke(width, 1))
      ..drawPoints(PointMode.lines, pale, stroke(width, 1)..color = light);
  }
}

class _VinePainter extends _EffectPainter {
  _VinePainter(super.scene, this.width, this.leaf);

  final double width;
  final double leaf;

  @override
  List<Object?> get look => [width, leaf];

  /// The share of the time the stem takes; the last leaves open in the rest.
  static const _growing = 0.72;

  /// A leaf of length 1, its stalk at the origin.
  static final Path _blade = Path()
    ..quadraticBezierTo(0.35, -0.48, 1, 0)
    ..quadraticBezierTo(0.35, 0.48, 0, 0)
    ..close();

  static final Path _petals = () {
    final path = Path();
    for (var i = 0; i < 5; i++) {
      path.addOval(
        Rect.fromCircle(
          center: Offset.fromDirection(i * 2 * math.pi / 5, 0.55),
          radius: 0.42,
        ),
      );
    }
    return path;
  }();

  late final PathMetric? _edge = scene.outline(8).computeMetrics().firstOrNull;

  /// Where it comes out of the ground.
  late final double _root = pole(_edge!);

  Offset _stem(int way, double along) {
    final (p, out) = spot(_edge!, _root + way * along);
    return p + out * (2.5 * math.sin(along / 11));
  }

  late final List<PathMetric> _stems = [
    for (final way in const [-1, 1])
      () {
        final half = _edge!.length / 2;
        final n = math.max(8, (half / 5).ceil());
        final start = _stem(way, 0);
        final path = Path()..moveTo(start.dx, start.dy);
        for (var i = 1; i <= n; i++) {
          final p = _stem(way, half * i / n);
          path.lineTo(p.dx, p.dy);
        }
        return path.computeMetrics().first;
      }(),
  ];

  /// What grows on it: where, turned how, at what point of the stem's growth,
  /// and whether it is a flower.
  late final List<(Offset, double, double, bool)> _buds = () {
    final edge = _edge!;
    final half = edge.length / 2;
    final n = math.max(3, (half / (leaf * 1.45)).floor());
    return [
      for (final way in const [-1, 1])
        for (var i = 0; i < n; i++)
          () {
            final share = (i + 0.6) / n;
            final at = half * share;
            final (_, out) = spot(edge, _root + way * at);
            final lean = (i.isEven ? 0.75 : -0.35) * way;
            return (
              _stem(way, at),
              out.direction + lean,
              share,
              i % 4 == (way == 1 ? 2 : 0),
            );
          }(),
    ];
  }();

  @override
  void paint(Canvas canvas, Size size) {
    if (_edge == null) return;
    final time = scene.still ? 1.0 : scene.time.clamp(0.0, 1.0);
    final grown = Curves.easeInOut.transform(math.min(1, time / _growing));
    final pen = stroke(width, 1);
    for (final stem in _stems) {
      if (grown > 0) {
        canvas.drawPath(stem.extractPath(0, stem.length * grown), pen);
      }
    }
    final ink = Paint()..color = scene.color;
    final petal = Paint()..color = light;
    final heart = Paint()..color = _EffectPainter._white;
    for (final (at, turn, share, flower) in _buds) {
      // Each opens as the stem goes by, the last ones after it is done.
      final age = (time - share * _growing * 0.95) / 0.26;
      if (age <= 0) continue;
      final open = Curves.easeOutBack.transform(math.min(1, age));
      canvas
        ..save()
        ..translate(at.dx, at.dy)
        ..rotate(turn)
        ..scale(leaf * open);
      if (flower) {
        canvas
          ..translate(0.55, 0)
          ..drawPath(_petals, petal)
          ..drawCircle(Offset.zero, 0.3, ink)
          ..drawCircle(Offset.zero, 0.14, heart);
      } else {
        canvas.drawPath(_blade, ink);
      }
      canvas.restore();
    }
  }
}

class _StagePainter extends _EffectPainter {
  _StagePainter(super.scene, this.intensity);

  final double intensity;

  @override
  List<Object?> get look => [intensity];

  /// The share of the time spent searching; the rest is the flash.
  static const _search = 0.8;

  late final Path _hole = scene.outline();

  @override
  void paint(Canvas canvas, Size size) {
    final time = scene.still ? 1.0 : scene.time.clamp(0.0, 1.0);
    final sought = math.min(1.0, time / _search);
    final astray = 1 - Curves.easeInOutCubic.transform(sought);
    final rect = scene.spotlight.rect, screen = scene.screen;
    // From above, unless the target is too close to it for a beam to show.
    final above = rect.top >= 120 || rect.top > screen.height - rect.bottom;
    final y = (above ? -24.0 : screen.height + 24) - rect.top;

    canvas
      ..save()
      ..clipPath(outside);
    for (final side in const [-1, 1]) {
      final lamp = Offset(screen.width * (0.5 + side * 0.38) - rect.left, y);
      final swing = math.cos(sought * math.pi * 2.5);
      final aim =
          centre +
          Offset(
            side * swing * astray * screen.width * 0.45,
            math.sin(sought * math.pi * 3 + side) * astray * 90,
          );
      final way = aim - lamp;
      if (way.distance < 1) continue;
      final across = Offset(-way.dy, way.dx) / way.distance;
      final wide = size.width / 2 + 14, tall = size.height / 2 + 14;
      // The pool of light is an ellipse, and the beam meets it where it is
      // widest as seen from the lamp: one outline, with no corner sticking out.
      final reach = Offset(across.dx * wide, across.dy * tall).distance;
      final rim = Offset(
        across.dx * wide * wide / reach,
        across.dy * tall * tall / reach,
      );
      final a = aim + rim, b = aim - rim;
      final l = lamp + across * 5, r = lamp - across * 5;
      final colour = Color.lerp(light, _EffectPainter._white, 0.3)!;
      final glow = intensity * math.min(1.0, sought * 5);
      canvas.drawPath(
        Path()
          // The way round an oval is drawn, or the two would cancel out.
          ..moveTo(r.dx, r.dy)
          ..lineTo(b.dx, b.dy)
          ..lineTo(a.dx, a.dy)
          ..lineTo(l.dx, l.dy)
          ..close()
          ..addOval(
            Rect.fromCenter(center: aim, width: wide * 2, height: tall * 2),
          ),
        Paint()
          ..shader = ui.Gradient.linear(lamp, aim, [
            _EffectPainter.fade(colour, glow),
            _EffectPainter.fade(colour, glow * 0.55),
          ]),
      );
    }
    canvas.restore();

    final lock = ((time - _search) / (1 - _search)).clamp(0.0, 1.0);
    if (lock > 0) {
      canvas.drawPath(_hole, stroke(2.5, lock));
      if (lock < 1) {
        canvas.drawPath(_hole, stroke(3 + 12 * lock, 0.6 * (1 - lock)));
      }
    }
  }
}

class _PlanePainter extends _EffectPainter {
  _PlanePainter(super.scene, this.radius, this.width);

  final double radius;
  final double width;

  @override
  List<Object?> get look => [radius, width];

  /// A spiral in from afar, which ends on the side the panel is not on.
  late final PathMetric _flight = () {
    final size = scene.spotlight.rect.size;
    final end = switch (scene.spotlight.panelSide) {
      AxisDirection.up => math.pi / 2,
      AxisDirection.left => 0.0,
      AxisDirection.right => math.pi,
      _ => -math.pi / 2,
    };
    const steps = 90;
    final path = Path();
    for (var i = 0; i <= steps; i++) {
      final left = 1 - i / steps;
      final a = end + 0.35 - left * 2.3 * math.pi;
      final far = radius + 14 + 130 * math.pow(left, 1.5);
      final p =
          centre +
          Offset(
            math.cos(a) * (size.width / 2 + far),
            math.sin(a) * (size.height / 2 + far),
          );
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    return path.computeMetrics().first;
  }();

  /// The trail as loose ends, two to a dash.
  late final List<Offset> _dashes = [
    for (var at = 0.0; at + 6 < _flight.length; at += 13) ...[
      _flight.getTangentForOffset(at)!.position,
      _flight.getTangentForOffset(at + 6)!.position,
    ],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final time = scene.still ? 1.0 : scene.time.clamp(0.0, 1.0);
    final flown = _flight.length * Curves.easeOutSine.transform(time);
    // Up to the plane's tail, and not under it.
    final dashes = ((flown - radius - 6) / 13).floor().clamp(
      0,
      _dashes.length ~/ 2,
    );
    if (dashes > 0) {
      canvas.drawPoints(
        PointMode.lines,
        _dashes.sublist(0, dashes * 2),
        stroke(width, 0.75),
      );
    }

    final at = _flight.getTangentForOffset(flown)!;
    canvas
      ..save()
      ..translate(at.position.dx, at.position.dy)
      ..rotate(at.vector.direction)
      // It banks on the way and levels out to land.
      ..scale(radius, radius * (1 - 0.3 * math.sin(time * math.pi * 3).abs()));
    final near = Paint()..color = scene.color;
    canvas
      ..drawPath(_wing, Paint()..color = _EffectPainter._white)
      ..drawPath(_wing.transform(_flip), Paint()..color = light)
      ..drawPath(_keel, near)
      ..drawPath(_wing, _rim)
      ..drawPath(_wing.transform(_flip), _rim)
      ..restore();
  }

  late final Paint _rim = stroke(1.5 / radius, 1);

  static final _flip = Matrix4.diagonal3Values(1, -1, 1).storage;

  static final Path _wing = Path()
    ..moveTo(1, 0)
    ..lineTo(-0.9, -0.8)
    ..lineTo(-0.5, -0.1)
    ..close();

  static final Path _keel = Path()
    ..moveTo(1, 0)
    ..lineTo(-0.5, -0.1)
    ..lineTo(-0.75, 0)
    ..lineTo(-0.5, 0.1)
    ..close();
}

class _ConfettiPainter extends _EffectPainter {
  _ConfettiPainter(super.scene, this.colors, this.count);

  final List<Color>? colors;
  final int count;

  @override
  List<Object?> get look => [colors, count];

  static const _festive = [
    Color(0xFFFF4D6D),
    Color(0xFFFFC53D),
    Color(0xFF36CFC9),
    Color(0xFF597EF7),
    Color(0xFFB37FEB),
    Color(0xFF73D13D),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    // It ends with nothing; the still picture is of it in full flight.
    final time = scene.still && scene.time == 0 ? 0.3 : scene.time;
    if (time >= 1) return;
    final u = time * 2.6;
    final flown = 1 - math.exp(-3.4 * u);
    final palette = (colors?.isEmpty ?? true) ? _festive : colors!;
    // A path for each colour rather than a call for each piece.
    final sheets = [for (final _ in palette) Path()];
    for (var i = 0; i < count; i++) {
      final a = -math.pi / 2 + (_EffectPainter.noise(i) - 0.5) * 2.5;
      final v = 80 + 190 * _EffectPainter.noise(i + 100);
      final p =
          centre +
          Offset(
            math.cos(a) * (v + size.width / 2) * flown +
                math.sin(u * 5 + i) * 7 * flown,
            math.sin(a) * (v + size.height / 2) * flown + 62 * u * u,
          );
      // Turning over as it falls: a piece seen edge on has no height.
      final turn = i + u * (3 + 5 * _EffectPainter.noise(i + 200));
      final w = 4 + 3 * _EffectPainter.noise(i + 300);
      final along = Offset.fromDirection(turn, w);
      final over = Offset.fromDirection(
        turn + math.pi / 2,
        (i % 3 == 0 ? 1.6 : 3.2) * math.cos(u * 9 + i * 2),
      );
      final sheet = sheets[i % sheets.length];
      if (i % 4 == 1) {
        sheet.addOval(Rect.fromCenter(center: p, width: w, height: w * 0.9));
      } else {
        sheet.addPolygon([
          p - along - over,
          p + along - over,
          p + along + over,
          p - along + over,
        ], true);
      }
    }
    canvas
      ..save()
      ..clipPath(outside);
    final alpha = 1 - _EffectPainter.ramp(time, 0.7, 1);
    for (var i = 0; i < sheets.length; i++) {
      canvas.drawPath(
        sheets[i],
        Paint()..color = _EffectPainter.fade(palette[i], alpha),
      );
    }
    canvas.restore();
  }
}

class _TapPainter extends _EffectPainter {
  _TapPainter(super.scene, this.gesture, this.size);

  final TourGesture gesture;
  final double size;

  @override
  List<Object?> get look => [gesture, size];

  /// A hand one unit tall, pointing up, the tip of its finger at the origin.
  static final Path _hand = () {
    Path finger(double l, double t, double r, double b) =>
        Path()
          ..addRRect(RRect.fromLTRBR(l, t, r, b, Radius.circular((r - l) / 2)));
    return Path()
      ..addPath(finger(-0.1, 0, 0.1, 0.8), Offset.zero)
      ..addPath(finger(0.07, 0.36, 0.26, 0.85), Offset.zero)
      ..addPath(finger(0.23, 0.4, 0.42, 0.85), Offset.zero)
      ..addPath(finger(0.39, 0.45, 0.57, 0.85), Offset.zero)
      ..addPath(
        finger(-0.1, -0.52, 0.1, 0.05),
        const Offset(0.02, 0.86),
        matrix4: Matrix4.rotationZ(-0.75).storage,
      )
      ..addRRect(
        RRect.fromLTRBR(-0.1, 0.56, 0.57, 1, const Radius.circular(0.2)),
      );
  }();

  static final Path _knuckles = Path()
    ..moveTo(0.1, 0.5)
    ..lineTo(0.1, 0.64)
    ..moveTo(0.25, 0.52)
    ..lineTo(0.25, 0.64)
    ..moveTo(0.405, 0.55)
    ..lineTo(0.405, 0.64);

  Paint _edging(double width, double alpha) =>
      stroke(width, 1)
        ..color = _EffectPainter.fade(_EffectPainter._white, alpha);

  double _press(double t) {
    double bump(double from, double to) =>
        _EffectPainter.ramp(t, from, from + 0.07) *
        (1 - _EffectPainter.ramp(t, to - 0.07, to));
    return switch (gesture) {
      TourGesture.tap => bump(0.3, 0.48),
      TourGesture.doubleTap => bump(0.28, 0.42) + bump(0.46, 0.6),
      TourGesture.hold => bump(0.26, 0.82),
      _ => bump(0.26, 0.76),
    };
  }

  @override
  void paint(Canvas canvas, Size hole) {
    final rest = scene.settling;
    final t = scene.still ? 0.0 : scene.time % 1;
    final here = _EffectPainter.ramp(t, 0, 0.22);
    final gone = _EffectPainter.ramp(t, 0.84, 1);
    final alpha = math.max(here * (1 - gone), rest);
    final press = _press(t) * (1 - rest);

    // The hand hangs below the target, as a hand does — unless the panel is
    // there, when it reaches in from the side with more room.
    final rect = scene.spotlight.rect;
    final below =
        scene.spotlight.panelSide != AxisDirection.down &&
        rect.bottom + size * 0.6 < scene.screen.height;
    final mirrored =
        scene.screen.width - rect.right < size && rect.left >= size;
    final side = mirrored ? -1.0 : 1.0;
    final turn = below ? -0.35 : -1.75;
    final inset = hole.shortestSide * 0.3;
    final rest0 = below
        ? Offset(centre.dx, centre.dy + hole.height * 0.12)
        : Offset(centre.dx + side * (hole.width / 2 - inset), centre.dy);

    final way = switch (gesture) {
      TourGesture.swipeUp => const Offset(0, -1),
      TourGesture.swipeDown => const Offset(0, 1),
      TourGesture.swipeLeft => const Offset(-1, 0),
      TourGesture.swipeRight => const Offset(1, 0),
      _ => Offset.zero,
    };
    final swiped = _EffectPainter.ramp(t, 0.34, 0.72) * (1 - rest);
    const travel = 56.0;
    // A swipe is drawn through the middle of the target.
    final start = way == Offset.zero ? rest0 : centre - way * (travel / 2);
    final tip = start + way * (travel * swiped);

    // What the finger leaves on the glass.
    void ring(double age) {
      if (age <= 0 || age >= 1) return;
      final radius = 8 + 24 * Curves.easeOut.transform(age);
      final alpha = (1 - age) * (1 - rest);
      // Edged in white, or it is lost on a target of its own colour.
      canvas
        ..drawCircle(tip, radius, _edging(6, alpha))
        ..drawCircle(tip, radius, stroke(3, alpha));
    }

    switch (gesture) {
      case TourGesture.tap:
        ring((t - 0.36) / 0.34);
      case TourGesture.doubleTap:
        ring((t - 0.34) / 0.3);
        ring((t - 0.52) / 0.3);
      case TourGesture.hold:
        final held = ((t - 0.33) / 0.42).clamp(0.0, 1.0);
        if (press > 0) {
          canvas
            ..drawCircle(tip, 24, _edging(8, press))
            ..drawCircle(tip, 24, stroke(4, 0.25 * press))
            ..drawArc(
              Rect.fromCircle(center: tip, radius: 24),
              -math.pi / 2,
              held * 2 * math.pi,
              false,
              stroke(4, press),
            );
        }
      default:
        if (swiped > 0 && press > 0) {
          canvas
            ..drawLine(start, tip, _edging(16, 0.7 * press))
            ..drawLine(start, tip, stroke(10, 0.45 * press));
        }
    }

    if (alpha <= 0) return;
    final body = Offset.fromDirection(math.pi / 2 + turn);
    final away = (1 - here) * (1 - rest) * 36 + (1 - press) * 5;
    final at = tip + Offset(body.dx * side, body.dy) * away;
    final scale = size * (1 - 0.1 * press);
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..scale(scale * side, scale)
      ..rotate(turn)
      // Reaching in from the side, the thumb is on top.
      ..scale(below ? 1 : -1, 1)
      // One outline round the lot: inked first, and filled over the joins.
      ..drawPath(_hand, stroke(4 / size, alpha))
      ..drawPath(
        _hand,
        Paint()..color = _EffectPainter.fade(_EffectPainter._white, alpha),
      )
      ..drawPath(_knuckles, stroke(1.5 / size, alpha))
      ..restore();
  }
}

class _LiquidPainter extends _EffectPainter {
  _LiquidPainter(super.scene, this.amplitude, this.drops, this.duration);

  final double amplitude;
  final int drops;
  final Duration duration;

  @override
  List<Object?> get look => [amplitude, drops, duration];

  /// How far out the points of [_edge] lie. Not on the hole itself: round a
  /// sharp corner of that there would be none, and the liquid has no corners.
  static const _out = 10.0;

  late final List<(Offset, Offset)> _edge = ring(
    _out,
    (around / 3.5).round().clamp(48, 260),
  );

  /// Where a drop may leave, which is where the edge looks up or down: it is
  /// thrown from the top and drips from underneath. Not under the panel, where nobody would see it,
  /// nor where a side runs into a corner. The edge bends one way on one
  /// side of such a point and another way on the other, and a meniscus would
  /// stand off it.
  late final List<int> _mouths = () {
    final panel = switch (scene.spotlight.panelSide) {
      AxisDirection.up => const Offset(0, -1),
      AxisDirection.down => const Offset(0, 1),
      AxisDirection.left => const Offset(-1, 0),
      AxisDirection.right => const Offset(1, 0),
      null => Offset.zero,
    };
    final n = _edge.length;
    final open = [
      for (var i = 0; i < n; i++)
        if (_edge[i].$2.dx * panel.dx + _edge[i].$2.dy * panel.dy < 0.35) i,
    ];
    final reach = math.max(1, (18 * n / around).round());
    double turn(int a, int b) {
      final p = _edge[a % n].$2, q = _edge[b % n].$2;
      return math.atan2(p.dx * q.dy - p.dy * q.dx, p.dx * q.dx + p.dy * q.dy);
    }

    final even = [
      for (final i in open)
        if ((turn(i - reach + n, i) - turn(i, i + reach)).abs() < 0.12) i,
    ];
    final apt = [
      for (final i in even)
        if (_edge[i].$2.dy < -0.5 || _edge[i].$2.dy > 0.7) i,
    ];
    if (apt.isNotEmpty) return apt;
    return even.isEmpty ? open : even;
  }();

  /// Where a drop may come down.
  late final List<int> _tops = [
    for (final i in _mouths)
      if (_edge[i].$2.dy < -0.6) i,
  ];

  /// How far the edge reaches to the left and to the right.
  late final (double, double) _breadth = (
    _edge.map((e) => e.$1.dx).reduce(math.min),
    _edge.map((e) => e.$1.dx).reduce(math.max),
  );

  /// What everything in the air falls with, in pixels per second squared. The
  /// same for all, whatever their size.
  static const _gravity = 420.0;

  static Offset _thrown(Offset from, Offset speed, double seconds) =>
      from + speed * seconds + Offset(0, _gravity * seconds * seconds / 2);

  /// Seconds in a cycle, as the drops count them. A drop needs about four for
  /// all it does, so a shorter cycle hurries it; a longer one does not make it
  /// fall any slower.
  late final double _seconds = math.max(
    4.2,
    duration.inMicroseconds / Duration.microsecondsPerSecond,
  );

  /// The drops under way, by number: each is worked out once, not at every
  /// frame.
  final Map<int, _Drop> _known = {};

  _Drop _dropOf(int seed, int from, double born) {
    if (_known[seed] case final drop?) return drop;
    if (_known.length > drops * 2) _known.clear();
    double chance(int what) => _EffectPainter.noise(seed * 7 + what * 31 + 5);

    // Many small ones to a big one, as in any splash.
    final size = math.pow(chance(1), 1.6).toDouble();
    final radius = 2.6 + 6.4 * size;
    final far = radius * _far;
    final drips = _edge[from].$2.dy > 0;
    // The same push throws a small one higher. What drips only falls.
    final speed = drips
        ? math.sqrt(2 * _gravity * (far - radius * _ready))
        : math.sqrt(
            2 * _gravity * (48 + (18 - 48) * size) * (0.75 + 0.5 * chance(2)),
          );
    // They do not leave by the clock, and a big one takes longer to gather.
    final wait = 0.35 * chance(3);
    final swollen = 0.5 + 0.06 * radius;
    // Drawn out at an even pull, it has this speed when the neck breaks.
    final snap = swollen + 2 * (far - radius * _ready) / speed;
    final start = born + wait / _seconds;
    _Mouth mouth(int at, double seconds) {
      final time = start + seconds / _seconds;
      return _mouthAt(at, (i) => _swayAt(i, time));
    }

    final launch = mouth(from, snap);
    final away = launch.out(far);
    var thrown = launch.up * speed + Offset((chance(4) - 0.5) * 24, 0);

    // Where that takes it: back to the liquid, or past it.
    var touch = double.infinity, sunk = double.infinity;
    int? to;
    if (!drips && _tops.isNotEmpty) {
      final reach = away.dx + thrown.dx * (-2 * thrown.dy / _gravity);
      final (left, right) = _breadth;
      final clear = amplitude + radius;
      if (reach > left - clear && reach < right + clear) {
        final spot = _tops.reduce(
          (a, b) =>
              (_edge[a].$1.dx - reach).abs() <= (_edge[b].$1.dx - reach).abs()
              ? a
              : b,
        );
        // The edge moves while the drop is up, so this closes in on it.
        var air = -2 * thrown.dy / _gravity;
        var down = mouth(spot, snap + air);
        for (var i = 0; i < 3; i++) {
          final drop = down.out(radius).dy - away.dy;
          air =
              (-thrown.dy +
                  math.sqrt(
                    math.max(0, thrown.dy * thrown.dy + 2 * _gravity * drop),
                  )) /
              _gravity;
          down = mouth(spot, snap + air);
        }
        final way = down.out(radius) - away;
        thrown = Offset(way.dx / air, way.dy / air - _gravity * air / 2);
        final met = thrown + Offset(0, _gravity * air);
        final into = -(met.dx * down.up.dx + met.dy * down.up.dy);
        to = spot;
        touch = snap + air;
        // It goes under at the speed it came with, and is slowed to a stop.
        sunk = touch + (math.pi * radius / math.max(1, into)).clamp(0.11, 0.3);
      }
    }

    final fillet = launch.fillet(far, radius, 0);
    final (broke, side) = launch.corner(far, radius, fillet);
    return _known[seed] = _Drop(
      radius: radius,
      wait: wait,
      swollen: swollen,
      snap: snap,
      touch: touch,
      sunk: sunk,
      from: from,
      to: to,
      launch: launch,
      away: away,
      thrown: thrown,
      fillet: fillet,
      broke: broke,
      side: side,
    );
  }

  /// How far along the edge point [i] is from [other], in pixels.
  double _apart(int i, int other) {
    final n = _edge.length, d = (i - other).abs();
    return math.min(d, n - d) * around / n;
  }

  /// What [drop] does to the edge at point [i], [age] seconds into its life: a
  /// shiver where the neck broke, rings where it sank in. A big one does more.
  double _ripple(_Drop drop, double age, int i) {
    var wave = 0.0;
    final since = age - drop.snap;
    if (since > 0 && since < 0.8) {
      final x = _apart(i, drop.from) / (drop.radius * 2);
      if (x < 3) {
        wave -=
            0.5 *
            drop.radius *
            math.exp(-since * 7) *
            math.sin(since * 17) *
            math.exp(-x * x);
      }
    }
    // Not before the drop is all but under: the edge has to lie still for what
    // joins the two to lie on it.
    final under = age - (drop.touch + (drop.sunk - drop.touch) * 0.75);
    if (drop.to case final to? when under > 0 && under < 1) {
      final d = _apart(i, to);
      if (d < 130) {
        final x = d / 46;
        wave +=
            0.75 *
            drop.radius *
            math.min(1, under * 8) *
            math.exp(-under * 3) *
            (1 - under) *
            math.cos(d / 8.5 - under * 20) *
            math.exp(-x * x);
      }
    }
    return wave;
  }

  static const _sun = Offset(-0.55, -0.835);

  /// The drops there are at [time], and how many seconds each has lived.
  List<(_Drop, double)> _dropsAt(double time) {
    final last = scene.cycles;
    final there = <(_Drop, double)>[];
    if (scene.still || _mouths.isEmpty) return there;
    for (var k = 0; k < drops; k++) {
      final age = time - k / drops;
      // None that would be cut short by the clock stopping.
      if (age < 0 || (last != null && age.floor() + k / drops > last - 1)) {
        continue;
      }
      final seed = age.floor() * drops + k;
      // Each from a stretch of its own, so no two get in each other's way.
      final place =
          (k + 0.7 * _EffectPainter.noise(seed * 3 + 1)) / drops +
          age.floor() * 0.37;
      final drop = _dropOf(
        seed,
        _mouths[(place % 1 * _mouths.length).floor()],
        age.floor() + k / drops,
      );
      final lived = age % 1 * _seconds - drop.wait;
      if (lived >= 0) there.add((drop, lived));
    }
    return there;
  }

  /// Where drops hold the edge still about them, and how firmly: each where it
  /// hangs on, and where it is about to come down.
  static List<(_Drop, int, double)> _holds(List<(_Drop, double)> loose) {
    const ramp = _EffectPainter.ramp;
    return [
      for (final (drop, age) in loose) ...[
        if (age < drop.snap + 0.2)
          (
            drop,
            drop.from,
            ramp(age, 0, 0.2) * (1 - ramp(age, drop.snap, drop.snap + 0.2)),
          ),
        if (drop.to case final to?
            when age > drop.touch - 0.3 && age < drop.sunk + 0.15)
          (
            drop,
            to,
            ramp(age, drop.touch - 0.3, drop.touch) *
                (1 - ramp(age, drop.sunk - 0.05, drop.sunk + 0.15)),
          ),
      ],
    ];
  }

  /// How far the edge stands out at point [i] with no drop about.
  double _swayAt(int i, double time) {
    final t = time * 2 * math.pi, a = i / _edge.length * 2 * math.pi;
    final sway =
        (math.sin(2 * a + t) +
            math.sin(3 * a - 2 * t + 1) +
            0.5 * math.sin(5 * a + t + 2)) /
        2.5;
    final woken = scene.still ? 1.0 : math.min(1.0, time * 4);
    return 7 + amplitude * (0.5 + 0.5 * sway) * woken;
  }

  /// How far it stands out with the [loose] ones about.
  double _heightAt(
    int i,
    List<(_Drop, double)> loose,
    List<(_Drop, int, double)> holds,
  ) {
    var off = _swayAt(i, scene.time);
    for (final (drop, age) in loose) {
      var wave = _ripple(drop, age, i);
      if (wave == 0) continue;
      // What one drop stirs up does not shake another that is holding on.
      for (final (other, at, firmly) in holds) {
        if (other == drop) continue;
        final x = math.max(0, _apart(i, at) - 16) / 24;
        if (x < 3) wave *= 1 - firmly * math.exp(-x * x);
      }
      off += wave;
    }
    return math.max(3, off);
  }

  /// The mouth at point [from], as the edge lies with these [heights].
  _Mouth _mouthAt(int from, double Function(int i) heights) {
    final n = _edge.length;
    Offset at(int i) {
      final (p, out) = _edge[i % n];
      return p + out * (heights(i % n) - _out);
    }

    final reach = math.max(1, (14 * n / around).round());
    final foot = at(from), a = at(from - reach + n), b = at(from + reach);
    var up = Offset(a.dy - b.dy, b.dx - a.dx);
    final (_, out) = _edge[from];
    if (up.dx * out.dx + up.dy * out.dy < 0) up = -up;
    up = up / math.max(1e-6, up.distance);
    // How round the edge is there, which is what a meniscus leans on.
    final chord = (b - a).distance / 2;
    final rise = foot - (a + b) / 2;
    final sag = up.dx * rise.dx + up.dy * rise.dy;
    final bend = sag < 0.15
        ? 600.0
        : ((chord * chord + sag * sag) / (2 * sag)).clamp(16.0, 600.0);
    return _Mouth(foot, up, bend);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final n = _edge.length;
    if (n == 0) return;
    final loose = _dropsAt(scene.time);
    final holds = _holds(loose);
    final heights = [for (var i = 0; i < n; i++) _heightAt(i, loose, holds)];
    Offset at(int i, double inset) {
      final (p, out) = _edge[i];
      return p + out * (heights[i] - _out - inset);
    }

    final body = _EffectPainter.smooth([for (var i = 0; i < n; i++) at(i, 0)]);
    final shapes = <Path>[];
    final beads = <(Offset, double)>[];
    final crumbs = Path();
    for (final (drop, age) in loose) {
      if (age < drop.snap || (age >= drop.touch && age < drop.sunk)) {
        final at = age < drop.snap ? drop.from : drop.to!;
        _cling(_mouthAt(at, (i) => heights[i]), drop, age, shapes, beads);
      } else if (age < drop.touch) {
        // In the air it has nothing to do with the edge, however that moves.
        final stump = _mouthAt(drop.from, (i) => heights[i]);
        _fly(stump, drop, age, shapes, beads, crumbs);
      }
    }

    final bounds = (Offset.zero & size).inflate(amplitude + 20);
    final deep = Color.lerp(scene.color, const Color(0xFF000000), 0.28)!;
    final bright = Color.lerp(scene.color, _EffectPainter._white, 0.32)!;
    final fill = Paint()
      ..shader = ui.Gradient.linear(
        bounds.topLeft,
        bounds.bottomRight,
        [bright, scene.color, deep],
        const [0, 0.45, 1],
      );
    canvas
      ..save()
      ..clipPath(outside)
      // The shade it casts, without the cost of a blur.
      ..translate(0, 3);
    final shade = Paint()..color = const Color(0x24000000);
    // One path, so that where two overlap the shade is no darker.
    final cast = Path()..addPath(body, Offset.zero);
    for (final shape in shapes) {
      cast.addPath(shape, Offset.zero);
    }
    canvas.drawPath(cast, shade);
    canvas.translate(0, -3);
    canvas.drawPath(body, fill);

    // Light lies along the side that faces it, thickest where it faces it
    // squarely, and a little comes through to the far side.
    canvas
      ..drawPath(
        _gleam(at, heights, _sun, 3.6, 1.5),
        Paint()..color = const Color(0xD9FFFFFF),
      )
      ..drawPath(
        _gleam(at, heights, -_sun, 2.6, 0.9),
        Paint()..color = _EffectPainter.fade(light, 0.6),
      );
    for (final shape in shapes) {
      canvas.drawPath(shape, fill);
    }
    canvas.drawPath(crumbs, fill);
    for (final (c, radius) in beads) {
      if (radius < 2.5) continue;
      canvas
        ..drawCircle(
          c + _sun * (radius * 0.45),
          radius * 0.26,
          Paint()..color = const Color(0xE6FFFFFF),
        )
        ..drawArc(
          Rect.fromCircle(center: c, radius: radius * 0.7),
          0.3,
          1.3,
          false,
          stroke(radius * 0.16, 1)..color = _EffectPainter.fade(light, 0.7),
        );
    }
    canvas.restore();
  }

  /// How far out the middle of a drop is when its neck breaks, in radii.
  static const _far = 3.3;

  /// How far out it is when it has swollen and is about to be drawn away.
  static const _ready = 0.9;

  /// Adds a drop that hangs on to the edge — on its way out or going under —
  /// to [shapes], and its highlight to [beads].
  void _cling(
    _Mouth mouth,
    _Drop drop,
    double age,
    List<Path> shapes,
    List<(Offset, double)> beads,
  ) {
    final radius = drop.radius;
    if (age < drop.snap) {
      final loose = radius * 1.5;
      final double height, fillet;
      if (age < drop.swollen) {
        // It swells out of the edge, which slopes up to it on all sides.
        final t = _EffectPainter.ramp(age, 0, drop.swollen);
        height = radius * (-1 + (1 + _ready) * t);
        fillet = loose;
      } else {
        // And is drawn away, faster and faster, as the neck gives.
        final t = (age - drop.swollen) / (drop.snap - drop.swollen);
        height = radius * (_ready + (_far - _ready) * t * t);
        fillet = mouth.fillet(
          height,
          radius,
          mouth.neck(radius * _ready, radius, loose) *
              math.pow(1 - t, 0.66).toDouble(),
        );
      }
      if (mouth.join(height, radius, fillet) case final path?) {
        shapes.add(path);
        beads.add((
          mouth.out(height),
          radius * _EffectPainter.ramp(height / radius, -0.2, 0.9),
        ));
      }
      return;
    }

    // It touches, the bridge flies open, and it goes under.
    final t = (age - drop.touch) / (drop.sunk - drop.touch);
    // At the speed it came in with, so that it does not stop on the surface.
    final height = radius * (1 - 2 * Curves.easeOutSine.transform(t));
    final fillet = 0.4 + radius * 1.5 * math.pow(t, 0.6);
    if (mouth.join(height, radius, fillet) case final path?) {
      shapes.add(path);
      beads.add((
        mouth.out(height),
        radius * _EffectPainter.ramp(height / radius, -0.5, 0.6),
      ));
    }
  }

  /// Adds a drop in the air to [shapes], its highlight to [beads] and what its
  /// neck leaves to [crumbs]. Only the stump of the neck is the edge's, and
  /// stands on [mouth].
  void _fly(
    _Mouth mouth,
    _Drop drop,
    double age,
    List<Path> shapes,
    List<(Offset, double)> beads,
    Path crumbs,
  ) {
    final _Drop(:radius, :launch, :fillet, :broke, :side) = drop;
    final far = radius * _far;
    final since = age - drop.snap;
    final floor = scene.screen.height - scene.spotlight.rect.top + radius;
    final c = _thrown(drop.away, drop.thrown, since);
    if (c.dy > floor) return;
    final up = launch.up, along = launch.along;
    // The tail it tore off with is pulled in, and it rings like a bell.
    final tail = math.exp(-since * 14);
    // A small drop rings faster than a big one, and is sooner round.
    final tight = math.pow(6 / radius, 1.5).toDouble();
    final wobble =
        0.2 *
        math.exp(-since * 3 * tight) *
        math.sin(since * 24 * tight) *
        (1 - tail);
    final turn = Matrix4.translationValues(c.dx, c.dy, 0)
      ..rotateZ(up.direction)
      ..scaleByDouble(radius * (1 + wobble), radius * (1 - wobble), 1, 1);
    shapes.add(_disc.transform(turn.storage));
    beads.add((c, radius));

    if (tail > 0.04) {
      // The same two curves the neck had, each drawn back to its own side.
      final touch = radius / (radius + fillet);
      final sin = side * touch / radius;
      final cos = math.sqrt(math.max(0, 1 - sin * sin));
      final down = -up;
      final tip = c + down * (radius + (far - broke - radius) * tail);
      final root =
          c +
          down *
              math.min(
                radius / math.max(0.3, cos),
                radius + (far - broke - radius) * tail,
              );
      final left = c + (down * cos - along * sin) * radius;
      final right = c + (down * cos + along * sin) * radius;
      shapes
        ..add(
          Path()
            // The way round the drop itself goes, or their shade cancels out.
            ..moveTo(right.dx, right.dy)
            ..quadraticBezierTo(root.dx, root.dy, tip.dx, tip.dy)
            ..quadraticBezierTo(root.dx, root.dy, left.dx, left.dy)
            ..lineTo(c.dx, c.dy)
            ..close(),
        )
        ..add(
          mouth.spike(broke * tail, side * mouth.bend / (mouth.bend + fillet)),
        );
    }
    // A neck that breaks leaves a bead of its own, with less of a push.
    final bead = _thrown(launch.out(broke), drop.thrown * 0.35, since);
    final over = bead - mouth.foot;
    if (bead.dy < floor && over.dx * mouth.up.dx + over.dy * mouth.up.dy > 0) {
      crumbs.addOval(Rect.fromCircle(center: bead, radius: radius * 0.2));
    }
  }

  static final Path _disc = Path()
    ..addOval(Rect.fromCircle(center: Offset.zero, radius: 1));

  /// Slivers just inside the edge, wherever it faces [towards].
  Path _gleam(
    Offset Function(int i, double inset) at,
    List<double> heights,
    Offset towards,
    double inset,
    double thick,
  ) {
    final n = _edge.length;
    final path = Path();
    final outer = <Offset>[], inner = <Offset>[];
    void close() {
      if (outer.length > 2) {
        path.addPolygon([...outer, ...inner.reversed], true);
      }
      outer.clear();
      inner.clear();
    }

    // Twice round at most, from a point in the dark, so no sliver is cut in
    // two where the ring begins.
    var start = 0;
    final facing = [
      for (var i = 0; i < n; i++)
        () {
          // How the liquid itself faces, not the target beneath it.
          final run = at((i + 1) % n, 0) - at((i - 1 + n) % n, 0);
          var out = Offset(-run.dy, run.dx);
          final (_, way) = _edge[i];
          if (out.dx * way.dx + out.dy * way.dy < 0) out = -out;
          final d = out.distance;
          final dot = d == 0
              ? 0.0
              : (out.dx * towards.dx + out.dy * towards.dy) / d;
          if (dot < 0.5) start = i;
          return dot;
        }(),
    ];
    for (var k = 0; k <= n; k++) {
      final i = (start + k) % n;
      final lit = (facing[i] - 0.62) / 0.38;
      if (lit <= 0) {
        close();
        continue;
      }
      final half = thick * math.sqrt(lit);
      outer.add(at(i, inset - half));
      inner.add(at(i, inset + half));
    }
    close();
    return path;
  }
}

/// All there is to know of a drop, in seconds from when it begins to swell and
/// in pixels.
class _Drop {
  const _Drop({
    required this.radius,
    required this.wait,
    required this.swollen,
    required this.snap,
    required this.touch,
    required this.sunk,
    required this.from,
    required this.to,
    required this.launch,
    required this.away,
    required this.thrown,
    required this.fillet,
    required this.broke,
    required this.side,
  });

  final double radius;

  /// How long after its turn it begins.
  final double wait;

  /// When it has swollen out of the edge, when its neck breaks, when it touches
  /// the edge again and when it is under. The last two never come for one that
  /// falls past.
  final double swollen, snap, touch, sunk;

  /// The points of the edge it leaves by and comes down at.
  final int from;
  final int? to;

  /// The edge as it was when the neck broke, where the drop was then, and how
  /// fast it was going.
  final _Mouth launch;
  final Offset away, thrown;

  /// The neck at that moment: the arc that made it, and how high and how far
  /// aside that stood.
  final double fillet, broke, side;
}

/// The spot on a liquid's edge a drop leaves by.
///
/// Where a drop hangs on to the edge the two are joined by a meniscus: on
/// either side an arc that bends the other way and runs smoothly into both.
/// The edge is taken for a circle there, so it is an arc between two circles.
class _Mouth {
  _Mouth(this.foot, this.up, this.bend) : along = Offset(-up.dy, up.dx);

  /// The edge itself, and the way out of it.
  final Offset foot;
  final Offset up;

  /// The same way as the edge runs.
  final Offset along;

  /// The radius of the edge.
  final double bend;

  /// A point [height] above the edge, and [side] along.
  Offset out(double height, [double side = 0]) =>
      foot + up * height + along * side;

  /// The middle of the arc of radius [fillet] that touches both the edge and a
  /// drop: how high it is, and how far to the side.
  (double, double) corner(double height, double radius, double fillet) {
    final d = bend + height;
    final p = bend + fillet, q = radius + fillet;
    final y = (p * p - q * q + d * d) / (2 * d);
    return (y - bend, math.sqrt(math.max(0, p * p - y * y)));
  }

  /// Half the width of the neck such an arc leaves.
  double neck(double height, double radius, double fillet) =>
      corner(height, radius, fillet).$2 - fillet;

  /// The arc that leaves a neck of half the width [wanted].
  ///
  /// Two arcs do: a neck widens with the arc up to a point and narrows again
  /// past it, as the arc flattens into a fin. Liquid takes the tighter one.
  double fillet(double height, double radius, double wanted) {
    var low = 0.05, high = 60.0;
    for (var i = 0; i < 20; i++) {
      final a = low + (high - low) / 3, b = high - (high - low) / 3;
      neck(height, radius, a) < neck(height, radius, b) ? low = a : high = b;
    }
    low = 0.05;
    for (var i = 0; i < 18; i++) {
      final mid = (low + high) / 2;
      neck(height, radius, mid) < wanted ? low = mid : high = mid;
    }
    return high;
  }

  /// A drop and what joins it to the edge, as one outline; null when it is
  /// wholly under.
  Path? join(double height, double radius, double fillet) {
    if (height <= -radius * 0.98) return null;
    final (y, x) = corner(height, radius, fillet);
    if (x <= 0) return null;
    // Where the arcs leave the edge, and where they run into the drop.
    final k = bend / (bend + fillet);
    final low = (bend + y) * k - bend, wide = x * k;
    final m = radius / (radius + fillet);
    final high = height + (y - height) * m, narrow = x * m;
    final a = out(low, -wide), b = out(high, -narrow);
    final c = out(high, narrow), d = out(low, wide);
    // Turned by the way the edge runs, which decides what is clockwise.
    final arc = Radius.circular(fillet), round = Radius.circular(radius);
    final under = out(math.min(low, 0) - 2.5);
    return Path()
      ..moveTo(a.dx, a.dy)
      ..arcToPoint(b, radius: arc, clockwise: false)
      ..arcToPoint(c, radius: round, largeArc: high < height)
      ..arcToPoint(d, radius: arc, clockwise: false)
      ..lineTo(under.dx, under.dy)
      ..close();
  }

  /// What is left of a neck on the edge's side, [height] tall and [wide] to
  /// either side.
  Path spike(double height, double wide) {
    final dip = math.sqrt(math.max(0, bend * bend - wide * wide)) - bend;
    final a = out(dip, -wide), b = out(dip, wide), tip = out(height);
    final root = out(math.min(height, 0.6)), under = out(dip - 2.5);
    return Path()
      ..moveTo(a.dx, a.dy)
      ..quadraticBezierTo(root.dx, root.dy, tip.dx, tip.dy)
      ..quadraticBezierTo(root.dx, root.dy, b.dx, b.dy)
      ..lineTo(under.dx, under.dy)
      ..close();
  }
}

class _PortalPainter extends _EffectPainter {
  _PortalPainter(super.scene, this.count, this.spread);

  final int count;
  final double spread;

  @override
  List<Object?> get look => [count, spread];

  static const _round = 180;

  late final Path _hole = scene.outline();
  late final List<(Offset, Offset)> _edge = ring(3, _round);

  /// Where a particle that set off at [from] is, [life] of the way in.
  Offset _at(double from, double far, double life) {
    final turns = (from + 0.55 * life * life) % 1 * _round;
    final i = turns.floor() % _round;
    final (p, a) = _edge[i];
    final (q, b) = _edge[(i + 1) % _round];
    final t = turns - turns.floor();
    return Offset.lerp(p, q, t)! +
        Offset.lerp(a, b, t)! * (far * math.pow(1 - life, 1.4));
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (_edge.isEmpty) return;
    // Sorted by how bright they are, so each shade is one call.
    final shades = [for (var i = 0; i < 5; i++) <Offset>[]];
    for (var i = 0; i < count; i++) {
      final life = (scene.time + _EffectPainter.noise(i + 9)) % 1;
      final from = _EffectPainter.noise(i + 70);
      final far = spread * (0.55 + 0.45 * _EffectPainter.noise(i + 140));
      final tail = math.max(0.0, life - 0.05);
      shades[(life * 5).floor().clamp(0, 4)]
        ..add(_at(from, far, tail))
        ..add(_at(from, far, life));
    }
    for (var i = 0; i < 5; i++) {
      final paint = stroke(1.4 + 0.35 * i, (i + 1) / 5 * arriving);
      if (i.isOdd) {
        paint.color = _EffectPainter.fade(light, (i + 1) / 5 * arriving);
      }
      canvas.drawPoints(PointMode.lines, shades[i], paint);
    }
    final breath = 0.5 + 0.5 * math.sin(scene.time * 4 * math.pi);
    canvas
      ..drawPath(_hole, stroke(9 + 4 * breath, 0.22 * arriving))
      ..drawPath(_hole, stroke(3, arriving));
  }
}

class _FirefliesPainter extends _EffectPainter {
  _FirefliesPainter(super.scene, this.count, this.radius);

  final int count;
  final double radius;

  @override
  List<Object?> get look => [count, radius];

  late final List<(Offset, Offset)> _perches = ring(3, count);

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < _perches.length; i++) {
      final (perch, out) = _perches[i];
      final late = _EffectPainter.noise(i + 5);
      final flown = scene.still
          ? 1.0
          : _EffectPainter.ramp(scene.time, late * 0.2, 0.45 + late * 0.4);
      final far = 90 + 110 * _EffectPainter.noise(i + 50);
      final from =
          perch +
          Offset.fromDirection(
            out.direction + (_EffectPainter.noise(i + 90) - 0.5) * 1.6,
            far,
          );
      // Never straight there: a wander that dies away as it lands.
      final sway = (1 - flown) * 26;
      final p =
          Offset.lerp(from, perch, flown)! +
          Offset(
            math.sin(flown * 9 + i * 2) * sway,
            math.cos(flown * 7 + i) * sway,
          );
      // Whole beats to a cycle, each in its own time.
      final beat =
          0.5 +
          0.5 *
              math.sin(
                (scene.time * (2 + i % 2) + _EffectPainter.noise(i + 20)) *
                    2 *
                    math.pi,
              );
      final glow = (0.35 + 0.65 * beat) * arriving;
      // Three discs rather than a blur, which costs a pass of its own.
      canvas
        ..drawCircle(p, radius * 4.2, _light(0.13 * glow))
        ..drawCircle(p, radius * 2.3, _light(0.32 * glow))
        ..drawCircle(p, radius, _light(0.4 * arriving + 0.6 * glow))
        ..drawCircle(
          p,
          radius * 0.45,
          Paint()..color = _EffectPainter.fade(_EffectPainter._white, glow),
        );
    }
  }

  Paint _light(double alpha) =>
      Paint()..color = _EffectPainter.fade(scene.color, alpha);
}

class _ComicPainter extends _EffectPainter {
  _ComicPainter(super.scene, this.word, this.family, this.fallback);

  final String? word;
  final String? family;
  final List<String>? fallback;

  @override
  List<Object?> get look => [word, family, fallback];

  Path _burst(double valley, double peak) {
    final n = (around / 15).round().clamp(13, 70);
    final edge = ring(0, n * 2);
    final path = Path();
    for (var i = 0; i < edge.length; i++) {
      // From the middle out where there is a corner to turn, so the spikes
      // fan instead of crowding.
      final (p, out) = edge[i];
      final d = p - centre;
      final way = out + d / math.max(1, d.distance) * 0.6;
      final reach = i.isEven
          ? valley
          : peak * (0.7 + 0.5 * _EffectPainter.noise(i + 3));
      final q = p + way / way.distance * reach;
      i == 0 ? path.moveTo(q.dx, q.dy) : path.lineTo(q.dx, q.dy);
    }
    return path..close();
  }

  late final Path _outer = _burst(9, 32);
  late final Path _inner = _burst(4, 16);

  @override
  void paint(Canvas canvas, Size size) {
    final time = scene.still ? 1.0 : scene.time.clamp(0.0, 1.0);
    final pop = Curves.elasticOut.transform(time);
    canvas
      ..save()
      ..clipPath(outside)
      ..translate(centre.dx, centre.dy)
      ..scale(pop)
      ..translate(-centre.dx, -centre.dy)
      ..drawPath(_outer, stroke(5, 1)..color = _EffectPainter._white)
      ..drawPath(_outer, Paint()..color = scene.color)
      ..drawPath(_inner, Paint()..color = light)
      ..restore();
    final said = word;
    if (said != null && said.isNotEmpty && time > 0.15) {
      _shout(
        canvas,
        size,
        said,
        Curves.elasticOut.transform((time - 0.15) / 0.85),
      );
    }
  }

  void _shout(Canvas canvas, Size size, String said, double pop) {
    TextPainter lettering(Paint paint) => TextPainter(
      text: TextSpan(
        text: said,
        style: TextStyle(
          fontFamily: family,
          fontFamilyFallback: fallback,
          fontSize: 30,
          fontWeight: FontWeight.w900,
          fontStyle: FontStyle.italic,
          letterSpacing: 1,
          foreground: paint,
        ),
      ),
      textDirection: scene.textDirection ?? TextDirection.ltr,
    )..layout();
    final edge = lettering(stroke(7, 1)..color = _EffectPainter._white);
    final ink = lettering(Paint()..color = scene.color);
    final box = ink.size;
    final rect = scene.spotlight.rect;
    final up = switch (scene.spotlight.panelSide) {
      AxisDirection.up => false,
      AxisDirection.down => true,
      _ => rect.top > scene.screen.height - rect.bottom,
    };
    // Kept on the screen, however near its side the target is.
    final half = box.width / 2 + 12;
    final x = half * 2 > scene.screen.width
        ? scene.screen.width / 2
        : rect.center.dx.clamp(half, scene.screen.width - half);
    final at = Offset(
      x - rect.left,
      up ? -38 - box.height / 2 : size.height + 38 + box.height / 2,
    );
    final corner = Offset(-box.width / 2, -box.height / 2);
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..rotate(-0.12)
      ..scale(pop);
    edge.paint(canvas, corner);
    ink.paint(canvas, corner);
    canvas.restore();
    edge.dispose();
    ink.dispose();
  }
}

class _SnowPainter extends _EffectPainter {
  _SnowPainter(super.scene, this.count, this.depth);

  final int count;
  final double depth;

  @override
  List<Object?> get look => [count, depth];

  /// The stretch of the edge that faces up, which is where snow lies.
  late final List<(Offset, Offset)> _ledge = [
    for (final at in ring(0, (around / 4).round().clamp(40, 300)))
      if (at.$2.dy < -0.25) at,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final settled = scene.still
        ? 1.0
        : Curves.easeOut.transform(math.min(1, scene.time));
    canvas
      ..save()
      ..clipPath(outside);

    final wide = size.width + 200, tall = size.height + 250;
    final near = [<Offset>[], <Offset>[], <Offset>[]];
    for (var i = 0; i < count; i++) {
      final fall = (scene.time * (1 + i % 2) + _EffectPainter.noise(i)) % 1;
      final drift =
          math.sin((fall * 2 + _EffectPainter.noise(i + 33)) * 2 * math.pi) * 9;
      near[i % 3].add(
        Offset(
          centre.dx + (_EffectPainter.noise(i + 66) - 0.5) * wide + drift,
          centre.dy - tall * 0.62 + fall * tall,
        ),
      );
    }
    for (var i = 0; i < 3; i++) {
      canvas.drawPoints(
        PointMode.points,
        near[i],
        stroke(2.4 + 1.5 * i, (0.55 + 0.2 * i) * arriving),
      );
    }

    if (_ledge.length > 2 && settled > 0) {
      final cap = Path()..moveTo(_ledge.first.$1.dx, _ledge.first.$1.dy);
      for (var i = 0; i < _ledge.length; i++) {
        final (p, out) = _ledge[i];
        // Deepest where it lies flat, nothing where it would slide off.
        final flat = ((-out.dy - 0.25) / 0.75).clamp(0.0, 1.0);
        final ends = math.sin(i / (_ledge.length - 1) * math.pi);
        final heap =
            math.min(flat, math.min(1, ends * 4)) *
            (0.8 + 0.2 * math.sin(i * 0.55) + 0.12 * math.sin(i * 1.3));
        cap.lineTo(p.dx, p.dy - depth * settled * heap);
      }
      for (final (p, _) in _ledge.reversed) {
        cap.lineTo(p.dx, p.dy + 1);
      }
      cap.close();
      canvas
        ..drawPath(cap, Paint()..color = scene.color)
        ..drawPath(cap, stroke(2, 1));
    }
    canvas.restore();
  }
}

class _PixelPainter extends _EffectPainter {
  _PixelPainter(super.scene, this.side);

  final double side;

  @override
  List<Object?> get look => [side];

  /// The squares of the grid the outline is made of: where, whether of the
  /// lighter shade, and a number of its own.
  late final List<(Offset, bool, double)> _cells = () {
    final hole = scene.outline(side * 0.4);
    final line = scene.outline(side * 1.6);
    final crumbs = scene.outline(side * 3);
    final cells = <(Offset, bool, double)>[];
    final area = (Offset.zero & scene.spotlight.rect.size).inflate(side * 4);
    final across = (area.width / 2 / side).ceil();
    final down = (area.height / 2 / side).ceil();
    for (var y = -down; y <= down; y++) {
      for (var x = -across; x <= across; x++) {
        final p = centre + Offset(x * side, y * side);
        if (!crumbs.contains(p) || hole.contains(p)) continue;
        final n = _EffectPainter.noise(x * 7.3 + y * 131.7);
        if (line.contains(p)) {
          cells.add((p, n > 0.72, n));
        } else if (n > 0.68) {
          cells.add((p, true, n));
        }
      }
    }
    return cells;
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final time = scene.still ? 1.0 : scene.time.clamp(0.0, 1.0);
    final dark = <Offset>[], pale = <Offset>[];
    for (final (p, lighter, n) in _cells) {
      final own = _EffectPainter.noise(n * 97);
      // In steps, and from square to square: nothing glides in an old game.
      final come =
          (((time - own * 0.55) / 0.45).clamp(0.0, 1.0) * 7).floor() / 7;
      if (come <= 0) continue;
      final d = p - centre;
      final away = d / math.max(1, d.distance) * ((1 - come) * (50 + 70 * n));
      (lighter ? pale : dark).add(
        p +
            Offset(
              (away.dx / side).roundToDouble() * side,
              (away.dy / side).roundToDouble() * side,
            ),
      );
    }
    Paint square(Color c) => Paint()
      ..color = c
      ..strokeWidth = side - 0.75
      ..strokeCap = StrokeCap.square;
    canvas
      ..drawPoints(PointMode.points, dark, square(scene.color))
      ..drawPoints(PointMode.points, pale, square(light));
  }
}

class _CatPainter extends _EffectPainter {
  _CatPainter(super.scene, this.width);

  final double width;

  @override
  List<Object?> get look => [width];

  /// Which way is up for the cat: away from the panel, and from the top where
  /// there is a choice.
  late final AxisDirection _side = switch (scene.spotlight.panelSide) {
    AxisDirection.up => AxisDirection.down,
    AxisDirection.left => AxisDirection.right,
    AxisDirection.right => AxisDirection.left,
    _ => AxisDirection.up,
  };

  late final Offset _up = switch (_side) {
    AxisDirection.up => const Offset(0, -1),
    AxisDirection.down => const Offset(0, 1),
    AxisDirection.left => const Offset(-1, 0),
    AxisDirection.right => const Offset(1, 0),
  };

  /// How high the edge is [x] to the side of the middle, above its centre.
  double _height(double x) =>
      edgeFrom(centre + Offset(-_up.dy, _up.dx) * x, _up);

  late final double _top = _height(0);

  /// The paws sit closer together on a small target, and as low as its edge
  /// is there.
  late final double _apart = math.min(
    15 * width / 46,
    scene.spotlight.rect.shortestSide * 0.3,
  );
  late final double _left = _top - _height(-_apart);
  late final double _right = _top - _height(_apart);

  static final Path _ears = Path()
    ..moveTo(-22, -14)
    ..quadraticBezierTo(-24, -32, -19, -40)
    ..quadraticBezierTo(-10, -36, -5, -27)
    ..close()
    ..moveTo(22, -14)
    ..quadraticBezierTo(24, -32, 19, -40)
    ..quadraticBezierTo(10, -36, 5, -27)
    ..close();

  static final Path _inEars = Path()
    ..moveTo(-18.5, -25)
    ..quadraticBezierTo(-19.5, -32, -17.5, -35)
    ..quadraticBezierTo(-13, -33, -10.5, -28)
    ..close()
    ..moveTo(18.5, -25)
    ..quadraticBezierTo(19.5, -32, 17.5, -35)
    ..quadraticBezierTo(13, -33, 10.5, -28)
    ..close();

  static final Path _stripes = Path()
    ..moveTo(0, -30)
    ..lineTo(0, -24)
    ..moveTo(-5, -29)
    ..lineTo(-4, -25)
    ..moveTo(5, -29)
    ..lineTo(4, -25);

  static final Path _whiskers = Path()
    ..moveTo(-13, -8)
    ..lineTo(-26, -11)
    ..moveTo(-13, -5.5)
    ..lineTo(-26, -5)
    ..moveTo(13, -8)
    ..lineTo(26, -11)
    ..moveTo(13, -5.5)
    ..lineTo(26, -5);

  static const _dark = Color(0xFF2B2B33);

  @override
  void paint(Canvas canvas, Size size) {
    final rest = scene.settling;
    final t = scene.still ? 0.0 : scene.time % 1;
    final up = math.max(
      Curves.easeOutBack.transform((t / 0.14).clamp(0.0, 1.0)) *
          (1 - _EffectPainter.ramp(t, 0.9, 1)),
      rest,
    );
    if (up <= 0) return;
    final s = width / 46;
    final awake = 1 - rest;
    final gaze =
        (_EffectPainter.ramp(t, 0.2, 0.26) -
            2 * _EffectPainter.ramp(t, 0.34, 0.4) +
            _EffectPainter.ramp(t, 0.48, 0.54)) *
        awake;
    final blink =
        math.max(
          math.sin(((t - 0.3) / 0.05).clamp(0.0, 1.0) * math.pi),
          math.sin(((t - 0.85) / 0.05).clamp(0.0, 1.0) * math.pi),
        ) *
        awake;
    // Two pats, with the paw well clear of the edge in between.
    final lift =
        (math.sin(((t - 0.56) / 0.12).clamp(0.0, 1.0) * math.pi) +
            math.sin(((t - 0.68) / 0.12).clamp(0.0, 1.0) * math.pi)) *
        awake;

    final fur = Paint()..color = scene.color;
    final shade = Color.lerp(scene.color, _dark, 0.35)!;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.6
      ..color = shade;
    final pale = Paint()
      ..color = Color.lerp(scene.color, _EffectPainter._white, 0.75)!;
    final black = Paint()..color = _dark;
    final pink = Paint()..color = const Color(0xFFFF8FA3);

    final foot = centre + _up * _top;
    canvas
      ..save()
      // The head is behind the target, the paws in front.
      ..clipPath(outside)
      ..translate(foot.dx, foot.dy)
      ..rotate(_up.direction + math.pi / 2)
      ..scale(s)
      ..translate(gaze * 1.2, 44 * (1 - up))
      ..drawPath(_ears, fur)
      ..drawPath(_ears, stroke(3, 1))
      ..drawPath(_inEars, pink)
      ..drawOval(const Rect.fromLTRB(-23, -31, 23, 8), fur)
      ..drawPath(_stripes, line)
      ..drawOval(const Rect.fromLTRB(-10, -11, 10, 4), pale);
    for (final x in const [-10.0, 10.0]) {
      final eye = Rect.fromCenter(
        center: Offset(x, -16),
        width: 10,
        height: math.max(1.2, 11 * (1 - blink)),
      );
      canvas.drawOval(
        eye,
        blink > 0.8 ? black : (Paint()..color = _EffectPainter._white),
      );
      if (blink <= 0.8) {
        canvas
          ..drawOval(
            Rect.fromCenter(
              center: Offset(x + gaze * 2, -15.5),
              width: 5.5,
              height: 8.5 * (1 - blink),
            ),
            black,
          )
          ..drawCircle(
            Offset(x + gaze * 2 + 1, -17.5),
            1.2,
            Paint()..color = _EffectPainter._white,
          );
      }
    }
    canvas
      ..drawOval(const Rect.fromLTRB(-2.6, -10.5, 2.6, -7), pink)
      ..drawPath(_whiskers, line..strokeWidth = 1)
      ..restore()
      ..save()
      ..translate(foot.dx, foot.dy)
      ..rotate(_up.direction + math.pi / 2);
    // They come up a moment after the ears do.
    final grip = math.max(
      _EffectPainter.ramp(t, 0.08, 0.16) *
          (1 - _EffectPainter.ramp(t, 0.86, 0.92)),
      rest,
    );
    if (grip > 0) {
      for (final (x, drop, raised) in [
        (-_apart, _left, 0.0),
        (_apart, _right, lift),
      ]) {
        canvas
          ..save()
          ..translate(x, drop - raised * 11 * s)
          ..scale(s * grip);
        final paw = RRect.fromLTRBR(-7, -7, 7, 8, const Radius.circular(7));
        canvas
          ..drawRRect(paw, fur)
          ..drawRRect(paw, line..strokeWidth = 1.4)
          ..drawLine(const Offset(-2.4, 3.5), const Offset(-2.4, 7), line)
          ..drawLine(const Offset(2.4, 3.5), const Offset(2.4, 7), line)
          ..restore();
      }
    }
    canvas.restore();
  }
}

class _CountdownPainter extends _EffectPainter {
  _CountdownPainter(super.scene, this.width);

  final double width;

  @override
  List<Object?> get look => [width];

  late final Path _ring = scene.outline(width / 2 + 2);
  late final PathMetric? _metric = _ring.computeMetrics().firstOrNull;
  late final double _start = pole(_metric!, top: true);

  @override
  void paint(Canvas canvas, Size size) {
    final metric = _metric;
    final left = 1 - scene.time.clamp(0.0, 1.0);
    if (metric == null || left == 1) {
      canvas.drawPath(_ring, stroke(width, 1));
      return;
    }
    canvas.drawPath(
      _ring,
      stroke(width, 1)
        ..color = _EffectPainter.fade(_EffectPainter._white, 0.35),
    );
    if (left == 0) return;
    // It runs out clockwise, from the top, towards its own end there.
    final total = metric.length;
    final from = _start + total * (1 - left), to = _start + total;
    final Path rest;
    if (from >= total) {
      rest = metric.extractPath(from - total, to - total);
    } else {
      rest = metric.extractPath(from, total)
        ..addPath(metric.extractPath(0, to - total), Offset.zero);
    }
    canvas.drawPath(rest, stroke(width, 1));
    final head = metric.getTangentForOffset(from % total)?.position;
    if (head != null) {
      canvas
        ..drawCircle(head, width * 1.3, Paint()..color = scene.color)
        ..drawCircle(head, width * 0.6, Paint()..color = _EffectPainter._white);
    }
  }
}

class _NewYearPainter extends _EffectPainter {
  _NewYearPainter(super.scene, this.colors, this.hat, this.fireworks);

  final List<Color>? colors;
  final bool hat;
  final int fireworks;

  @override
  List<Object?> get look => [colors, hat, fireworks];

  static const _festive = [
    Color(0xFFFF4D4F),
    Color(0xFFFFC53D),
    Color(0xFF52C41A),
    Color(0xFF40A9FF),
  ];

  late final List<Color> _palette = (colors?.isEmpty ?? true)
      ? _festive
      : colors!;

  /// Where the bulbs hang, as many as keeps the colours in turn all the way
  /// round.
  late final List<(Offset, Offset)> _bulbs = () {
    final c = _palette.length;
    final n = (around / 19 / c).round().clamp(1, 60) * c;
    return ring(3, n < 6 ? n * 2 : n);
  }();

  late final Path _wire = () {
    final path = Path();
    for (var i = 0; i < _bulbs.length; i++) {
      final (p, a) = _bulbs[i];
      final (q, b) = _bulbs[(i + 1) % _bulbs.length];
      if (i == 0) path.moveTo(p.dx, p.dy);
      final slack = (p + q) / 2 + (a + b) * 3.5;
      path.quadraticBezierTo(slack.dx, slack.dy, q.dx, q.dy);
    }
    return path;
  }();

  /// A bulb hanging from the origin towards the right.
  static final Path _glass = Path()
    ..moveTo(3, -2.2)
    ..cubicTo(6, -5, 12, -3.4, 13, 0)
    ..cubicTo(12, 3.4, 6, 5, 3, 2.2)
    ..close();

  static final Path _cone = Path()
    ..moveTo(-16, -3)
    ..cubicTo(-14, -22, -6, -34, 6, -36)
    ..cubicTo(17, -37, 25, -28, 27, -16)
    ..cubicTo(21, -22, 15, -22, 14, -17)
    ..cubicTo(14, -12, 16, -8, 16, -3)
    ..close();

  static final Path _folds = Path()
    ..moveTo(13, -17)
    ..quadraticBezierTo(8, -24, 1, -25)
    ..moveTo(9, -8)
    ..quadraticBezierTo(4, -14, -3, -14);

  @override
  void paint(Canvas canvas, Size size) {
    if (_bulbs.isEmpty) return;
    final rest = scene.settling;
    if (rest < 1) {
      canvas
        ..save()
        ..clipPath(outside);
      for (var k = 0; k < fireworks; k++) {
        // The first goes up at once, and none that would be cut short.
        final age = scene.time - k / fireworks;
        if (age < 0) continue;
        _firework(canvas, size, age.floor() * fireworks + k, age % 1, 1 - rest);
      }
      canvas.restore();
    }
    _lights(canvas, rest);
    if (hat) _hat(canvas, size);
  }

  void _lights(Canvas canvas, double rest) {
    final a = arriving;
    canvas.drawPath(
      _wire,
      stroke(1.8, 1)..color = _EffectPainter.fade(const Color(0xFF0B5D34), a),
    );
    final c = _palette.length;
    for (var i = 0; i < _bulbs.length; i++) {
      final (p, out) = _bulbs[i];
      // One colour after another, the way such strings do: a swell rather
      // than a blink, twice round in a cycle.
      final beat =
          0.5 + 0.5 * math.cos((scene.time * 2 - i % c / c) * 2 * math.pi);
      final lit = beat + (1 - beat) * rest;
      final colour = _palette[i % c];
      final middle = p + out * 8;
      canvas
        ..drawCircle(
          middle,
          12,
          Paint()..color = _EffectPainter.fade(colour, 0.2 * lit * a),
        )
        ..drawCircle(
          middle,
          8,
          Paint()..color = _EffectPainter.fade(colour, 0.3 * lit * a),
        )
        ..save()
        ..translate(p.dx, p.dy)
        ..rotate(out.direction)
        ..drawPath(
          _glass,
          Paint()
            ..color = _EffectPainter.fade(
              Color.lerp(
                Color.lerp(colour, const Color(0xFF000000), 0.45),
                Color.lerp(colour, _EffectPainter._white, 0.25),
                lit,
              )!,
              a,
            ),
        )
        ..drawRect(
          const Rect.fromLTRB(-0.5, -2.2, 3.6, 2.2),
          Paint()..color = _EffectPainter.fade(const Color(0xFF0B5D34), a),
        )
        ..drawCircle(
          const Offset(8, -1.4),
          1.3,
          Paint()
            ..color = _EffectPainter.fade(
              _EffectPainter._white,
              (0.35 + 0.6 * lit) * a,
            ),
        )
        ..restore();
    }
  }

  void _hat(Canvas canvas, Size size) {
    final time = scene.still ? 1.0 : scene.time;
    // On the left shoulder of the target, lower where the panel is above.
    final deep = size.shortestSide / 2;
    final away = Offset.fromDirection(
      scene.spotlight.panelSide == AxisDirection.up ? -2.9 : -2.2,
    );
    final aim = Offset(deep, deep);
    final at = aim + away * (edgeFrom(aim, away) + 3);
    final landed = Curves.bounceOut.transform(
      ((time - 0.03) / 0.17).clamp(0.0, 1.0),
    );
    final scale = (size.shortestSide / 56).clamp(0.75, 1.25);
    final sway = scene.still
        ? 0.0
        : 0.05 * math.sin(time * 4 * math.pi) * (1 - scene.settling);
    final red = Paint()
      ..shader = ui.Gradient.linear(
        const Offset(-14, -30),
        const Offset(18, -4),
        const [Color(0xFFFF5A5F), Color(0xFFC4161C)],
      );
    final snow = Paint()..color = _EffectPainter._white;
    final shade = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.4
      ..color = const Color(0x59800000);
    canvas
      ..save()
      ..translate(at.dx, at.dy - 70 * (1 - landed))
      ..rotate(away.direction + math.pi / 2 + sway)
      ..scale(scale * math.min(1.0, time * 20))
      ..drawPath(_cone, red)
      ..drawPath(_folds, shade)
      ..drawCircle(const Offset(27, -14), 5.5, snow)
      ..drawRRect(
        RRect.fromLTRBR(-20, -6, 20, 5, const Radius.circular(5.5)),
        snow,
      )
      ..drawLine(
        const Offset(-15, 2.5),
        const Offset(15, 2.5),
        shade..color = const Color(0x33506A85),
      )
      ..restore();
  }

  void _firework(Canvas canvas, Size size, int seed, double life, double a) {
    final rect = scene.spotlight.rect;
    final down = scene.spotlight.panelSide == AxisDirection.up;
    final side = seed.isEven ? -1 : 1;
    // Over the target — under it where the panel is above — and on the screen.
    final x =
        (rect.center.dx + side * (30 + 80 * _EffectPainter.noise(seed + 3)))
            .clamp(34.0, math.max<double>(34, scene.screen.width - 34));
    final rise = 62 + 46 * _EffectPainter.noise(seed + 17);
    final y = (down ? rect.bottom + rise : rect.top - rise).clamp(
      30.0,
      math.max<double>(30, scene.screen.height - 30),
    );
    final burst = Offset(x, y) - rect.topLeft;
    final colour = _palette[seed % _palette.length];

    const fuse = 0.22;
    if (life < fuse) {
      final up = Curves.easeOut.transform(life / fuse);
      final from = Offset(centre.dx, down ? size.height : 0);
      canvas.drawLine(
        Offset.lerp(from, burst, math.max(0, up - 0.22))!,
        Offset.lerp(from, burst, up)!,
        stroke(2, 1)..color = _EffectPainter.fade(const Color(0xFFFFE7BA), a),
      );
      return;
    }
    final age = (life - fuse) / 0.5;
    if (age >= 1) return;
    final open = 1 - math.pow(1 - age, 3).toDouble();
    final near = 1 - math.pow(1 - math.max(0, age - 0.13), 3).toDouble();
    const rays = 16;
    final outer = <Offset>[], inner = <Offset>[];
    for (var i = 0; i < rays; i++) {
      final way = Offset.fromDirection(
        (i + _EffectPainter.noise(seed)) / rays * 2 * math.pi,
      );
      final reach = 34 + 8 * _EffectPainter.noise(seed * 7 + i);
      final fall = Offset(0, 16 * age * age);
      outer
        ..add(burst + way * (reach * near) + fall)
        ..add(burst + way * (reach * open) + fall);
      inner.add(burst + way * (reach * 0.55 * open) + fall);
    }
    final glow = (1 - age * age) * a;
    canvas
      ..drawPoints(
        PointMode.lines,
        outer,
        stroke(2.4, 1)..color = _EffectPainter.fade(colour, glow),
      )
      ..drawPoints(
        PointMode.points,
        inner,
        stroke(2.6, 1)
          ..color = _EffectPainter.fade(
            Color.lerp(colour, _EffectPainter._white, 0.7)!,
            glow,
          ),
      );
  }
}
