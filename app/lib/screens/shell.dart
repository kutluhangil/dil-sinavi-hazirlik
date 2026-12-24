import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:material_ui/material_ui.dart' show Icons;
import 'package:flutter/widgets.dart';

import '../ui/l10n.dart';
import '../ui/motion.dart';
import '../ui/parts.dart';
import '../ui/theme.dart';
import 'home.dart';
import 'league.dart';
import 'open.dart';
import 'profile.dart';
import 'stats.dart';
import 'tour.dart';

/// Tab bar plus the five main screens.
class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> with WidgetsBindingObserver {
  int _tab = 0;

  static const _todayId = 0, _cardsId = 1, _statsId = 2, _leagueId = 3, _profileId = 4;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _wake());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _wake();
    // The home screen comes next, maybe in the middle of a round.
    if (state == AppLifecycleState.hidden && mounted) Scope.read(context).refreshWidget();
  }

  /// New day or new data: redraw, upload what is waiting, plan the reminders again.
  void _wake() {
    if (!mounted) return;
    setState(() {});
    final s = Scope.read(context);
    s.planReminders();
    s.refreshWidget();
    s.syncNow();
  }

  void _go(int i, bool cards) {
    if (cards) return openRound(context);
    if (i != _tab) setState(() => _tab = i);
  }

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context);
    final hasLeague = s.cloud.available;
    final tabs = [
      (_todayId, CupertinoIcons.house_fill, L.t(context, 'Bugün', 'Today')),
      (_cardsId, CupertinoIcons.rectangle_fill_on_rectangle_fill, L.t(context, 'Kartlar', 'Cards')),
      (_statsId, CupertinoIcons.chart_bar_fill, L.t(context, 'Özet', 'Summary')),
      if (hasLeague) (_leagueId, Icons.emoji_events_rounded, L.t(context, 'Lig', 'League')),
      (_profileId, CupertinoIcons.person_fill, L.t(context, 'Profil', 'Profile')),
    ];
    final n = tabs.length;
    if (_tab >= n) _tab = 0;
    final ice = Ice.of(context), wide = isWide(context), safe = MediaQuery.paddingOf(context);
    final screen = switch (tabs[_tab].$1) {
      _todayId => const HomeScreen(),
      _statsId => const StatsScreen(),
      _leagueId => const LeagueScreen(),
      _ => const ProfileScreen(),
    };

    Widget item(int i) {
      final on = i == _tab;
      final (id, icon, label) = tabs[i];
      return Tap(
        onTap: () => _go(i, id == _cardsId),
        label: label,
        selected: on,
        shrink: false,
        radius: 27,
        child: SizedBox(
          height: 54,
          width: double.infinity,
          child: Column(mainAxisAlignment: MainAxisAlignment.center, spacing: 2, children: [
            AnimatedScale(scale: on && !still(context) ? 1.12 : 1, duration: const Duration(milliseconds: 420), curve: Curves.easeOutBack, child: Icon(icon, size: 24, color: on ? ice.tint : ice.ink)),
            FittedBox(child: Text(label, textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.35), style: TextStyle(fontSize: 11, height: 1.2, fontWeight: FontWeight.w600, color: on ? ice.tint : ice.ink))),
          ]),
        ),
      );
    }

    final lens = DecoratedBox(decoration: BoxDecoration(color: ice.lens, borderRadius: BorderRadius.circular(27)));
    final time = Duration(milliseconds: still(context) ? 0 : 420);
    final bar = LayoutBuilder(builder: (_, box) {
      final w = box.maxWidth / n;
      return SizedBox(
        height: 54,
        child: Stack(children: [
          AnimatedPositioned(duration: time, curve: Curves.easeOutBack, left: w * _tab, top: 0, bottom: 0, width: w, child: lens),
          Row(children: [for (var i = 0; i < n; i++) Expanded(child: item(i))]),
        ]),
      );
    });
    final rail = SizedBox(
      height: 54.0 * n,
      child: Stack(children: [
        AnimatedPositioned(duration: time, curve: Curves.easeOutBack, top: 54.0 * _tab, left: 0, right: 0, height: 54, child: lens),
        Column(children: [for (var i = 0; i < n; i++) item(i)]),
      ]),
    );

    final nav = switch ((wide, isApple)) {
      (true, true) => Positioned(left: 16 + safe.left, top: 0, bottom: 0, width: 70, child: Center(child: Glass(live: true, radius: BorderRadius.circular(32), padding: const EdgeInsets.all(5), child: rail))),
      (true, false) => Positioned(
          left: 0,
          top: 0,
          bottom: 0,
          width: 84 + safe.left,
          child: Glass(live: true, radius: const BorderRadius.horizontal(right: Radius.circular(28)), padding: EdgeInsets.fromLTRB(7 + safe.left, safe.top, 7, safe.bottom), child: Center(child: rail))),
      (false, true) => Positioned(
          left: 20,
          right: 20,
          bottom: safe.bottom > 0 ? safe.bottom - 10 : 20,
          child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 480), child: Glass(live: true, radius: BorderRadius.circular(31), padding: const EdgeInsets.all(4), child: bar)))),
      (false, false) => Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Glass(live: true, radius: const BorderRadius.vertical(top: Radius.circular(26)), padding: EdgeInsets.fromLTRB(12, 8, 12, safe.bottom + 12), child: Center(heightFactor: 1, child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), child: bar)))),
    };

    return ColoredBox(
      color: ice.bg,
      child: Stack(children: [
        const Positioned.fill(child: IceBackground()),
        Positioned.fill(child: SlideSwitch(index: _tab, axis: wide ? Axis.vertical : Axis.horizontal, child: screen)),
        nav,
        if (!s.tourDone)
          Positioned.fill(
            child: AppTourOverlay(
              hasLeague: hasLeague,
              onSelectTab: (i) {
                if (i >= 0 && i < n && i != _tab) setState(() => _tab = i);
              },
              onDone: s.finishTour,
            ),
          ),
      ]),
    );
  }
}
