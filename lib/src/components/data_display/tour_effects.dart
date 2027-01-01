import 'dart:math' as math;
import 'dart:ui' show PathMetric;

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
        Paint()..color = _EffectPainter.fade(const Color(0xFFFFFFFF), 1 - rest),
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
    final light = Color.lerp(scene.color, const Color(0xFFFFFFFF), 0.6)!;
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
            ..cubicTo(-54, -52, -26, -40, 0, 0))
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
    final (Offset edge, double turn) = switch (_side) {
      AxisDirection.left => (Offset(0, size.height / 2), 0.0),
      AxisDirection.up => (Offset(size.width / 2, 0), math.pi / 2),
      AxisDirection.right => (Offset(size.width, size.height / 2), math.pi),
      AxisDirection.down => (Offset(size.width / 2, size.height), -math.pi / 2),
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

    canvas
      ..save()
      ..translate(edge.dx, edge.dy)
      ..rotate(turn)
      ..scale(1, bows ? 1 : -1)
      ..translate(-8 - 8 * nudge, 0);
    final pen = stroke(width, 1);
    if (ink > 0) canvas.drawPath(_line.extractPath(0, _line.length * ink), pen);

    // The head opens once the line has landed.
    final open = ((drawn - _landing) / (1 - _landing)).clamp(0.0, 1.0);
    if (open > 0) {
      final angle = _line.getTangentForOffset(_line.length)!.vector.direction;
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
