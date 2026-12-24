import 'dart:math';

import 'package:flutter/widgets.dart';

import 'motion.dart';
import 'parts.dart';
import 'theme.dart';

/// Playful Family.co-inspired animated mascot sprite:
/// gently floats, breathes, and pops with a spring squish when tapped.
class MascotFloat extends StatefulWidget {
  const MascotFloat({
    super.key,
    required this.asset,
    this.size = 96,
    this.bob = 5.0,
    this.tilt = 0.045,
    this.interactive = true,
  });

  final String asset;
  final double size, bob, tilt;
  final bool interactive;

  static const guide = 'assets/art/mascot_guide.png';
  static const trophy = 'assets/art/mascot_trophy.png';

  @override
  State<MascotFloat> createState() => _MascotFloatState();
}

class _MascotFloatState extends State<MascotFloat> with TickerProviderStateMixin {
  late final _loop = AnimationController(vsync: this, duration: const Duration(milliseconds: 3600));
  late final _pop = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (!calm(context)) {
      _loop.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _loop.dispose();
    _pop.dispose();
    super.dispose();
  }

  void _bounce() {
    if (!widget.interactive || calm(context)) return;
    _pop.forward(from: 0);
    _loop.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final child = ExcludeSemantics(
      child: Image.asset(
        widget.asset,
        width: widget.size,
        height: widget.size,
        fit: BoxFit.contain,
        gaplessPlayback: true,
        filterQuality: FilterQuality.medium,
      ),
    );
    final animated = AnimatedBuilder(
      animation: Listenable.merge([_loop, _pop]),
      builder: (_, inner) {
        final v = _loop.value;
        // Two lively sine float cycles that gently settle at 0% idle CPU
        final env = sin(v * pi);
        final t = v * 4 * pi;
        final dy = sin(t) * widget.bob * env;
        final angle = sin(t + 0.6) * widget.tilt * env;
        final p = _pop.value;
        // Squash-and-stretch spring bounce on tap
        final scaleX = p == 0 ? 1.0 : 1.0 + sin(p * pi * 2) * 0.14 * (1 - p);
        final scaleY = p == 0 ? 1.0 : 1.0 - sin(p * pi * 2) * 0.11 * (1 - p);
        final hop = p == 0 ? 0.0 : -sin(p * pi) * 10.0;
        return Transform.translate(
          offset: Offset(0, dy + hop),
          child: Transform.rotate(
            angle: angle,
            child: Transform.scale(scaleX: scaleX, scaleY: scaleY, child: inner),
          ),
        );
      },
      child: child,
    );
    if (!widget.interactive) return animated;
    return GestureDetector(
      excludeFromSemantics: true,
      behavior: HitTestBehavior.translucent,
      onTap: _bounce,
      child: animated,
    );
  }
}

/// Floating playful geometric Family-style doodles (4-point sparkles, stars,
/// pastel coins, mini clouds, hearts) drifting softly behind cards and banners.
class FamilyDoodleField extends StatefulWidget {
  const FamilyDoodleField({
    super.key,
    this.seed = 11,
    this.count = 10,
    this.opacity = 0.9,
    this.bright = false,
  });

  final int seed, count;
  final double opacity;
  final bool bright;

  @override
  State<FamilyDoodleField> createState() => _FamilyDoodleFieldState();
}

class _FamilyDoodleFieldState extends State<FamilyDoodleField> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 3800));
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (calm(context)) {
      _c.value = 0.25;
    } else {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: ExcludeSemantics(
          child: RepaintBoundary(
            child: CustomPaint(
              size: Size.infinite,
              painter: _DoodlePainter(
                time: _c,
                seed: widget.seed,
                count: widget.count,
                opacity: widget.opacity,
                bright: widget.bright,
              ),
            ),
          ),
        ),
      );
}

class _DoodlePainter extends CustomPainter {
  _DoodlePainter({required this.time, required this.seed, required this.count, required this.opacity, required this.bright}) : super(repaint: time);
  final Animation<double> time;
  final int seed, count;
  final double opacity;
  final bool bright;

  static const _palette = [
    Color(0xFF74B9FF), // sky blue
    Color(0xFF56CF8E), // mint green
    Color(0xFFFF7034), // coral orange
    Color(0xFFFFCF54), // butter gold
    Color(0xFFA78BFA), // soft lavender
    Color(0xFFFF7EB3), // pastel pink
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final rng = Random(seed);
    final t = time.value * 2 * pi;
    for (var i = 0; i < count; i++) {
      // Keep doodles mostly near left/right margins so center text stays super legible
      final side = i.isEven ? rng.nextDouble() * 0.24 : 0.76 + rng.nextDouble() * 0.24;
      final baseX = side * size.width;
      final baseY = (0.14 + rng.nextDouble() * 0.72) * size.height;
      final phase = rng.nextDouble() * 2 * pi;
      final radius = 5.0 + rng.nextDouble() * 6.0;
      final kind = i % 4; // 0: 4-pt sparkle, 1: coin dot, 2: mini flower, 3: tiny heart
      final color = _palette[i % _palette.length].withValues(alpha: (bright ? 0.92 : 0.72) * opacity);

      final dx = cos(t + phase) * 4.5;
      final dy = sin(t + phase * 1.3) * 6.0;
      final rot = sin(t + phase) * 0.22;

      canvas.save();
      canvas.translate(baseX + dx, baseY + dy);
      canvas.rotate(rot);
      final paint = Paint()..color = color;

      switch (kind) {
        case 0: // 4-point sparkle
          final p = Path()
            ..moveTo(0, -radius)
            ..quadraticBezierTo(0, 0, radius, 0)
            ..quadraticBezierTo(0, 0, 0, radius)
            ..quadraticBezierTo(0, 0, -radius, 0)
            ..quadraticBezierTo(0, 0, 0, -radius)
            ..close();
          canvas.drawPath(p, paint);
        case 1: // Coin circle with tiny highlight
          canvas.drawCircle(Offset.zero, radius * 0.65, paint);
          canvas.drawCircle(Offset(-radius * 0.18, -radius * 0.18), radius * 0.18, Paint()..color = const Color(0x66FFFFFF));
        case 2: // 4-petal mini flower
          for (var k = 0; k < 4; k++) {
            final a = k * pi / 2;
            canvas.drawCircle(Offset(cos(a) * radius * 0.48, sin(a) * radius * 0.48), radius * 0.36, paint);
          }
          canvas.drawCircle(Offset.zero, radius * 0.26, Paint()..color = const Color(0xFFFFD86B));
        default: // Tiny rounded heart / pill dot
          final r = radius * 0.55;
          final p = Path()
            ..moveTo(0, r)
            ..cubicTo(-r * 1.6, 0, -r * 1.1, -r * 1.3, 0, -r * 0.35)
            ..cubicTo(r * 1.1, -r * 1.3, r * 1.6, 0, 0, r)
            ..close();
          canvas.drawPath(p, paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_DoodlePainter o) => o.seed != seed || o.count != count || o.opacity != opacity || o.bright != bright;
}

/// Cute vector Family.co-style character avatars that users can pick for their Profile!
class CharacterAvatarPainter extends CustomPainter {
  const CharacterAvatarPainter(this.kind);
  final int kind; // 0: Blue Cloud, 1: Mint Bean, 2: Orange Flower, 3: Gold Triangle

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final bgColors = [
      [const Color(0xFFE7F3FF), const Color(0xFFCDE5FF)],
      [const Color(0xFFE4FAF0), const Color(0xFFC2F0DB)],
      [const Color(0xFFFFEFE6), const Color(0xFFFFD5BF)],
      [const Color(0xFFFFF7DD), const Color(0xFFFFE69E)],
    ][kind % 4];
    final rect = Offset.zero & size;
    canvas.drawCircle(
      Offset(s / 2, s / 2),
      s / 2,
      Paint()..shader = LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: bgColors).createShader(rect),
    );

    final c = Offset(s / 2, s / 2);
    switch (kind % 4) {
      case 0: // Blue scalloped cloud buddy
        final p = Paint()..color = const Color(0xFF6DB7FF);
        for (var i = 0; i < 6; i++) {
          final a = i * pi / 3;
          canvas.drawCircle(c + Offset(cos(a) * s * 0.16, sin(a) * s * 0.16), s * 0.17, p);
        }
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: c, width: s * 0.42, height: s * 0.42), Radius.circular(s * 0.12)), Paint()..color = const Color(0xFF54A4FA));
      case 1: // Mint green happy bean buddy
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromCenter(center: c + Offset(0, s * 0.02), width: s * 0.62, height: s * 0.46), Radius.circular(s * 0.23)),
          Paint()..color = const Color(0xFF4DC989),
        );
        // Little butter crown tuft
        canvas.drawCircle(c + Offset(0, -s * 0.24), s * 0.08, Paint()..color = const Color(0xFFFFD25A));
      case 2: // Coral orange fluffy flower buddy
        final p = Paint()..color = const Color(0xFFFF6933);
        for (var i = 0; i < 7; i++) {
          final a = i * 2 * pi / 7;
          canvas.drawCircle(c + Offset(cos(a) * s * 0.17, sin(a) * s * 0.17), s * 0.16, p);
        }
        canvas.drawCircle(c, s * 0.2, p);
      default: // Golden yellow rounded triangle pal
        final path = Path()
          ..moveTo(c.dx, c.dy - s * 0.28)
          ..quadraticBezierTo(c.dx + s * 0.28, c.dy + s * 0.18, c.dx + s * 0.24, c.dy + s * 0.24)
          ..quadraticBezierTo(c.dx, c.dy + s * 0.30, c.dx - s * 0.24, c.dy + s * 0.24)
          ..quadraticBezierTo(c.dx - s * 0.28, c.dy + s * 0.18, c.dx, c.dy - s * 0.28)
          ..close();
        canvas.drawPath(path, Paint()..color = const Color(0xFFFFCA42));
    }

    // Cute Family-style eyes + tiny happy smile
    final eyePaint = Paint()..color = const Color(0xFF1A2233);
    final eyeY = c.dy + (kind % 4 == 3 ? s * 0.04 : -s * 0.01);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(c.dx - s * 0.085, eyeY), width: s * 0.055, height: s * 0.085), Radius.circular(s * 0.03)), eyePaint);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(c.dx + s * 0.085, eyeY), width: s * 0.055, height: s * 0.085), Radius.circular(s * 0.03)), eyePaint);
    final smile = Path()
      ..moveTo(c.dx - s * 0.055, eyeY + s * 0.08)
      ..quadraticBezierTo(c.dx, eyeY + s * 0.135, c.dx + s * 0.055, eyeY + s * 0.08);
    canvas.drawPath(
      smile,
      Paint()
        ..color = const Color(0xFF1A2233)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.032
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(CharacterAvatarPainter o) => o.kind != kind;
}

/// Interactive floating mini companion chip shown on Home & Achievement screens.
class MascotTipCard extends StatelessWidget {
  const MascotTipCard({super.key, required this.title, required this.subtitle, this.onTap, this.asset = MascotFloat.guide});
  final String title, subtitle, asset;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ice = Ice.of(context);
    final inner = Stack(children: [
      const Positioned.fill(child: FamilyDoodleField(seed: 23, count: 6, opacity: 0.55)),
      Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 16, 12),
        child: Row(spacing: 12, children: [
          MascotFloat(asset: asset, size: 58, bob: 3.5),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 2, children: [
              Text(title, style: T.headline.on(ice.ink)),
              Text(subtitle, style: T.note.on(ice.ink2)),
            ]),
          ),
        ]),
      ),
    ]);
    return Frost(
      radius: 24,
      child: onTap == null ? inner : Tap(onTap: onTap, label: '$title, $subtitle', shrink: false, radius: 24, child: inner),
    );
  }
}
