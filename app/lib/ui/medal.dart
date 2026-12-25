import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';

import '../logic/achievements.dart';
import 'theme.dart';

/// The drawn badge of an achievement: in colour with a soft glow once it is earned, grey with a lock until then.
class Medal extends StatelessWidget {
  const Medal(this.def, {super.key, required this.size, this.earned = true});
  final AchievementDef def;
  final double size;
  final bool earned;

  static const _grey = ColorFilter.matrix([
    .28, .52, .1, 0, 26, //
    .28, .52, .1, 0, 28, //
    .28, .52, .1, 0, 32, //
    0, 0, 0, .5, 0,
  ]);

  @override
  Widget build(BuildContext context) {
    final ice = Ice.of(context), art = Image.asset('assets/badges/${def.id}.webp', width: size, height: size, filterQuality: FilterQuality.medium);
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: earned
            ? DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: def.accent.withValues(alpha: ice.dark ? .42 : .3), blurRadius: size * .2, spreadRadius: -size * .1, offset: Offset(0, size * .1))],
                ),
                child: art,
              )
            : Stack(alignment: Alignment.bottomRight, children: [
                ColorFiltered(colorFilter: _grey, child: art),
                Container(
                  width: size * .34,
                  height: size * .34,
                  decoration: BoxDecoration(color: ice.sheet, shape: BoxShape.circle, border: Border.all(color: ice.line)),
                  child: Icon(CupertinoIcons.lock_fill, size: size * .19, color: ice.ink2),
                ),
              ]),
      ),
    );
  }
}
