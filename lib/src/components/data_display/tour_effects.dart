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
          panelSide == other.panelSide;

  @override
  int get hashCode => Object.hash(rect, shape, travelling, panelSide);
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

  final AnimationController clock;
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
      final part = _arc(metric, head - piece * (i + 1), head - piece * i);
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

  /// A stretch of the outline, over the seam where it has to cross it.
  Path _arc(PathMetric metric, double from, double to) {
    final total = metric.length;
    if (from >= 0) return metric.extractPath(from, to);
    if (to <= 0) return metric.extractPath(from + total, to + total);
    return metric.extractPath(from + total, total)
      ..addPath(metric.extractPath(0, to), Offset.zero);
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

  /// The golden ratio's fraction: steps of it never bunch up.
  static double _spot(int i, [double seed = 0]) =>
      (i * 0.6180339887 + seed) % 1;

  /// Where each star sits: round the outline, at a distance of its own.
  late final List<Offset> _places = [
    if (scene.outline(radius).computeMetrics().firstOrNull case final m?)
      for (var i = 0; i < count; i++)
        if (m.getTangentForOffset((i + 0.5) / count * m.length) case final at?)
          at.position + _outward(at.position) * (radius * 1.6 * _spot(i, 0.3)),
  ];

  Offset _outward(Offset p) {
    final d = p - scene.spotlight.rect.size.center(Offset.zero);
    return d.distance == 0 ? Offset.zero : d / d.distance;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final rest = scene.settling;
    for (var i = 0; i < _places.length; i++) {
      // Each is at a point of its own from the first frame, and they come up
      // together.
      final twinkle =
          math.sin((scene.time + _spot(i)) % 1 * math.pi) *
          math.min(1.0, scene.time * 4);
      final grown = twinkle + (1 - twinkle) * rest;
      if (grown <= 0.01) continue;
      canvas
        ..save()
        ..translate(_places[i].dx, _places[i].dy)
        ..rotate((1 - grown) * 0.9)
        ..scale(radius * (0.5 + 0.5 * _spot(i, 0.7)) * grown)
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

  double? _reached;

  /// How far the hole's edge is from [aim], going [away].
  double _edge(Offset aim, Offset away) => _reached ??= () {
    final hole = scene.outline();
    var inside = 0.0, outside = scene.spotlight.rect.longestSide;
    for (var i = 0; i < 10; i++) {
      final mid = (inside + outside) / 2;
      hole.contains(aim + away * mid) ? inside = mid : outside = mid;
    }
    return outside;
  }();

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
    final tip = aim + away * (_edge(aim, away) + 8 + 8 * nudge);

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

  static const _tail = 9;

  late final Size _hole = scene.spotlight.rect.size;
  late final double _long = _hole.longestSide / 2 + 28;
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
            width: _long * 2,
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
    final x = math.cos(angle) * _long, y = math.sin(angle) * _short;
    final t = _tilt(i), c = math.cos(t), s = math.sin(t);
    return centre + Offset(x * c - y * s, x * s + y * c);
  }

  void _planets(Canvas canvas, {required bool front}) {
    for (var i = 0; i < count; i++) {
      // At rest they stand at the ends of their orbits, clear of the target.
      // From opposite ends, so they are never all behind it at once.
      final angle =
          (i.isEven ? -0.3 : math.pi - 0.3) + scene.time * 2 * math.pi;
      if (math.sin(angle) >= 0 != front) continue;
      for (var j = scene.still ? 0 : _tail; j >= 0; j--) {
        final a = angle - j * 0.07;
        // Nearer is larger.
        final near = 0.85 + 0.3 * math.sin(a);
        final fresh = 1 - j / (_tail + 1);
        if (front && j == 0) {
          // A rim, or it is lost against a target of its own colour.
          canvas.drawCircle(
            _at(i, a),
            radius * near + 1.5,
            Paint()
              ..color = _EffectPainter.fade(_EffectPainter._white, arriving),
          );
        }
        canvas.drawCircle(
          _at(i, a),
          radius * near * (j == 0 ? 1 : 0.75 * fresh),
          Paint()
            ..color = _EffectPainter.fade(
              j == 0 && i.isOdd ? light : scene.color,
              (j == 0 ? 1 : 0.35 * fresh) * arriving,
            ),
        );
      }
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

  /// Where it comes out of the ground: the lowest point, nearest the middle.
  late final double _root = () {
    final edge = _edge!;
    var best = 0.0, score = double.negativeInfinity;
    for (var i = 0; i < 90; i++) {
      final at = edge.length * i / 90;
      final p = edge.getTangentForOffset(at)!.position;
      final s = p.dy - (p.dx - centre.dx).abs() * 0.1;
      if (s > score) (best, score) = (at, s);
    }
    return best;
  }();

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
