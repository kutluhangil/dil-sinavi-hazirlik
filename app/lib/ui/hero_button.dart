import 'dart:math';

import 'package:flutter/widgets.dart';

import 'motion.dart';
import 'parts.dart';
import 'theme.dart';

/// The way forward on the first screens: a dark bar (bone at night) with a blue key in it. Dots run through the
/// arrow on the key, and a tap spreads the key over the whole bar while the next screen comes.
class HeroButton extends StatefulWidget {
  const HeroButton(this.text, {super.key, required this.onTap});
  final String text;
  final VoidCallback onTap;
  @override
  State<HeroButton> createState() => _HeroButtonState();
}

class _HeroButtonState extends State<HeroButton> with TickerProviderStateMixin {
  static const _radius = 22.0, _gap = 6.0, _key = 52.0;
  static const _white = Color(0xFFFFFFFF), _bone = Color(0xFFF7F4EC), _ink = Color(0xFF0B1524);

  late final _run = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
  late final _fill = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (calm(context)) {
      _run
        ..stop()
        ..value = 0;
    } else if (!_run.isAnimating) {
      _run.repeat();
    }
  }

  @override
  void dispose() {
    _run.dispose();
    _fill.dispose();
    super.dispose();
  }

  void _tap() {
    if (!calm(context)) _fill.forward(from: 0).then((_) => mounted ? _fill.reverse() : null);
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final night = Ice.of(context).dark, bar = night ? _bone : _ink, ink = night ? _ink : _white;
    return Tap(
      onTap: _tap,
      radius: _radius,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: bar,
          borderRadius: BorderRadius.circular(_radius),
          boxShadow: [BoxShadow(color: night ? const Color(0x33000000) : const Color(0x330B1524), blurRadius: 22, offset: const Offset(0, 10))],
        ),
        child: AnimatedBuilder(
          animation: _fill,
          builder: (_, _) {
            final v = Curves.easeOutCubic.transform(_fill.value);
            return Stack(children: [
              Positioned.fill(
                child: LayoutBuilder(
                  builder: (_, box) => Align(
                    alignment: Alignment.centerRight,
                    child: Container(
                      width: _key + (box.maxWidth - _key) * v,
                      margin: EdgeInsets.all(_gap * (1 - v)),
                      decoration: BoxDecoration(color: Ice.button, borderRadius: BorderRadius.circular(_radius - _gap * (1 - v))),
                    ),
                  ),
                ),
              ),
              Positioned(
                right: _gap,
                top: 0,
                bottom: 0,
                width: _key,
                child: Center(child: CustomPaint(size: const Size.square(24), painter: _DotArrow(_run))),
              ),
              Container(
                constraints: const BoxConstraints(minHeight: _key + _gap * 2),
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.fromLTRB(24, 12, _key + _gap + 14, 12),
                child: Text(widget.text, style: T.headline.copyWith(fontSize: 20, height: 1.25, fontWeight: FontWeight.w700).on(Color.lerp(ink, _white, v)!)),
              ),
            ]);
          },
        ),
      ),
    );
  }
}

/// An arrow of seven by seven dots; a wave of light runs through it to the right.
class _DotArrow extends CustomPainter {
  _DotArrow(this.run) : super(repaint: run);
  final Animation<double> run;

  static const _dots = [(0, 3), (1, 3), (2, 3), (3, 3), (4, 3), (5, 3), (6, 3), (5, 2), (5, 4), (4, 1), (4, 5), (3, 0), (3, 6)];

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / 7;
    for (final (x, y) in _dots) {
      final wave = run.isAnimating ? pow(max(0, cos((run.value - x / 9) * 2 * pi)), 2).toDouble() : 1.0;
      canvas.drawCircle(Offset((x + .5) * cell, (y + .5) * cell), cell * (.36 + .12 * wave), Paint()..color = Color.fromRGBO(255, 255, 255, .72 + .28 * wave));
    }
  }

  @override
  bool shouldRepaint(_DotArrow o) => o.run != run;
}
