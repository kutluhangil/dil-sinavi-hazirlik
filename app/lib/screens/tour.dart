import 'dart:math';

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';

import '../ui/l10n.dart';
import '../ui/mascot.dart';
import '../ui/motion.dart';
import '../ui/parts.dart';
import '../ui/theme.dart';

/// Interactive coachmark pop-up tour shown once after onboarding (and replayable from Settings).
/// Switches between the real app tabs while explaining each area with crisp floating pop-up cards.
class AppTourOverlay extends StatefulWidget {
  const AppTourOverlay({
    super.key,
    required this.onSelectTab,
    required this.hasLeague,
    required this.onDone,
  });

  /// Switches the underlying Shell tab so the user sees the exact screen being introduced.
  final void Function(int tabIndex) onSelectTab;
  final bool hasLeague;
  final VoidCallback onDone;

  @override
  State<AppTourOverlay> createState() => _AppTourOverlayState();
}

class _AppTourOverlayState extends State<AppTourOverlay> {
  int _step = 0;

  // Map tour step -> tab index in Shell:
  // Tabs are [0: Today, 1: Cards (action), 2: Stats, (3: League if server), last: Profile]
  int _tabFor(int step) => switch (step) {
        0 => 0, // Bugün + Günlük Hedef
        1 => 0, // Kartlar & Alıştırmalar
        2 => 2, // Özet
        _ => widget.hasLeague ? 4 : 3, // Profil & Başarımlar
      };

  void _go(int next) {
    setState(() => _step = next);
    widget.onSelectTab(_tabFor(next));
  }

  void _finish() {
    widget.onSelectTab(0);
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final ice = Ice.of(context), safe = MediaQuery.paddingOf(context), size = MediaQuery.sizeOf(context), wide = isWide(context), short = size.height < 520;
    final steps = [
      (
        icon: CupertinoIcons.flame_fill,
        accent: const Color(0xFFF07A13),
        badge: L.t(context, '1 / 4 · Bugün', '1 / 4 · Today'),
        title: L.t(context, 'Günlük hedefin burada', 'Your daily goal lives here'),
        body: L.t(
          context,
          'Ortadaki halka gün içindeki ilerlemeni, sağ üstteki alev serini gösterir. Hazır olduğunda "Başla" ile ilk kart turunu açabilirsin.',
          'The center ring tracks your daily goal and the flame tracks your streak. Tap "Start" whenever you\'re ready for your first card round.',
        ),
        align: Alignment.bottomCenter,
        mascot: MascotFloat.guide,
      ),
      (
        icon: CupertinoIcons.rectangle_grid_2x2_fill,
        accent: const Color(0xFF2E7D6B),
        badge: L.t(context, '2 / 4 · Alıştırmalar', '2 / 4 · Practice'),
        title: L.t(context, 'Eşleştirme ve sınav soruları', 'Matching game & exam drills'),
        body: L.t(
          context,
          'Kartların altında zayıf kelimeler, eşleştirme oyunu, 10 soruluk sınav provası ve günün kelimesi seni bekliyor.',
          'Right below your ring you\'ll find weak words, the fast matching game, 10-question exam practice, and Word of the Day.',
        ),
        align: Alignment.topCenter,
        mascot: MascotFloat.guide,
      ),
      (
        icon: CupertinoIcons.chart_bar_fill,
        accent: Ice.button,
        badge: L.t(context, '3 / 4 · Özet', '3 / 4 · Summary'),
        title: L.t(context, 'Hafıza durumunu takip et', 'Track what actually sticks'),
        body: L.t(
          context,
          'Son 7 günlük çalışmanı, kaç kelimenin kalıcı hafızaya geçtiğini ve yaklaşan tekrarlarını Özet sekmesinde görebilirsin.',
          'See your 7-day pace, how many words reached long-term memory, and upcoming reviews in the Summary tab.',
        ),
        align: Alignment.bottomCenter,
        mascot: MascotFloat.guide,
      ),
      (
        icon: CupertinoIcons.person_crop_circle_fill,
        accent: const Color(0xFF6B4FC6),
        badge: L.t(context, '4 / 4 · Profil & Başarımlar', '4 / 4 · Profile & Badges'),
        title: L.t(context, 'Profilini ve rozetlerini keşfet', 'Make your profile yours'),
        body: L.t(
          context,
          'Bildiğin kelimelerin döküldüğünü izle, fotoğraf ekle, kişisel listeler oluştur, başarımları topla ve Ayarlar\'dan Türkçe / İngilizce dilini değiştir.',
          'Watch the words you know rain down, add a photo, build custom word lists, unlock animated achievements, and switch Turkish / English in Settings.',
        ),
        align: Alignment.bottomCenter,
        mascot: MascotFloat.trophy,
      ),
    ];

    final current = steps[_step];
    final last = _step == steps.length - 1;

    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: L.t(context, 'Uygulama tanıtımı', 'App tour'),
      child: Stack(children: [
        // Soft dimmed scrim letting the live screen shine through
        Positioned.fill(
          child: ColoredBox(color: Color.fromRGBO(8, 18, 36, ice.dark ? .56 : .42)),
        ),
        // Highlight beacon pulse near the relevant area
        Positioned.fill(
          child: IgnorePointer(
            child: _SpotlightBeacon(step: _step, wide: wide, safe: safe, hasLeague: widget.hasLeague),
          ),
        ),
        // Floating coachmark pop-up card
        Positioned.fill(
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                short ? 8 : (current.align == Alignment.topCenter ? 18 : 14),
                16,
                short ? 8 : (wide ? 20 : (current.align == Alignment.bottomCenter ? 92 : 20)),
              ),
              child: Align(
                alignment: wide || short ? Alignment.center : current.align,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: 440, maxHeight: max(180.0, size.height - safe.vertical - (short ? 16 : 112))),
                  child: AnimatedSwitcher(
                    duration: Duration(milliseconds: calm(context) ? 0 : 280),
                    switchInCurve: Curves.easeOutBack,
                    switchOutCurve: Curves.easeIn,
                    transitionBuilder: (child, anim) => FadeTransition(
                      opacity: anim,
                      child: ScaleTransition(
                        scale: Tween<double>(begin: 0.94, end: 1.0).animate(anim),
                        child: child,
                      ),
                    ),
                    child: Glass(
                      key: ValueKey(_step),
                      color: ice.sheet,
                      radius: BorderRadius.circular(28),
                      child: Stack(clipBehavior: Clip.none, children: [
                        const Positioned.fill(child: FamilyDoodleField(seed: 42, count: 8, opacity: 0.45)),
                        SingleChildScrollView(
                          padding: EdgeInsets.fromLTRB(18, short ? 12 : 16, 18, short ? 12 : 16),
                          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, spacing: short ? 8 : 11, children: [
                            Row(crossAxisAlignment: CrossAxisAlignment.center, spacing: 12, children: [
                              MascotFloat(asset: current.mascot, size: short ? 46 : 60, bob: 4),
                              Expanded(
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 3, children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: current.accent.withValues(alpha: ice.dark ? 0.24 : 0.14),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(mainAxisSize: MainAxisSize.min, spacing: 5, children: [
                                      Icon(current.icon, size: 13, color: current.accent),
                                      Flexible(child: Text(current.badge, style: T.note.bold.on(current.accent))),
                                    ]),
                                  ),
                                  Text(current.title, style: (short ? T.headline : T.title).on(ice.ink)),
                                ]),
                              ),
                            ]),
                            Text(current.body, style: T.sub.on(ice.ink2).copyWith(height: 1.38)),
                            // Progress dots + actions
                            Row(children: [
                              Row(spacing: 6, children: [
                                for (var i = 0; i < steps.length; i++)
                                  AnimatedContainer(
                                    duration: Duration(milliseconds: calm(context) ? 0 : 220),
                                    width: i == _step ? 22 : 7,
                                    height: 7,
                                    decoration: BoxDecoration(
                                      color: i == _step ? Ice.button : ice.ink3.withValues(alpha: 0.45),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                              ]),
                              const Spacer(),
                              Tap(
                                onTap: _finish,
                                radius: 14,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                  child: Text(L.t(context, 'Atla', 'Skip'), style: T.sub.bold.on(ice.ink2)),
                                ),
                              ),
                            ]),
                            Row(spacing: 10, children: [
                              if (_step > 0)
                                Expanded(
                                  child: GlassButton(
                                    L.t(context, 'Geri', 'Back'),
                                    onTap: () => _go(_step - 1),
                                  ),
                                ),
                              Expanded(
                                flex: 2,
                                child: PrimaryButton(
                                  last ? L.t(context, 'Hadi Başlayalım!', 'Let\'s Go!') : L.t(context, 'Sonraki', 'Next'),
                                  onTap: last ? _finish : () => _go(_step + 1),
                                ),
                              ),
                            ]),
                          ]),
                        ),
                      ]),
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

/// Subtle pulsing spotlight ring highlighting the active tab or screen zone during the tour.
class _SpotlightBeacon extends StatefulWidget {
  const _SpotlightBeacon({required this.step, required this.wide, required this.safe, required this.hasLeague});
  final int step;
  final bool wide, hasLeague;
  final EdgeInsets safe;
  @override
  State<_SpotlightBeacon> createState() => _SpotlightBeaconState();
}

class _SpotlightBeaconState extends State<_SpotlightBeacon> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));
  bool _running = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isCalm = calm(context);
    if (!isCalm && !_running) {
      _c.repeat();
      _running = true;
    } else if (isCalm && _running) {
      _c.stop();
      _running = false;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final totalTabs = widget.hasLeague ? 5 : 4;
    final Offset anchor;
    if (widget.wide) {
      anchor = Offset(size.width * 0.28, size.height * 0.34);
    } else {
      anchor = switch (widget.step) {
        0 => Offset(size.width * 0.5, widget.safe.top + 230),
        1 => Offset(size.width * 0.5, min(size.height - 180, widget.safe.top + 520)),
        2 => Offset(size.width * (2.5 / totalTabs), size.height - widget.safe.bottom - 42),
        _ => Offset(size.width * ((totalTabs - 0.5) / totalTabs), size.height - widget.safe.bottom - 42),
      };
    }

    return AnimatedBuilder(
      animation: _c,
      builder: (_, _) {
        final v = _running ? _c.value : 0.35;
        final r = 24.0 + v * 26.0;
        final alpha = (1.0 - v) * 0.55;
        return CustomPaint(
          size: Size.infinite,
          painter: _BeaconPainter(anchor, r, alpha),
        );
      },
    );
  }
}

class _BeaconPainter extends CustomPainter {
  const _BeaconPainter(this.center, this.radius, this.alpha);
  final Offset center;
  final double radius, alpha;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawCircle(center, radius, Paint()..color = const Color(0xFF5CB8FF).withValues(alpha: alpha)..style = PaintingStyle.stroke..strokeWidth = 3);
    canvas.drawCircle(center, 14, Paint()..color = const Color(0xFF5CB8FF).withValues(alpha: 0.25));
  }

  @override
  bool shouldRepaint(_BeaconPainter o) => o.center != center || o.radius != radius || o.alpha != alpha;
}
