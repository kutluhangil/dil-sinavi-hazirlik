import 'dart:math';

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../logic/physics.dart';
import 'backdrop.dart';
import 'motion.dart';
import 'theme.dart';

/// A word on a small badge. Without a [colour] it takes the plain look of the surface.
typedef WordBadge = ({String text, BadgeColour? colour});

enum BadgeColour {
  orange(Color(0xFFD9480F), Color(0xFFFFFFFF)),
  lime(Color(0xFFD5FF00), Color(0xFF374200)),
  blue(Color(0xFF1E6EF4), Color(0xFFFFFFFF)),
  purple(Color(0xFF6204E5), Color(0xFFFFFFFF)),
  mint(Color(0xFF63D990), Color(0xFF073318)),
  pink(Color(0xFFD27EF9), Color(0xFF2B0040));

  const BadgeColour(this.fill, this.ink);
  final Color fill, ink;
}

/// Words that drop from above and pile up. They follow the way the phone is held, jump when it is
/// shaken, and can be grabbed and thrown. Lies over [child]; touches between the words go through to it.
///
/// Nothing runs once the pile is still. With less motion the words simply lie there.
class FallingWords extends StatefulWidget {
  const FallingWords({
    super.key,
    required this.words,
    required this.height,
    required this.label,
    this.style,
    this.obstacles = const [],
    this.dropFrom = 60,
    this.clip = true,
    this.hint,
    this.child,
  });

  /// The most important first: what does not fit is left out.
  final List<WordBadge> words;
  final double height;

  /// What a screen reader says instead of the pile.
  final String label;
  final TextStyle? style;

  /// Things the words land on, in the coordinates of this widget.
  final List<Rect> obstacles;

  /// How far above the top edge the words start.
  final double dropFrom;
  final bool clip;

  /// Shown when the words have landed, until one is grabbed.
  final String? hint;
  final Widget? child;

  @override
  State<FallingWords> createState() => _FallingWordsState();
}

class _FallingWordsState extends State<FallingWords> with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_frame);
  final _repaint = _Repaint(), _random = Random(), _hub = SpatialTiltHub.instance;

  /// Once somebody has thrown a word, the hint has done its work.
  static bool _hintDone = false;

  World _world = World();
  List<_Badge> _badges = const [];
  Object? _builtFor;
  int _dropped = 0;
  double _time = 0, _left = 0;
  Duration _last = Duration.zero;
  bool _roofed = false, _listening = false, _landed = false;
  Offset _held = SpatialTiltHub.upright, _restForce = SpatialTiltHub.upright;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _listen(!calm(context) && TickerMode.valuesOf(context).enabled);
  }

  @override
  void dispose() {
    _listen(false);
    _ticker.dispose();
    for (final b in _badges) {
      b.text.dispose();
    }
    _repaint.dispose();
    super.dispose();
  }

  void _listen(bool on) {
    if (on == _listening) return;
    _listening = on;
    if (on) {
      _hub.force.addListener(_felt);
      _hub.retain();
    } else {
      _hub.force.removeListener(_felt);
      _hub.release();
    }
  }

  /// A still pile sleeps through the small tremble of a hand.
  void _felt() {
    if (!_ticker.isActive && (_hub.force.value - _restForce).distance > .16) _run();
  }

  void _run() {
    _world.wake();
    if (_ticker.isActive || _badges.isEmpty) return;
    _last = Duration.zero;
    _ticker.start();
  }

  void _build(Size size) {
    final still = calm(context), scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3);
    final ink = Ice.of(context).ink, style = DefaultTextStyle.of(context).style.merge(widget.style ?? T.sub.bold);
    final key = (size, still, scaler, ink, style, Object.hashAll(widget.words), Object.hashAll(widget.obstacles));
    if (key == _builtFor) return;
    _builtFor = key;

    for (final b in _badges) {
      b.text.dispose();
    }
    if (_ticker.isActive) _ticker.stop();
    _dropped = 0;
    _time = _left = 0;
    _roofed = _landed = false;

    final w = size.width, h = size.height, solid = widget.obstacles.fold(0.0, (n, r) => n + r.width * r.height);
    _world = World()
      ..bodies.addAll([
        Body.fixed(Rect.fromLTWH(-w, h, w * 3, 400)),
        Body.fixed(Rect.fromLTWH(-400, -4000, 400, 4400 + h)),
        Body.fixed(Rect.fromLTWH(w, -4000, 400, 4400 + h)),
        for (final r in widget.obstacles) Body.fixed(r),
      ]);

    // A pile higher than the space would hide its newest words above the edge.
    var room = (w * h - solid) * .42;
    final badges = <_Badge>[];
    for (final word in widget.words) {
      final text = TextPainter(text: TextSpan(text: word.text, style: style.copyWith(color: word.colour?.ink ?? ink)), textDirection: TextDirection.ltr, textScaler: scaler, maxLines: 1)..layout();
      final box = Size(text.width + 26, text.height + 13);
      if (box.width > w - 8 || room < box.width * box.height) {
        text.dispose();
        continue;
      }
      room -= box.width * box.height;
      final side = box.width / 2 + 4;
      badges.add(_Badge(text, word.colour, box, Body(
        position: Offset(side + _random.nextDouble() * max(0, w - side * 2), -widget.dropFrom - _random.nextDouble() * 90),
        width: box.width,
        height: box.height,
        angle: (_random.nextDouble() - .5) * 1.2,
      )..velocity = Offset((_random.nextDouble() - .5) * 120, 260)));
    }
    _badges = badges;
    if (badges.isEmpty) return;

    if (still) {
      for (final (i, b) in badges.indexed) {
        b.body.position = Offset(b.body.position.dx, -40.0 - i * 44);
        _world.bodies.add(b.body);
      }
      _dropped = badges.length;
      for (var i = 0; i < 1500 && !_world.resting; i++) {
        _world.tick();
      }
    } else {
      _run();
    }
  }

  void _frame(Duration now) {
    // After a pause the pile goes on where it was instead of jumping ahead.
    _left += min(.05, (now - _last).inMicroseconds / 1e6);
    _last = now;

    // The held direction is the slow part; what is quicker is a shake, and is made stronger.
    final force = _hub.force.value;
    _held += (force - _held) * .12;
    var pull = _held + (force - _held) * 1.8;
    // Flat on a table almost nothing pulls sideways; the words still belong at the bottom.
    if (_held.distance < .35) pull += Offset(0, .35 - _held.distance);
    if (pull.distance > 5) pull *= 5 / pull.distance;
    _world.gravity = pull * World.earth;

    while (_left >= World.step) {
      _left -= World.step;
      _time += World.step;
      while (_dropped < _badges.length && _time > .25 + _dropped * .07) {
        _world.bodies.add(_badges[_dropped++].body);
      }
      _world.tick();
    }
    if (_dropped == _badges.length) {
      if (!_roofed && _badges.every((b) => b.body.position.dy > b.body.half.distance)) {
        _roofed = true;
        _world.bodies.add(Body.fixed(Rect.fromLTWH(-4000, -400, 8000 + context.size!.width, 400)));
      }
      if (_world.resting) {
        _restForce = force;
        _ticker.stop();
        if (!_landed) setState(() => _landed = true);
      }
    }
    _repaint.ping();
  }

  bool _grab(Offset p) {
    if (calm(context) || !_world.grab(p)) return false;
    _run();
    if (!_hintDone) setState(() => _hintDone = true);
    return true;
  }

  @override
  Widget build(BuildContext context) => Semantics(
        label: widget.label,
        child: ExcludeSemantics(
          child: SizedBox(
            height: widget.height,
            child: LayoutBuilder(builder: (context, box) {
              _build(box.biggest);
              Widget pile = RawGestureDetector(
                gestures: {
                  _GrabRecognizer: GestureRecognizerFactoryWithHandlers<_GrabRecognizer>(
                    _GrabRecognizer.new,
                    (r) => r
                      ..onGrab = _grab
                      ..onDrag = ((p) => _world.drag(p))
                      ..onLetGo = () => _world.release(),
                  ),
                },
                child: RepaintBoundary(child: CustomPaint(size: Size.infinite, painter: _Pile(_world, _badges, Ice.of(context), _repaint))),
              );
              if (widget.clip) pile = ClipRect(child: pile);
              return Stack(clipBehavior: Clip.none, children: [
                if (widget.child != null) Positioned.fill(child: widget.child!),
                Positioned.fill(child: pile),
                if (widget.hint case final hint? when !calm(context) && _badges.isNotEmpty) Positioned(top: 14, left: 12, right: 12, child: _Hint(hint, shown: _landed && !_hintDone)),
              ]);
            }),
          ),
        ),
      );
}

class _Repaint extends ChangeNotifier {
  void ping() => notifyListeners();
}

class _Badge {
  _Badge(this.text, this.colour, this.size, this.body);
  final TextPainter text;
  final BadgeColour? colour;
  final Size size;
  final Body body;
}

class _Pile extends CustomPainter {
  _Pile(this.world, this.badges, this.ice, Listenable repaint) : super(repaint: repaint);
  final World world;
  final List<_Badge> badges;
  final Ice ice;

  @override
  void paint(Canvas canvas, Size size) {
    final plain = Paint()..color = ice.dark ? const Color(0xF01C2A3E) : const Color(0xF5FFFFFF);
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..color = ice.ink.withValues(alpha: .22);
    for (final b in badges) {
      canvas
        ..save()
        ..translate(b.body.position.dx, b.body.position.dy)
        ..rotate(b.body.angle);
      final shape = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: b.size.width, height: b.size.height), const Radius.circular(12));
      if (b.colour case final c?) {
        canvas.drawRRect(shape, Paint()..color = c.fill);
      } else {
        canvas
          ..drawRRect(shape, plain)
          ..drawRRect(shape.deflate(.5), edge);
      }
      b.text.paint(canvas, Offset(-b.text.width / 2, -b.text.height / 2));
      canvas.restore();
    }
  }

  /// Only a word takes the touch; between the words the page scrolls as usual.
  @override
  bool hitTest(Offset position) => world.bodyAt(position) != null;

  @override
  bool shouldRepaint(_Pile o) => o.world != world || o.ice != ice;
}

/// Wins at once when the finger lands on a word, so the page does not scroll away under it.
class _GrabRecognizer extends OneSequenceGestureRecognizer {
  late bool Function(Offset) onGrab;
  late ValueChanged<Offset> onDrag;
  late VoidCallback onLetGo;
  int? _finger;

  @override
  void addAllowedPointer(PointerDownEvent event) {
    if (_finger != null || !onGrab(event.localPosition)) return;
    _finger = event.pointer;
    startTrackingPointer(event.pointer, event.transform);
    resolve(GestureDisposition.accepted);
  }

  @override
  void handleEvent(PointerEvent event) {
    if (event is PointerMoveEvent) onDrag(event.localPosition);
    if (event is PointerUpEvent || event is PointerCancelEvent) {
      onLetGo();
      stopTrackingPointer(event.pointer);
    }
  }

  @override
  void didStopTrackingLastPointer(int pointer) => _finger = null;

  @override
  String get debugDescription => 'grab a word';
}

class _Hint extends StatelessWidget {
  const _Hint(this.text, {required this.shown});
  final String text;
  final bool shown;
  @override
  Widget build(BuildContext context) {
    final ice = Ice.of(context);
    return IgnorePointer(
      child: AnimatedSlide(
        offset: Offset(0, shown ? 0 : -.3),
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
        child: AnimatedOpacity(
          opacity: shown ? 1 : 0,
          duration: const Duration(milliseconds: 320),
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(color: ice.sheet, borderRadius: BorderRadius.circular(20), border: Border.all(color: ice.line, width: .75)),
              child: Row(mainAxisSize: MainAxisSize.min, spacing: 6, children: [
                Icon(CupertinoIcons.hand_draw, size: 16, color: ice.tint),
                Flexible(child: Text(text, style: T.note.on(ice.ink))),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
