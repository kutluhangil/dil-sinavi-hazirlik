import 'dart:math';

import 'package:flutter/widgets.dart';

import 'motion.dart';

/// Colours of a glowing tile. They are dark in both modes, so white text reads on every one of them.
enum GlowTone {
  sky(Color(0xFF0A1A3C), Color(0xFF1B49B0), Color(0xFF6CC4FF)),
  violet(Color(0xFF1B0C40), Color(0xFF5420C4), Color(0xFFD99BFF)),
  ember(Color(0xFF38130A), Color(0xFFB03A10), Color(0xFFFFB46A)),
  mint(Color(0xFF06261E), Color(0xFF12694F), Color(0xFF8DF0B8)),
  night(Color(0xFF0A1020), Color(0xFF26365C), Color(0xFFFFD98A));

  const GlowTone(this.deep, this.bright, this.light);
  final Color deep, bright, light;

  static const ink = Color(0xFFFFFFFF), ink2 = Color(0xD9FFFFFF), faint = Color(0x2EFFFFFF);
}

/// A dark tile lit from one corner, with a fine bright edge on top.
class GlowTile extends StatelessWidget {
  const GlowTile({super.key, required this.tone, required this.child, this.padding = const EdgeInsets.all(20)});
  final GlowTone tone;
  final Widget child;
  final EdgeInsets padding;

  static const _radius = BorderRadius.all(Radius.circular(28));

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: _radius,
          gradient: LinearGradient(begin: Alignment.bottomLeft, end: Alignment.topRight, colors: [tone.deep, tone.bright]),
          boxShadow: [BoxShadow(color: tone.bright.withValues(alpha: .28), blurRadius: 22, offset: const Offset(0, 10))],
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: _radius,
            gradient: RadialGradient(center: const Alignment(1.1, -1.2), radius: 1.1, colors: [tone.light.withValues(alpha: .34), tone.light.withValues(alpha: 0)]),
          ),
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(borderRadius: _radius, border: Border.all(color: const Color(0x24FFFFFF))),
            child: ClipRRect(borderRadius: _radius, child: Padding(padding: padding, child: child)),
          ),
        ),
      );
}

/// Runs once from 0 to 1 when its place on the page comes into view, so nothing is missed further down.
class Reveal extends StatefulWidget {
  const Reveal({super.key, this.time = const Duration(milliseconds: 1300), required this.builder});
  final Duration time;
  final Widget Function(BuildContext context, double t) builder;
  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: widget.time);
  ScrollPosition? _page;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _page?.removeListener(_look);
    if (calm(context)) {
      _c.value = 1;
    } else if (_c.isDismissed) {
      _page = Scrollable.maybeOf(context)?.position?..addListener(_look);
      WidgetsBinding.instance.addPostFrameCallback((_) => _look());
    }
  }

  void _look() {
    if (!mounted || !_c.isDismissed) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    if (top > MediaQuery.sizeOf(context).height - 90 || top + box.size.height < 0) return;
    _page?.removeListener(_look);
    _c.forward();
  }

  @override
  void dispose() {
    _page?.removeListener(_look);
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(animation: _c, builder: (context, _) => widget.builder(context, Curves.easeOutCubic.transform(_c.value)));
}

/// Digits of one width, so a number that counts up does not tremble.
extension Tabular on TextStyle {
  TextStyle get tabular => copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}

Paint _halo(Color c, double blur) => Paint()
  ..color = c
  ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur);

/// Half a circle that fills from the left, with a small sun where it has got to.
class SunArc extends CustomPainter {
  const SunArc(this.value, this.tone);
  final double value;
  final GlowTone tone;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 11.0;
    final r = min(size.width / 2, size.height) - 16, c = Offset(size.width / 2, size.height - 8), box = Rect.fromCircle(center: c, radius: r);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(box, pi, pi, false, line..color = GlowTone.faint);
    for (var i = 1; i < 20; i++) {
      final a = pi + pi * i / 20, on = i / 20 <= value;
      canvas.drawCircle(c + Offset(cos(a), sin(a)) * (r - 18), i % 5 == 0 ? 2 : 1.2, Paint()..color = on ? tone.light : const Color(0x4DFFFFFF));
    }
    final v = value.clamp(0.0, 1.0), at = c + Offset(cos(pi + pi * v), sin(pi + pi * v)) * r;
    if (v > 0) {
      canvas.drawArc(box, pi, pi * v, false, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..color = tone.light.withValues(alpha: .55)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9));
      canvas.drawArc(box, pi, pi * v, false, line..shader = LinearGradient(colors: [tone.light.withValues(alpha: .75), const Color(0xFFFFFFFF)]).createShader(box));
    }
    canvas
      ..drawCircle(at, 17, _halo(tone.light, 12))
      ..drawCircle(at, 10, Paint()..color = const Color(0xFFFFFFFF));
  }

  @override
  bool shouldRepaint(SunArc o) => o.value != value || o.tone != tone;
}

/// A glowing line over [values], drawn from the left up to [t]. [mark] is the point under the finger.
class GlowLine extends CustomPainter {
  const GlowLine(this.values, this.t, this.tone, {this.mark});
  final List<int> values;
  final double t;
  final GlowTone tone;
  final int? mark;

  static const _side = 10.0;

  /// The value that lies under [x] in a chart [width] wide.
  static int indexAt(double x, double width, int count) => ((x - _side) / max(1, width - 2 * _side) * (count - 1)).round().clamp(0, count - 1);

  @override
  void paint(Canvas canvas, Size size) {
    final low = values.reduce(min), span = max(4, values.reduce(max) - low), w = size.width - 2 * _side, h = size.height - 24;
    Offset at(int i) => Offset(_side + (values.length == 1 ? w : w * i / (values.length - 1)), 14 + h * (1 - (values[i] - low) / span));
    for (var i = 0; i < 4; i++) {
      final y = 14 + h * i / 3;
      canvas.drawLine(Offset(_side, y), Offset(size.width - _side, y), Paint()..color = const Color(0x17FFFFFF));
    }
    final path = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < values.length; i++) {
      final a = at(i - 1), b = at(i), mid = (a.dx + b.dx) / 2;
      path.cubicTo(mid, a.dy, mid, b.dy, b.dx, b.dy); // Never swings past a value.
    }
    canvas
      ..save()
      ..clipRect(Rect.fromLTRB(-20, -20, _side + w * t + .5, size.height + 20));
    final area = Path.from(path)
      ..lineTo(at(values.length - 1).dx, size.height)
      ..lineTo(at(0).dx, size.height)
      ..close();
    canvas.drawPath(area, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [tone.light.withValues(alpha: .42), tone.light.withValues(alpha: 0)]).createShader(Offset.zero & size));
    Paint line(double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas
      ..drawPath(path, line(6)
        ..color = tone.light.withValues(alpha: .6)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7))
      ..drawPath(path, line(2.5)..color = const Color(0xFFFFFFFF))
      ..restore();
    if (t < 1 && mark == null) return;
    final p = at(mark ?? values.length - 1);
    if (mark != null) canvas.drawLine(Offset(p.dx, 4), Offset(p.dx, size.height), Paint()..color = const Color(0x66FFFFFF));
    canvas
      ..drawCircle(p, 11, _halo(tone.light, 8))
      ..drawCircle(p, 5.5, Paint()..color = const Color(0xFFFFFFFF));
  }

  @override
  bool shouldRepaint(GlowLine o) => o.t != t || o.mark != mark || o.values != values;
}

/// Water that rises to [level] (0 to 1); [phase] moves the waves while it does.
class Water extends CustomPainter {
  const Water(this.level, this.phase, this.tone);
  final double level, phase;
  final GlowTone tone;

  @override
  void paint(Canvas canvas, Size size) {
    if (level <= 0) return;
    final y = size.height * (1 - level);
    double wave(double x, double shift, double height) => y + sin(x / size.width * 2 * pi + shift) * height;
    for (final (shift, height, alpha) in [(phase * 5 + 2, 7.0, .22), (phase * 7, 5.0, .4)]) {
      final path = Path()..moveTo(0, size.height);
      for (double x = 0; x <= size.width; x += 3) {
        path.lineTo(x, wave(x, shift, height));
      }
      path
        ..lineTo(size.width, wave(size.width, shift, height))
        ..lineTo(size.width, size.height)
        ..close();
      canvas.drawPath(path, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [tone.light.withValues(alpha: alpha), tone.light.withValues(alpha: alpha * .25)]).createShader(Rect.fromLTRB(0, y - 8, size.width, size.height)));
    }
    final x = size.width * .78, p = Offset(x, wave(x, phase * 7, 5));
    canvas
      ..drawCircle(p, 9, _halo(tone.light, 7))
      ..drawCircle(p, 4.5, Paint()..color = const Color(0xFFFFFFFF));
  }

  @override
  bool shouldRepaint(Water o) => o.level != level || o.phase != phase;
}

/// The dotted way to a goal: bright as far as [value], pale after it.
class DottedRoute extends CustomPainter {
  const DottedRoute(this.value, this.tone);
  final double value;
  final GlowTone tone;

  static Path path(Size s) => Path()
    ..moveTo(14, s.height - 14)
    ..cubicTo(s.width * .34, s.height + 6, s.width * .42, 8, s.width * .62, s.height * .34)
    ..cubicTo(s.width * .76, s.height * .58, s.width * .86, s.height * .5, s.width - 16, 18);

  /// Where the traveller is, and which way it looks.
  static ({Offset at, double angle}) place(Size s, double value) {
    final m = path(s).computeMetrics().first, t = m.getTangentForOffset(m.length * value.clamp(.001, .999))!;
    return (at: t.position, angle: -t.angle);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final m = path(size).computeMetrics().first, n = (m.length / 9).floor();
    for (var i = 0; i <= n; i++) {
      final p = m.getTangentForOffset(m.length * i / n)!.position, on = i / n <= value;
      if (on) canvas.drawCircle(p, 4, _halo(tone.light.withValues(alpha: .5), 4));
      canvas.drawCircle(p, on ? 2.4 : 1.7, Paint()..color = on ? tone.light : const Color(0x59FFFFFF));
    }
  }

  @override
  bool shouldRepaint(DottedRoute o) => o.value != value;
}
