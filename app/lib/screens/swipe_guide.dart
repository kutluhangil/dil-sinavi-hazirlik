import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Icons;

import '../ui/l10n.dart';
import '../ui/motion.dart';
import '../ui/parts.dart';
import '../ui/theme.dart';
import 'round.dart';

/// Shown once over the first card: a small card is swiped every way and says what each one means.
class SwipeGuide extends StatefulWidget {
  const SwipeGuide({super.key, required this.onDone});
  final VoidCallback onDone;
  @override
  State<SwipeGuide> createState() => _SwipeGuideState();
}

class _SwipeGuideState extends State<SwipeGuide> with SingleTickerProviderStateMixin {
  static const _ways = [Offset(1, 0), Offset(0, -1), Offset(0, 1), Offset(-1, 0)];
  late final _loop = AnimationController(vsync: this, duration: const Duration(milliseconds: 1900 * 4));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (calm(context)) {
      _loop.stop();
    } else if (!_loop.isAnimating) {
      _loop.repeat();
    }
  }

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ice = Ice.of(context), quiet = calm(context);
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: L.t(context, 'Kart kaydırma anlatımı', 'How to swipe the cards'),
      child: ColoredBox(
        color: Color.fromRGBO(8, 18, 36, ice.dark ? .66 : .5),
        child: SafeArea(
          minimum: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Glass(
                color: ice.sheet,
                radius: BorderRadius.circular(34),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                  child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 14, children: [
                    Semantics(header: true, child: Text(L.t(context, 'Kartları kaydır', 'Swipe the cards'), textAlign: TextAlign.center, style: T.title.on(ice.ink))),
                    ExcludeSemantics(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: MediaQuery.withNoTextScaling(
                          child: AnimatedBuilder(animation: _loop, builder: (_, _) => _Demo(quiet ? null : _loop.value * _ways.length)),
                        ),
                      ),
                    ),
                    Text.rich(
                      TextSpan(children: [
                        TextSpan(text: L.t(context, 'Yalnız sola', 'Only left'), style: TextStyle(fontWeight: FontWeight.w700, color: ice.no)),
                        TextSpan(text: L.t(context, ' kaydırırsan “Bilmiyorum” olur.\n', ' means “Don\'t know”.\n')),
                        TextSpan(text: L.t(context, 'Sağa, yukarı ya da aşağı', 'Right, up or down'), style: TextStyle(fontWeight: FontWeight.w700, color: ice.tint)),
                        TextSpan(text: L.t(context, ' kaydırırsan “Biliyorum” olur.', ' means “I know”.')),
                      ]),
                      textAlign: TextAlign.center,
                      style: T.sub.on(ice.ink2).copyWith(height: 1.45),
                    ),
                    PrimaryButton(L.t(context, 'Anladım', 'Got It'), onTap: widget.onDone),
                  ]),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// [step] counts through the four ways, its fraction is the time within one; null shows the card at rest.
class _Demo extends StatelessWidget {
  const _Demo(this.step);
  final double? step;

  @override
  Widget build(BuildContext context) {
    final ice = Ice.of(context), now = step == null ? null : _SwipeGuideState._ways[step!.floor() % 4], t = (step ?? 0) % 1;
    // Out until .55, a moment to read, then the next card fades in at the centre.
    final out = Curves.easeInOutCubic.transform((t / .55).clamp(0, 1)), gone = ((t - .74) / .1).clamp(0.0, 1.0), back = ((t - .84) / .16).clamp(0.0, 1.0);
    final shift = back > 0 || now == null ? Offset.zero : Offset(now.dx * 46, now.dy * 38) * out;
    final card = Transform.translate(
      offset: shift,
      child: Transform.rotate(
        angle: shift.dx / 420,
        child: Opacity(
          opacity: back > 0 ? back : 1 - gone,
          child: Transform.scale(
            scale: back > 0 ? .92 + .08 * back : 1,
            child: SizedBox(
              width: 100,
              height: 120,
              child: Stack(children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Color.alphaBlend(ice.card, ice.bg),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: ice.edge),
                      boxShadow: [BoxShadow(color: ice.shadow, blurRadius: 18, offset: const Offset(0, 8))],
                    ),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, spacing: 6, children: [
                      Text('achieve', style: T.headline.on(ice.ink)),
                      Container(width: 44, height: 6, decoration: BoxDecoration(color: ice.fill, borderRadius: BorderRadius.circular(3))),
                    ]),
                  ),
                ),
                Positioned.fill(child: SwipeMark(shift.dx * 2.5, shift.dy * 3.5, size: 30)),
              ]),
            ),
          ),
        ),
      ),
    );

    Widget label(Offset way) {
      final know = Way.of(way.dx, way.dy) == Way.know, c = know ? ice.tint : ice.no, on = now == null ? 1.0 : (now == way ? (back > 0 ? 1 - back : out) : 0.0);
      final arrow = switch ((way.dx, way.dy)) {
        (1, _) => CupertinoIcons.arrow_right,
        (-1, _) => CupertinoIcons.arrow_left,
        (_, -1) => CupertinoIcons.arrow_up,
        _ => CupertinoIcons.arrow_down,
      };
      return Align(
        alignment: Alignment(way.dx, way.dy),
        child: Opacity(
          opacity: .5 + .5 * on,
          child: Transform.scale(
            scale: 1 + (now == null ? 0 : .06 * on),
            child: SizedBox(
              width: 92,
              child: Column(mainAxisSize: MainAxisSize.min, spacing: 3, children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(color: Color.lerp(c.withValues(alpha: .16), know ? Ice.button : Ice.danger, on), shape: BoxShape.circle),
                  child: Icon(arrow, size: 18, color: Color.lerp(c, const Color(0xFFFFFFFF), on)),
                ),
                Text(know ? L.t(context, 'Biliyorum', 'I know') : L.t(context, 'Bilmiyorum', 'Don\'t know'), maxLines: 1, style: T.note.bold.on(c)),
              ]),
            ),
          ),
        ),
      );
    }

    return SizedBox(
      width: 340,
      height: 318,
      child: Stack(alignment: Alignment.center, children: [
        for (final w in _SwipeGuideState._ways) label(w),
        card,
        if (now != null && back == 0)
          Transform.translate(
            offset: shift + const Offset(18, 44),
            child: Opacity(
              opacity: (1 - gone) * (t / .08).clamp(0, 1),
              child: Icon(Icons.touch_app, size: 40, color: ice.ink, shadows: [Shadow(color: ice.sheet, blurRadius: 6)]),
            ),
          ),
      ]),
    );
  }
}
