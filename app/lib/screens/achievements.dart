import 'dart:async';
import 'dart:math';

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';

import '../logic/achievements.dart';
import '../ui/l10n.dart';
import '../ui/mascot.dart';
import '../ui/motion.dart';
import '../ui/parts.dart';
import '../ui/theme.dart';

/// Root-level animated overlay that celebrates newly unlocked achievements
/// with a spring-in glass banner, bouncing trophy mascot, glowing starburst,
/// and bursting pastel confetti particles.
class AchievementUnlockOverlay extends StatefulWidget {
  const AchievementUnlockOverlay({super.key});

  @override
  State<AchievementUnlockOverlay> createState() => _AchievementUnlockOverlayState();
}

class _AchievementUnlockOverlayState extends State<AchievementUnlockOverlay> with TickerProviderStateMixin {
  late final _enter = AnimationController(vsync: this, duration: const Duration(milliseconds: 520));
  late final _burst = AnimationController(vsync: this, duration: const Duration(milliseconds: 1650));
  Timer? _autoHide;
  String? _shownId;

  @override
  void dispose() {
    _autoHide?.cancel();
    _enter.dispose();
    _burst.dispose();
    super.dispose();
  }

  void _dismiss() {
    _autoHide?.cancel();
    if (!mounted) return;
    Scope.read(context).dismissAchievement();
  }

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context);
    final active = s.activeAchievement;
    if (active == null) {
      _shownId = null;
      _autoHide?.cancel();
      return const SizedBox.shrink();
    }

    if (_shownId != active.id) {
      _shownId = active.id;
      _autoHide?.cancel();
      if (calm(context)) {
        _enter.value = 1;
        _burst.value = 1;
      } else {
        _enter.forward(from: 0);
        _burst.forward(from: 0);
      }
      _autoHide = Timer(const Duration(milliseconds: 4200), _dismiss);
    }

    final ice = Ice.of(context), en = L.en(context), safe = MediaQuery.paddingOf(context);
    return Positioned.fill(
      child: Stack(children: [
        // Bursting Family-style pastel confetti + starburst rays behind the banner
        IgnorePointer(
          child: RepaintBoundary(
            child: CustomPaint(
              size: Size.infinite,
              painter: _AchievementBurstPainter(progress: _burst, accent: active.accent),
            ),
          ),
        ),
        Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, safe.top + 66, 16, 0),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: AnimatedBuilder(
                animation: _enter,
                builder: (_, child) {
                  final v = Curves.easeOutBack.transform(_enter.value.clamp(0.0, 1.0));
                  final op = Curves.easeOut.transform((_enter.value * 1.6).clamp(0.0, 1.0));
                  return Opacity(
                    opacity: op,
                    child: Transform.translate(
                      offset: Offset(0, -64 * (1 - v)),
                      child: Transform.scale(scale: 0.88 + 0.12 * v, child: child),
                    ),
                  );
                },
                child: Semantics(
                  liveRegion: true,
                  label: '${L.t(context, 'Başarım açıldı', 'Achievement unlocked')}: ${active.title(en)}',
                  child: Tap(
                    onTap: _dismiss,
                    radius: 28,
                    child: Glass(
                      color: ice.sheet,
                      radius: BorderRadius.circular(28),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(color: active.accent.withValues(alpha: 0.45), width: 1.5),
                        ),
                        padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
                        child: Row(spacing: 12, children: [
                          // Glowing medal + mini trophy mascot
                          Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
                            Container(
                              width: 58,
                              height: 58,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [active.accentSoft, active.accent],
                                ),
                                boxShadow: [BoxShadow(color: active.accent.withValues(alpha: 0.35), blurRadius: 16, offset: const Offset(0, 6))],
                              ),
                              child: Icon(active.icon, size: 28, color: const Color(0xFFFFFFFF)),
                            ),
                            Positioned(
                              right: -10,
                              bottom: -8,
                              child: MascotFloat(asset: MascotFloat.trophy, size: 34, bob: 2.5, interactive: false),
                            ),
                          ]),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, spacing: 2, children: [
                              Wrap(spacing: 6, runSpacing: 2, crossAxisAlignment: WrapCrossAlignment.center, children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: active.accent.withValues(alpha: ice.dark ? 0.28 : 0.14),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    L.t(context, 'BAŞARIM AÇILDI', 'ACHIEVEMENT UNLOCKED'),
                                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 0.6, color: active.accent),
                                  ),
                                ),
                                Text(active.xpTag, style: T.note.bold.on(active.accent)),
                              ]),
                              Text(active.title(en), style: T.headline.on(ice.ink)),
                              Text(active.desc(en), style: T.note.on(ice.ink2), maxLines: 2, overflow: TextOverflow.ellipsis),
                            ]),
                          ),
                          Icon(CupertinoIcons.xmark_circle_fill, size: 20, color: ice.ink3),
                        ]),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

class _AchievementBurstPainter extends CustomPainter {
  _AchievementBurstPainter({required this.progress, required this.accent}) : super(repaint: progress);
  final Animation<double> progress;
  final Color accent;

  static final _particles = () {
    final r = Random(99);
    const colors = [
      Color(0xFF74B9FF),
      Color(0xFF56CF8E),
      Color(0xFFFF7034),
      Color(0xFFFFCF54),
      Color(0xFFA78BFA),
      Color(0xFFFF7EB3),
    ];
    return [
      for (var i = 0; i < 34; i++)
        (
          angle: (i / 34) * 2 * pi + (r.nextDouble() - 0.5) * 0.25,
          dist: 70.0 + r.nextDouble() * 145.0,
          size: 4.5 + r.nextDouble() * 6.5,
          spin: (r.nextDouble() - 0.5) * 8.0,
          color: colors[i % colors.length],
          shape: i % 3, // 0: 4-pt star, 1: circle, 2: confetti pill
        ),
    ];
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    if (t <= 0 || t >= 1) return;
    final origin = Offset(size.width / 2, 110);
    final ease = Curves.easeOutCubic.transform(t);
    final fade = (1.0 - Curves.easeIn.transform(t)).clamp(0.0, 1.0);

    // Expanding soft radial glow ring
    final ringRadius = 40 + ease * 150;
    canvas.drawCircle(
      origin,
      ringRadius,
      Paint()
        ..color = accent.withValues(alpha: fade * 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6 * (1 - ease * 0.7),
    );

    for (final p in _particles) {
      final dx = cos(p.angle) * p.dist * ease;
      final dy = sin(p.angle) * p.dist * ease + (t * t) * 70; // gentle gravity arc
      canvas.save();
      canvas.translate(origin.dx + dx, origin.dy + dy);
      canvas.rotate(p.spin * t);
      final paint = Paint()..color = p.color.withValues(alpha: fade);
      if (p.shape == 0) {
        final r = p.size;
        final star = Path()
          ..moveTo(0, -r)
          ..quadraticBezierTo(0, 0, r, 0)
          ..quadraticBezierTo(0, 0, 0, r)
          ..quadraticBezierTo(0, 0, -r, 0)
          ..quadraticBezierTo(0, 0, 0, -r)
          ..close();
        canvas.drawPath(star, paint);
      } else if (p.shape == 1) {
        canvas.drawCircle(Offset.zero, p.size * 0.55, paint);
      } else {
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: p.size * 1.4, height: p.size * 0.65), Radius.circular(p.size * 0.3)), paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_AchievementBurstPainter o) => o.accent != accent;
}

/// Full achievements gallery showing unlocked medals, live progress bars,
/// animated trophy mascot, and interactive celebration replay.
class AchievementsPage extends StatefulWidget {
  const AchievementsPage({super.key});
  @override
  State<AchievementsPage> createState() => _AchievementsPageState();
}

class _AchievementsPageState extends State<AchievementsPage> {
  int _filter = 0; // 0: All, 1: Unlocked, 2: Locked

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context), ice = Ice.of(context), en = L.en(context);
    final all = s.achievements;
    final unlocked = all.where((a) => a.earned).toList();
    final shown = switch (_filter) {
      1 => unlocked,
      2 => all.where((a) => !a.earned).toList(),
      _ => all,
    };

    return SubPage(
      title: L.t(context, 'Başarımlar', 'Achievements'),
      children: [
        // Hero celebration summary card with animated Family trophy buddies
        Frost(
          radius: 28,
          child: Stack(children: [
            const Positioned.fill(child: FamilyDoodleField(seed: 77, count: 10, opacity: 0.65)),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 14, children: [
                Row(spacing: 14, children: [
                  const MascotFloat(asset: MascotFloat.trophy, size: 84, bob: 4.5),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 4, children: [
                      Text(
                        '${unlocked.length} / ${all.length}',
                        style: T.large.on(ice.ink),
                      ),
                      Text(
                        L.t(context, 'başarım kilidi açıldı', 'achievements unlocked'),
                        style: T.sub.bold.on(ice.ink2),
                      ),
                      const SizedBox(height: 4),
                      ProgressBar(
                        value: all.isEmpty ? 0 : unlocked.length / all.length,
                        label: '${unlocked.length} / ${all.length}',
                      ),
                    ]),
                  ),
                ]),
                GlassButton(
                  L.t(context, 'Başarım animasyonunu dene', 'Preview unlock animation'),
                  icon: CupertinoIcons.sparkles,
                  onTap: () {
                    final sample = unlocked.isNotEmpty ? unlocked.first.def : all.first.def;
                    s.previewAchievement(sample);
                  },
                ),
              ]),
            ),
          ]),
        ),
        // Filter segmented bar
        Frost(
          padding: const EdgeInsets.all(5),
          child: Row(children: [
            for (final (i, label) in [
              (0, L.t(context, 'Tümü', 'All')),
              (1, L.t(context, 'Kazanılan', 'Unlocked')),
              (2, L.t(context, 'Kilitli', 'Locked')),
            ])
              Expanded(
                child: Tap(
                  onTap: () => setState(() => _filter = i),
                  selected: _filter == i,
                  radius: 21,
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 42),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: _filter == i ? Ice.button : null, borderRadius: BorderRadius.circular(21)),
                    child: Text(label, style: T.sub.bold.on(_filter == i ? const Color(0xFFFFFFFF) : ice.ink)),
                  ),
                ),
              ),
          ]),
        ),
        if (shown.isEmpty)
          Frost(
            padding: const EdgeInsets.all(22),
            child: Text(
              _filter == 1
                  ? L.t(context, 'Henüz açılan başarım yok. İlk kelimeni çalışınca burada parlayacak!', 'No achievements unlocked yet. Study your first word to earn one!')
                  : L.t(context, 'Tüm başarımları açtın! Harika iş.', 'You unlocked every single achievement!'),
              textAlign: TextAlign.center,
              style: T.body.on(ice.ink2),
            ),
          )
        else
          LayoutBuilder(builder: (_, box) {
            final cols = box.maxWidth >= 520 ? 3 : 2;
            final rows = <Widget>[];
            for (var i = 0; i < shown.length; i += cols) {
              rows.add(
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 12,
                  children: [
                    for (var j = 0; j < cols; j++)
                      Expanded(
                        child: i + j < shown.length ? _AchievementCard(shown[i + j], en: en) : const SizedBox.shrink(),
                      ),
                  ],
                ),
              );
            }
            return Column(spacing: 12, children: rows);
          }),
      ],
    );
  }
}

class _AchievementCard extends StatelessWidget {
  const _AchievementCard(this.state, {required this.en});
  final AchievementState state;
  final bool en;

  @override
  Widget build(BuildContext context) {
    final ice = Ice.of(context), d = state.def, earned = state.earned;
    return Tap(
      onTap: () => Scope.read(context).previewAchievement(d),
      radius: 24,
      child: Frost(
        radius: 24,
        padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.center, spacing: 8, children: [
          Container(
            width: 60,
            height: 60,
            decoration: earned
                ? BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [d.accentSoft, d.accent]),
                    boxShadow: [BoxShadow(color: d.accent.withValues(alpha: 0.3), blurRadius: 12, offset: const Offset(0, 5))],
                  )
                : BoxDecoration(shape: BoxShape.circle, color: ice.fill),
            child: Icon(d.icon, size: 26, color: earned ? const Color(0xFFFFFFFF) : ice.ink3),
          ),
          Text(d.title(en), textAlign: TextAlign.center, style: T.headline.on(earned ? ice.ink : ice.ink2)),
          Text(d.desc(en), textAlign: TextAlign.center, style: T.note.on(ice.ink2), maxLines: 2, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          if (earned)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(color: d.accent.withValues(alpha: ice.dark ? 0.26 : 0.14), borderRadius: BorderRadius.circular(12)),
              child: Text(L.t(context, 'Açıldı · ${d.xpTag}', 'Earned · ${d.xpTag}'), style: T.note.bold.on(d.accent)),
            )
          else
            Column(spacing: 4, children: [
              ProgressBar(value: state.ratio, label: '${state.progress}/${d.target}'),
              Text('${state.progress} / ${d.target}', style: T.note.on(ice.ink2)),
            ]),
        ]),
      ),
    );
  }
}
