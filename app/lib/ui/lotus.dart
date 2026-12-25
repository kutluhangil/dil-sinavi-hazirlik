import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'l10n.dart';
import 'motion.dart';
import 'theme.dart';

/// The day as a flower: a ring of gold leaf is laid round an ink moon word by word, and the lotus in it
/// opens petal by petal. When the day is full a light runs round the gold, flakes lift off, and
/// [onBloom] is called for the confetti.
///
/// After "Gold Ring Lotus Preloader" by @kedhareswer (21st.dev), drawn natively. Nothing runs once it is still.
class LotusProgress extends StatefulWidget {
  const LotusProgress({super.key, required this.day, required this.done, required this.target, required this.size, this.full = false, this.celebrate = false, this.onBloom});
  final int day, done, target;
  final double size;

  /// The day is complete, whatever the numbers say.
  final bool full;

  /// The day has just been completed: play the ending.
  final bool celebrate;
  final VoidCallback? onBloom;

  double get value => full ? 1 : (done / target).clamp(0, 1).toDouble();

  @override
  State<LotusProgress> createState() => _LotusProgressState();
}

class _LotusProgressState extends State<LotusProgress> with TickerProviderStateMixin {
  /// Where the flower stood when it was last seen, so that it goes on growing from there.
  static ({int day, double value})? _seen;

  late final _intro = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
  late final _grow = AnimationController(vsync: this);
  late final _end = AnimationController(vsync: this, duration: const Duration(milliseconds: 4200));
  late final _all = Listenable.merge([_intro, _grow, _end]);
  Timer? _wait, _party;
  double _from = 0, _to = 0;
  bool _ready = false, _ending = false;

  double get _value => _from + (_to - _from) * Curves.easeInOutCubic.transform(_grow.value);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _update();
  }

  @override
  void didUpdateWidget(LotusProgress old) {
    super.didUpdateWidget(old);
    _update();
  }

  @override
  void dispose() {
    _wait?.cancel();
    _party?.cancel();
    _intro.dispose();
    _grow.dispose();
    _end.dispose();
    super.dispose();
  }

  void _update() {
    // Behind a round nothing is seen; the flower grows when the screen is back.
    if (!TickerMode.valuesOf(context).enabled) return;
    final goal = widget.value;
    if (goal < 1) _ending = false;
    if (calm(context)) {
      _wait?.cancel();
      _from = _to = goal;
      _intro.value = _grow.value = 1;
      _end.value = 0;
      _ready = true;
      _seen = (day: widget.day, value: goal);
      if (widget.celebrate && !_ending) {
        _ending = true;
        WidgetsBinding.instance.addPostFrameCallback((_) => widget.onBloom?.call());
      }
      return;
    }
    if (!_ready) {
      _ready = true;
      final seen = _seen;
      _from = _to = seen != null && seen.day == widget.day ? min(seen.value, goal) : 0;
      if (seen == null) {
        _intro.forward();
      } else {
        _intro.value = 1;
      }
    }
    if (goal == _to) {
      if (!_grow.isAnimating && !(_wait?.isActive ?? false)) _finish();
      return;
    }
    // Taken back or a new day: no show, just the right picture.
    if (goal < _to) {
      _wait?.cancel();
      _from = _to = goal;
      _seen = (day: widget.day, value: goal);
      return;
    }
    _from = _value;
    _to = goal;
    _grow.value = 0;
    _seen = (day: widget.day, value: goal);
    _wait?.cancel();
    _wait = Timer(const Duration(milliseconds: 340), () {
      if (!mounted) return;
      _grow
        ..duration = Duration(milliseconds: (900 + 1700 * (_to - _from)).round())
        ..forward(from: 0).whenComplete(() {
          if (mounted) _finish();
        });
    });
  }

  void _finish() {
    if (_ending || !widget.celebrate || widget.value < 1) return;
    _ending = true;
    _end.forward(from: 0);
    _party = Timer(const Duration(milliseconds: 1500), () => widget.onBloom?.call());
  }

  @override
  Widget build(BuildContext context) {
    final ice = Ice.of(context), look = ice.dark ? LotusLook.noir : LotusLook.ivory, size = widget.size;
    final art = _Art.of(look, size, MediaQuery.devicePixelRatioOf(context));
    final moon = size * .3;
    return Semantics(
      label: L.t(context, 'Bugün ${widget.target} kelimeden ${widget.done} tanesi tamam', '${widget.done} of ${widget.target} words done today'),
      excludeSemantics: true,
      child: RepaintBoundary(
        child: SizedBox.square(
          dimension: size,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(
              child: CustomPaint(painter: _LotusPainter(art: art, repaint: _all, intro: _intro, value: () => _value, end: _end, track: ice.ink.withValues(alpha: ice.dark ? .1 : .07))),
            ),
            Positioned(
              left: size / 2 - moon * .8,
              width: moon * 1.6,
              top: size / 2 - moon * .84,
              height: moon * .74,
              child: FittedBox(
                child: AnimatedBuilder(
                  animation: _all,
                  builder: (_, _) => Opacity(
                    opacity: const Interval(.45, 1).transform(_intro.value),
                    child: Text(
                      '${_grow.isAnimating ? min(widget.done, (_value * widget.target).round()) : widget.done}',
                      textScaler: TextScaler.noScaling,
                      style: TextStyle(fontFamily: 'InstrumentSerif', fontSize: 60, height: 1, letterSpacing: -.5, color: look.light),
                    ),
                  ),
                ),
              ),
            ),
            // The ring stays open at the bottom; the goal stands there.
            Positioned(
              left: 0,
              right: 0,
              top: size * .815,
              height: size * .15,
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    L.t(context, '${widget.target} kelimeden', 'of ${widget.target} words'),
                    textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.5),
                    style: T.sub.bold.on(ice.ink2),
                  ),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Ink, gold and petals.
class LotusLook {
  const LotusLook({required this.ink, required this.core, required this.gold, required this.light, required this.deep, required this.petal, required this.tip, required this.base});
  final Color ink, core, gold, light, deep, petal, tip, base;

  static const ivory = LotusLook(
    ink: Color(0xFF1B1815), core: Color(0xFF4E4740), gold: Color(0xFFC89F33), light: Color(0xFFF1DC95), deep: Color(0xFF846818),
    petal: Color(0xFFFCF8F4), tip: Color(0xFFC25A76), base: Color(0xFFE4A2B2),
  );
  static const noir = LotusLook(
    ink: Color(0xFF040304), core: Color(0xFF2A2527), gold: Color(0xFFD3AB3A), light: Color(0xFFF7E6A4), deep: Color(0xFF9A781C),
    petal: Color(0xFFFBF6F3), tip: Color(0xFFD0657F), base: Color(0xFFE9A7B7),
  );

  static LotusLook of(BuildContext c) => Ice.of(c).dark ? noir : ivory;

  /// 0 is gold in shadow, 1 gold in the light.
  Color tone(double t) => t < .5 ? Color.lerp(deep, gold, t * 2)! : Color.lerp(gold, light, t * 2 - 1)!;
}

/// The share of the way from [a] to [b] that [p] has gone.
double _stage(double p, double a, double b) => ((p - a) / (b - a)).clamp(0, 1).toDouble();

/// Opens a little too far and settles.
double _back(double k) => k <= 0 ? 0 : k >= 1 ? 1 : 1 + 2.2 * pow(k - 1, 3) + 1.2 * pow(k - 1, 2);

double _rad(double degrees) => degrees * pi / 180;

/// Degrees on the screen, clockwise from the right. The ring is open at the bottom.
const _start = 135.0, _sweep = 270.0;

typedef _Petal = ({double angle, double length, double width, double start, double span, bool back, double shade});

/// Back to front. 100 is the length of the longest petal.
final _petals = <_Petal>[
  for (final a in const [-46.0, -23.0, 0.0, 23.0, 46.0]) (angle: a, length: 100, width: 27, start: .12, span: .55, back: true, shade: .16),
  for (final a in const [-64.0, 64.0]) (angle: a, length: 54, width: 21, start: 0, span: .5, back: true, shade: .16),
  for (final a in const [-34.0, -11.0, 11.0, 34.0]) (angle: a, length: 82, width: 29, start: .3, span: .55, back: false, shade: .08),
  for (final a in const [-20.0, 0.0, 20.0]) (angle: a, length: 60, width: 32, start: .45, span: .55, back: false, shade: 0),
];

Path _petal(double l, double w) => Path()
  ..cubicTo(w * .9, -l * .1, w * 1.02, -l * .62, 0, -l)
  ..cubicTo(-w * 1.02, -l * .62, -w * .9, -l * .1, 0, 0)
  ..close();

/// The flower from bud (0) to open (1), its base at the origin.
void _paintFlower(Canvas canvas, LotusLook look, double unit, double open) {
  canvas
    ..save()
    ..scale(unit);
  for (final p in _petals) {
    final k = _back(_stage(open, p.start, p.start + p.span)), c = k.clamp(0.0, 1.0), path = _petal(p.length, p.width);
    canvas
      ..save()
      ..rotate(_rad(p.angle * (.06 + .94 * k)))
      ..scale(.6 + .4 * c, .78 + .22 * c)
      ..drawPath(
        path,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(0, -p.length),
            Offset.zero,
            p.back ? [look.tip, look.base, look.petal, look.base, look.tip] : [look.tip, look.base, look.petal, look.petal, look.base],
            p.back ? const [0, .16, .44, .82, 1] : const [0, .12, .34, .88, 1],
          ),
      );
    if (p.shade > 0) canvas.drawPath(path, Paint()..color = const Color(0xFF2A1418).withValues(alpha: p.shade));
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .55
      ..color = look.tip.withValues(alpha: p.shade == 0 ? .28 : .42);
    canvas.drawPath(path, line);
    canvas.drawPath(
        Path()
          ..moveTo(0, -p.length * .05)
          ..quadraticBezierTo(.6, -p.length * .38, 0, -p.length * .7),
        line..color = look.tip.withValues(alpha: .22));
    canvas.restore();
  }
  final gold = Paint()..shader = ui.Gradient.linear(const Offset(-14, 0), const Offset(14, 0), [look.deep, look.light, look.gold], const [0, .5, 1]);
  canvas.drawOval(Rect.fromCenter(center: const Offset(0, 2.2), width: 11, height: 4.8), gold);
  canvas.drawPath(
      Path()
        ..moveTo(-7, 3)
        ..cubicTo(-13, 0, -16, -7, -10, -9)
        ..moveTo(7, 3)
        ..cubicTo(13, 0, 16, -7, 10, -9),
      gold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round);
  canvas.restore();
}

typedef _Ray = ({double angle, double from, double to, double tone, double width, double alpha});

/// Everything that stays the same from frame to frame, painted once for a size and a look.
class _Art {
  _Art(this.look, this.size, this.ratio) {
    ring = _image(_paintRing);
    moon = _image(_paintMoon);
  }

  static final _cache = <(LotusLook, double, double), _Art>{};
  static _Art of(LotusLook look, double size, double ratio) {
    final key = (look, size, ratio), known = _cache[key];
    if (known != null) return known;
    // Turning the phone or changing the look leaves the old pictures behind.
    if (_cache.length >= 3) {
      _cache.remove(_cache.keys.first);
    }
    return _cache[key] = _Art(look, size, ratio);
  }

  final LotusLook look;
  final double size, ratio;
  late final ui.Image ring, moon;

  /// The leaf frays out this many degrees past both ends.
  static const over = 4.0;

  double get half => size / 2;
  double get outer => half * .9;
  double get inner => half * .68;
  double get band => outer - inner;
  double get moonRadius => half * .6;

  /// The strokes a brush leaves when it runs dry.
  late final List<_Ray> rays = () {
    final r = Random(14);
    return <_Ray>[
      for (var i = 0; i < 440; i++)
        (
          angle: _start + _sweep * (i + r.nextDouble()) / 440,
          from: r.nextDouble() < .45 ? r.nextDouble() * .25 : .3 + r.nextDouble() * .5,
          to: r.nextDouble() < .3 ? 1.05 + r.nextDouble() * .35 : .8 + r.nextDouble() * .25,
          tone: .35 + r.nextDouble() * .65,
          width: .45 + r.nextDouble() * .7,
          alpha: .35 + r.nextDouble() * .55,
        ),
    ];
  }();

  ui.Image _image(void Function(Canvas) paint) {
    final rec = ui.PictureRecorder(), c = Canvas(rec), px = max(1, (size * ratio).ceil());
    c
      ..scale(ratio)
      ..translate(half, half);
    paint(c);
    final picture = rec.endRecording(), image = picture.toImageSync(px, px);
    picture.dispose();
    return image;
  }

  void draw(Canvas canvas, ui.Image image, double scale) => canvas.drawImageRect(
      image, Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()), Rect.fromCenter(center: Offset.zero, width: size * scale, height: size * scale), Paint()..filterQuality = FilterQuality.medium);

  /// A round edge that ran a little into the paper.
  static Path blot(double radius, double amount, int seed) {
    const n = 180;
    final r = Random(seed), rough = [for (var i = 0; i < n; i++) r.nextDouble()];
    final p = [
      for (var i = 0; i < n; i++)
        () {
          final a = i / n * 2 * pi;
          final wave = .034 * sin(3 * a + seed) + .021 * sin(7 * a - seed) + .012 * sin(11 * a + seed * 2);
          final k = 1 + amount * (wave + .022 * ((rough[(i + n - 1) % n] + rough[i] * 2 + rough[(i + 1) % n]) / 4 - .5));
          return Offset(cos(a), sin(a)) * radius * k;
        }(),
    ];
    final first = (p.first + p.last) / 2, path = Path()..moveTo(first.dx, first.dy);
    for (var i = 0; i < n; i++) {
      final mid = (p[i] + p[(i + 1) % n]) / 2;
      path.quadraticBezierTo(p[i].dx, p[i].dy, mid.dx, mid.dy);
    }
    return path..close();
  }

  void _paintRing(Canvas c) {
    final leaf = Path()
      ..fillType = PathFillType.evenOdd
      ..addPath(blot(outer, .42, 9), Offset.zero)
      ..addPath(blot(inner, .3, 8), Offset.zero);
    c.drawPath(
      leaf,
      Paint()
        ..shader = ui.Gradient.radial(Offset.zero, outer * 1.02, [
          Color.lerp(look.gold, look.deep, .55)!,
          Color.lerp(look.gold, look.deep, .15)!,
          Color.lerp(look.gold, look.light, .22)!,
          look.gold,
          Color.lerp(look.gold, look.deep, .3)!,
        ], [
          for (final k in const [0.0, .18, .55, .85, 1.0]) (inner + (outer - inner) * k) / (outer * 1.02),
        ]),
    );
    // Leaf is laid in sheets; each one takes the light a little differently.
    final r = Random(61), all = Rect.fromCircle(center: Offset.zero, radius: outer * 1.2);
    c
      ..save()
      ..clipPath(leaf);
    for (var a = _start - 2; a < _start + _sweep + 2; a += 7 + r.nextDouble() * 9) {
      final light = r.nextBool();
      c.drawArc(all, _rad(a), _rad(6 + r.nextDouble() * 10), true, Paint()..color = (light ? look.light : look.deep).withValues(alpha: light ? .05 + r.nextDouble() * .1 : .06 + r.nextDouble() * .12));
    }
    c.restore();
    final count = (outer * 5.2).clamp(600, 1800).round();
    for (var i = 0; i < count; i++) {
      final a = _rad(_start + _sweep * (i + r.nextDouble()) / count), way = Offset(cos(a), sin(a)), over = r.nextDouble() < .04;
      c.drawLine(
        way * (inner + band * (over ? -.03 + r.nextDouble() * .06 : r.nextDouble() * .2)),
        way * (inner + band * (over ? 1 + r.nextDouble() * .035 : .75 + r.nextDouble() * .25)),
        Paint()
          ..strokeWidth = .5 + r.nextDouble() * .8
          ..color = look.tone(r.nextDouble() < .3 ? r.nextDouble() * .35 : .45 + r.nextDouble() * .55).withValues(alpha: .3 + r.nextDouble() * .4),
      );
    }
    for (var i = 0; i < band * 20; i++) {
      final a = _rad(_start + r.nextDouble() * _sweep), d = inner + r.nextDouble() * band;
      c.drawRect(Rect.fromCenter(center: Offset(cos(a), sin(a)) * d, width: 1, height: 1), Paint()..color = (r.nextBool() ? look.light : look.deep).withValues(alpha: .5));
    }
    // Both ends are torn, not cut: gaps between the strokes, denser towards the edge.
    for (var i = 0; i < 150; i++) {
      final tear = (over + 5) * pow(r.nextDouble(), 1.6), a = _rad(i.isEven ? _start - over + tear : _start + _sweep + over - tear), way = Offset(cos(a), sin(a));
      c.drawLine(
          way * (inner - band * .1),
          way * (outer + band * .15),
          Paint()
            ..blendMode = BlendMode.dstOut
            ..strokeWidth = .5 + r.nextDouble() * 1.1
            ..color = const Color(0xFF000000).withValues(alpha: .5 + r.nextDouble() * .5));
    }
  }

  void _paintMoon(Canvas c) {
    final m = moonRadius, r = Random(33);
    // Ink feathers into the paper: thin washes, each a little further out.
    for (var i = 4; i >= 1; i--) {
      c.drawPath(blot(m * (1 + .012 * i), .5 + .08 * i, 5 + i), Paint()..color = look.ink.withValues(alpha: .07 + (4 - i) * .03));
    }
    c
      ..save()
      ..clipPath(blot(m, .5, 5))
      ..drawCircle(Offset.zero, m * 1.12, Paint()..color = look.core);
    for (var i = 0; i < 90; i++) {
      final a = r.nextDouble() * 2 * pi, d = sqrt(r.nextDouble()) * m * .95, spot = m * (.06 + r.nextDouble() * .3), at = Offset(cos(a), sin(a)) * d, dark = r.nextDouble() < .62;
      final colour = dark ? look.ink.withValues(alpha: .28 + r.nextDouble() * .3) : Color.lerp(look.core, const Color(0xFFFFFFFF), .18)!.withValues(alpha: .18 + r.nextDouble() * .16);
      c.drawCircle(at, spot, Paint()..shader = ui.Gradient.radial(at, spot, [colour, colour.withValues(alpha: 0)]));
    }
    c.drawCircle(Offset.zero, m * 1.12,
        Paint()..shader = ui.Gradient.radial(Offset.zero, m * 1.02, [look.ink.withValues(alpha: .25), look.ink.withValues(alpha: .4), look.ink.withValues(alpha: .7), look.ink.withValues(alpha: .97)], const [0, .44, .78, 1]));
    for (var i = 0; i < m * m / 9; i++) {
      final a = r.nextDouble() * 2 * pi, d = sqrt(r.nextDouble()) * m;
      c.drawRect(Rect.fromCenter(center: Offset(cos(a), sin(a)) * d, width: 1, height: 1), Paint()..color = r.nextDouble() < .55 ? const Color(0x0BFFFFFF) : look.ink.withValues(alpha: .3));
    }
    c.restore();
    // Light where the leaf meets the moon: brightest at the top, gone at the sides.
    c.drawCircle(
        Offset.zero,
        m * 1.01,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = m * .045
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, m * .025)
          ..shader = ui.Gradient.linear(Offset(0, -m), Offset(0, -m * .1), [look.light.withValues(alpha: .75), look.gold.withValues(alpha: 0)]));
  }
}

class _LotusPainter extends CustomPainter {
  _LotusPainter({required this.art, required Listenable repaint, required this.intro, required this.value, required this.end, required this.track}) : super(repaint: repaint);
  final _Art art;
  final Animation<double> intro, end;
  final double Function() value;
  final Color track;

  static final _flakes = () {
    final r = Random(88);
    return [
      for (var i = 0; i < 150; i++)
        (
          angle: _rad(_start + r.nextDouble() * _sweep),
          at: r.nextDouble(),
          side: (r.nextDouble() - .5) * 18,
          up: 22 + r.nextDouble() * 50,
          turn: r.nextDouble() * pi,
          spin: (r.nextDouble() - .5) * 4,
          size: 1.5 + r.nextDouble() * r.nextDouble() * 5,
          life: 1.4 + r.nextDouble() * 1.4,
          wait: .9 + r.nextDouble() * .5,
          tone: r.nextDouble(),
        ),
    ];
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final look = art.look, v = value(), open = intro.value, m = art.moonRadius, seconds = end.value * 4.2;
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2);

    // Where the gold will lie.
    canvas.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: (art.outer + art.inner) / 2),
        _rad(_start),
        _rad(_sweep),
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = art.band * .86
          ..color = track);

    if (v > 0) _gold(canvas, look, v, seconds);

    final ink = 1 - pow(1 - _stage(open, 0, .62), 4).toDouble();
    if (ink > 0) art.draw(canvas, art.moon, ink);

    // The stem comes up from the edge of the moon, the bud on top of it.
    final foot = m * .78, stem = Curves.easeOutCubic.transform(_stage(open, .3, .7));
    if (stem > 0) {
      canvas.drawLine(
          Offset(0, m * .97),
          Offset(0, m * .97 - (m * .97 - foot) * stem),
          Paint()
            ..strokeWidth = max(1.4, m * .022)
            ..strokeCap = StrokeCap.round
            ..shader = ui.Gradient.linear(Offset(0, foot), Offset(0, m), [look.light, look.deep]));
    }
    final rise = _back(_stage(open, .5, 1)) * (.66 + .34 * v);
    if (rise > 0) {
      canvas.drawCircle(Offset(0, foot - m * .3), m * .55,
          Paint()..shader = ui.Gradient.radial(Offset(0, foot - m * .3), m * .55, [const Color(0xFFFFF6F0).withValues(alpha: .2 * rise.clamp(0, 1)), const Color(0x00FFF6F0)]));
      canvas
        ..save()
        ..translate(0, foot);
      _paintFlower(canvas, look, m * .0084 * rise, .06 + .94 * pow(v, 1.35));
      canvas.restore();
    }
    if (seconds > 0) _lift(canvas, look, seconds);
    canvas.restore();
  }

  void _gold(Canvas canvas, LotusLook look, double v, double seconds) {
    final all = Rect.fromCircle(center: Offset.zero, radius: art.half * 1.3), lead = _start + max(9, _sweep * v);
    // The last word closes the ring; until then the brush runs dry at the edge.
    final dry = 1 - _stage(v, .9, 1), solid = lead - 12 * dry + _Art.over * (1 - dry);
    canvas.saveLayer(all, Paint());
    if (solid > _start) {
      canvas
        ..save()
        ..clipPath(Path()
          ..moveTo(0, 0)
          ..arcTo(all, _rad(_start - _Art.over), _rad(solid - _start + _Art.over), false)
          ..close());
      art.draw(canvas, art.ring, 1);
      canvas.restore();
      final fade = min(10.0, solid - _start) * dry;
      for (var i = 0; i < 8 && fade > 0; i++) {
        canvas.drawArc(
            all,
            _rad(solid - fade + fade * i / 8),
            _rad(fade / 8 + .25),
            true,
            Paint()
              ..blendMode = BlendMode.dstOut
              ..color = const Color(0xFF000000).withValues(alpha: Curves.easeInOutCubic.transform((i + 1) / 8)));
      }
    }
    for (final ray in art.rays) {
      if (ray.angle < lead - 26 || ray.angle > lead) continue;
      final k = (ray.angle - lead + 26) / 26, a = _rad(ray.angle), way = Offset(cos(a), sin(a));
      canvas.drawLine(
          way * (art.inner + ray.from * art.band),
          way * (art.inner + ray.to * art.band * (1 - k * .3)),
          Paint()
            ..strokeWidth = ray.width
            ..strokeCap = StrokeCap.round
            ..color = look.tone(ray.tone).withValues(alpha: ray.alpha * (1 - k * .7) * dry));
    }
    // Light from the top right, only where gold is.
    const light = -1.05;
    final way = Offset(cos(light), sin(light)) * art.outer, across = Offset(-way.dy, way.dx);
    canvas.drawRect(
        all,
        Paint()
          ..blendMode = BlendMode.srcATop
          ..shader = ui.Gradient.linear(-way, way, [const Color(0x5C281804), const Color(0x00281804), look.light.withValues(alpha: 0), look.light.withValues(alpha: .5)], const [0, .5, .5, 1]));
    canvas.drawRect(
        all,
        Paint()
          ..blendMode = BlendMode.srcATop
          ..shader = ui.Gradient.linear(-across, across, const [Color(0x00FFFAE6), Color(0x4DFFFAE6), Color(0x00FFFAE6)], const [.34, .5, .66]));
    // The light that runs round once when the day is full.
    if (seconds > 0 && seconds < 1.1) {
      final t = seconds / 1.1, at = _start + (_sweep + 30) * Curves.easeInOutSine.transform(t);
      for (var i = 0; i < 14; i++) {
        canvas.drawArc(
            all,
            _rad(at - i * 3.4),
            _rad(3.8),
            true,
            Paint()
              ..blendMode = BlendMode.srcATop
              ..color = const Color(0xFFFFFCEC).withValues(alpha: .85 * (1 - i / 14) * sin(pi * min(1, t * 1.02))));
      }
    }
    canvas.restore();
  }

  /// Gold leaf lifting off the ring.
  void _lift(Canvas canvas, LotusLook look, double seconds) {
    for (final f in _flakes) {
      final t = seconds - f.wait;
      if (t <= 0 || t >= f.life) continue;
      final k = t / f.life, from = Offset(cos(f.angle), sin(f.angle)) * (art.inner + art.band * f.at);
      canvas
        ..save()
        ..translate(from.dx + f.side * t + sin(t * 2.8 + f.turn * 3) * 5, from.dy - f.up * t - 13 * t * t)
        ..rotate(f.turn + f.spin * t)
        ..drawRect(Rect.fromCenter(center: Offset.zero, width: f.size, height: f.size * .6), Paint()..color = look.tone(f.tone).withValues(alpha: (k < .15 ? k / .15 : 1 - _stage(k, .55, 1)) * .95))
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_LotusPainter o) => o.art != art || o.track != track;
}

/// One day of the week: a gold coin with a lotus when the goal was met, a gold arc for a part of it.
class LotusDay extends StatelessWidget {
  const LotusDay({super.key, required this.value, required this.size, this.ahead = false});
  final double value, size;
  final bool ahead;
  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _DayPainter(value, ahead, LotusLook.of(context), Ice.of(context)));
}

class _DayPainter extends CustomPainter {
  _DayPainter(this.value, this.ahead, this.look, this.ice);
  final double value;
  final bool ahead;
  final LotusLook look;
  final Ice ice;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2, box = Rect.fromCircle(center: Offset.zero, radius: r - 1.75);
    canvas
      ..save()
      ..translate(r, r);
    if (value >= 1) {
      canvas.drawCircle(Offset.zero, r, Paint()..shader = ui.Gradient.linear(Offset(r * .5, -r), Offset(-r * .5, r), [look.light, look.gold, look.deep], const [0, .55, 1]));
      canvas.drawCircle(Offset.zero, r * .8, Paint()..color = look.ink);
      canvas.translate(0, r * .42);
      _paintFlower(canvas, look, r * .0098, 1);
    } else {
      final line = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = ahead ? 1.5 : 3.5;
      canvas.drawOval(box, line..color = ice.ink.withValues(alpha: ahead ? .16 : .1));
      if (value > 0) canvas.drawArc(box, -pi / 2, 2 * pi * value, false, line..color = ice.dark ? look.gold : const Color(0xFFA97F1C));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_DayPainter o) => o.value != value || o.ahead != ahead || o.look != look || o.ice != ice;
}
