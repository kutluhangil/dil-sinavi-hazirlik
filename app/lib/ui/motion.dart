import 'dart:math';

import 'package:flutter/widgets.dart';

import 'falling_words.dart' show BadgeColour;
import 'parts.dart';
import 'theme.dart';

/// Every movement between screens, in one place. All of it stops when the
/// phone asks for less motion or the simple look is on.

bool calm(BuildContext c) => still(c) || Scope.of(c).simple;

/// Swaps [child] when [index] changes: the new one slides in from the side it lies on, the old one
/// leaves the other way. The background does not take part, so it never flickers.
class SlideSwitch extends StatefulWidget {
  const SlideSwitch({super.key, required this.index, required this.child, this.axis = Axis.horizontal, this.distance = 36});
  final int index;
  final Widget child;
  final Axis axis;
  final double distance;
  @override
  State<SlideSwitch> createState() => _SlideSwitchState();
}

class _SlideSwitchState extends State<SlideSwitch> {
  int _way = 1;

  @override
  void didUpdateWidget(SlideSwitch old) {
    super.didUpdateWidget(old);
    if (old.index != widget.index) _way = widget.index > old.index ? 1 : -1;
  }

  @override
  Widget build(BuildContext context) {
    final calmed = calm(context), key = ValueKey(widget.index), current = KeyedSubtree(key: key, child: widget.child);
    return AnimatedSwitcher(
      duration: Duration(milliseconds: calmed ? 0 : 340),
      layoutBuilder: (now, before) => Stack(fit: StackFit.expand, children: [if (!calmed) ...before, ?now]),
      transitionBuilder: (child, animation) {
        final entering = child.key == key;
        return IgnorePointer(
          ignoring: !entering,
          child: ExcludeSemantics(
            excluding: !entering,
            child: AnimatedBuilder(
              animation: animation,
              builder: (_, inner) {
                final v = animation.value;
                // The old screen is gone before the new one is solid, so texts never overlap.
                final opacity = entering ? const Interval(.3, 1, curve: Curves.easeOut).transform(v) : const Interval(.6, 1, curve: Curves.easeIn).transform(v);
                final shift = (1 - Curves.easeOutCubic.transform(v)) * widget.distance * (entering ? _way : -_way);
                return Opacity(opacity: opacity, child: Transform.translate(offset: widget.axis == Axis.horizontal ? Offset(shift, 0) : Offset(0, shift), child: inner));
              },
              child: RepaintBoundary(child: child),
            ),
          ),
        );
      },
      child: current,
    );
  }
}

/// Cards of a screen rise one after another when it opens.
class Rise extends StatelessWidget {
  const Rise(this.order, {super.key, required this.child});
  final int order;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final wait = min(order, 6) * 45, total = wait + 380, start = wait / total;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: calm(context) ? 1 : 0, end: 1),
      duration: Duration(milliseconds: calm(context) ? 0 : total),
      builder: (_, t, inner) {
        final v = Interval(start, 1, curve: Curves.easeOutCubic).transform(t);
        return Opacity(opacity: v, child: Transform.translate(offset: Offset(0, 18 * (1 - v)), child: inner));
      },
      child: RepaintBoundary(child: child),
    );
  }
}

/// Opens a round or a test: it grows out of the screen below instead of sliding in from the side,
/// so its edge does not compete with swiping the cards.
class FocusRoute<R> extends PageRouteBuilder<R> {
  FocusRoute(Widget page)
      : super(
          pageBuilder: (_, _, _) => page,
          transitionDuration: const Duration(milliseconds: 380),
          reverseTransitionDuration: const Duration(milliseconds: 260),
          transitionsBuilder: (context, animation, _, child) {
            if (calm(context)) return child;
            return AnimatedBuilder(
              animation: animation,
              builder: (_, inner) {
                final v = Curves.easeOutCubic.transform(animation.value);
                return Opacity(
                  opacity: const Interval(0, .6).transform(animation.value),
                  child: Transform.translate(offset: Offset(0, 48 * (1 - v)), child: Transform.scale(scale: .94 + .06 * v, child: inner)),
                );
              },
              child: child,
            );
          },
        );
}

/// Ice crystals that fall once when something is completed.
class Celebration extends StatefulWidget {
  const Celebration({super.key});
  @override
  State<Celebration> createState() => _CelebrationState();
}

class _CelebrationState extends State<Celebration> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600));
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    calm(context) ? _c.value = 1 : _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: RepaintBoundary(child: CustomPaint(size: Size.infinite, painter: _Crystals(_c, Ice.of(context)))),
      );
}

class _Crystals extends CustomPainter {
  _Crystals(this.time, this.ice) : super(repaint: time);
  final Animation<double> time;
  final Ice ice;

  // x, start, speed, size, spin, colour; the same every time.
  static final _all = () {
    final r = Random(7);
    return [for (var i = 0; i < 46; i++) (r.nextDouble(), r.nextDouble() * .35, .8 + r.nextDouble() * .5, 5 + r.nextDouble() * 9, (r.nextDouble() - .5) * 9, i % 3)];
  }();
  static final _shape = Path()..addPolygon(const [Offset(0, -1), Offset(.62, -.2), Offset(.3, 1), Offset(-.3, 1), Offset(-.62, -.2)], true);

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value;
    if (t == 0 || t == 1) return;
    final colours = [ice.tint, ice.mid, ice.dark ? const Color(0xFFDDEBFA) : const Color(0xFF9CC4F0)];
    for (final (x, start, speed, scale, spin, c) in _all) {
      final p = (t - start) / (1 - start) * speed;
      if (p <= 0 || p >= 1.1) continue;
      canvas
        ..save()
        ..translate(size.width * x + sin(p * 6 + spin) * 14, -20 + (size.height * .9) * p)
        ..rotate(spin * p)
        ..scale(scale);
      canvas.drawPath(_shape, Paint()..color = colours[c].withValues(alpha: (1.1 - p).clamp(0, 1) * .9 * (1 - t * t * t)));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_Crystals o) => o.ice != ice;
}

/// Paper in the colours of the word badges: two shots from below the middle, then a slow fall.
class Confetti extends StatefulWidget {
  const Confetti({super.key, required this.onDone});
  final VoidCallback onDone;
  @override
  State<Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<Confetti> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 3600));

  @override
  void initState() {
    super.initState();
    _c.forward().whenComplete(() {
      if (mounted) widget.onDone();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(child: RepaintBoundary(child: CustomPaint(size: Size.infinite, painter: _Paper(_c))));
}

class _Paper extends CustomPainter {
  _Paper(this.time) : super(repaint: time);
  final Animation<double> time;

  static final _all = () {
    final r = Random(21), colours = [for (final c in BadgeColour.values) c.fill, const Color(0xFFE2BC4B)];
    return [
      for (var i = 0; i < 120; i++)
        (
          left: i.isEven,
          wait: r.nextDouble() * .22,
          angle: .95 + r.nextDouble() * .55,
          speed: .75 + r.nextDouble() * .75,
          size: 5 + r.nextDouble() * 6,
          turn: r.nextDouble() * 6,
          spin: 3 + r.nextDouble() * 7,
          sway: r.nextDouble() * 6,
          round: i % 5 == 0,
          colour: colours[i % colours.length],
        ),
    ];
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final now = time.value * 3.6;
    if (now <= 0 || time.isCompleted) return;
    final paint = Paint();
    for (final p in _all) {
      final t = now - p.wait;
      if (t <= 0) continue;
      // Air slows the shot; what is left is the fall.
      final way = (1 - exp(-3.2 * t)) / 3.2, reach = size.height * 1.9 * p.speed;
      final x = (p.left ? size.width * .06 : size.width * .94) + (p.left ? 1 : -1) * cos(p.angle) * reach * way * .8 + sin(t * 2.4 + p.sway) * 12 * min(1, t);
      final y = size.height * .74 - sin(p.angle) * reach * way + 70 * t * t;
      if (y > size.height + 20) continue;
      paint.color = p.colour.withValues(alpha: (1 - (now - 2.7) / .9).clamp(0, 1));
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(p.turn + p.spin * t * .5)
        // A sheet of paper turning over.
        ..scale(1, cos(p.turn + p.spin * t).abs() * .85 + .15);
      p.round ? canvas.drawCircle(Offset.zero, p.size * .5, paint) : canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: p.size * 1.5, height: p.size), const Radius.circular(2)), paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_Paper o) => false;
}
