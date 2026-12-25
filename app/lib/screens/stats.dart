import 'dart:math';

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Icons;

import '../data/words.dart';
import '../logic/rules.dart';
import '../logic/store.dart';
import '../ui/glow.dart';
import '../ui/l10n.dart';
import '../ui/parts.dart';
import '../ui/theme.dart';
import 'open.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context), ice = Ice.of(context);
    return Panes(left: [
      Semantics(header: true, child: Text(L.t(context, 'Özet', 'Summary'), style: T.large.on(ice.ink))),
      const _WhereNow(),
      const _WeekPair(),
      const _Growth(),
      const _Journey(),
    ], right: [
      const _Exams(),
      const _Calendar(),
      const _Treasury(),
      const _Upcoming(),
      if (s.weak.isNotEmpty) const _Tricky(),
      const _Totals(),
    ]);
  }
}

/// Small heading of a glowing tile.
class _Head extends StatelessWidget {
  const _Head(this.icon, this.text, this.tone);
  final IconData icon;
  final String text;
  final GlowTone tone;
  @override
  Widget build(BuildContext context) => Row(spacing: 7, children: [
        Icon(icon, size: 16, color: tone.light),
        Flexible(child: Text(text, style: T.sub.bold.on(GlowTone.ink))),
      ]);
}

/// How something changed, in words and with an arrow.
class _Change extends StatelessWidget {
  const _Change(this.n, this.text);
  final int n;
  final String text;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(color: GlowTone.faint, borderRadius: BorderRadius.circular(12)),
        child: Row(mainAxisSize: MainAxisSize.min, spacing: 4, children: [
          Icon(n > 0 ? CupertinoIcons.arrow_up_right : n < 0 ? CupertinoIcons.arrow_down_right : CupertinoIcons.equal, size: 12, color: GlowTone.ink),
          Flexible(child: Text(text, style: T.note.bold.on(GlowTone.ink))),
        ]),
      );
}

String _signed(int n) => n < 0 ? '−${thousands(-n)}' : '+${thousands(n)}';

// ---------- Where am I now ----------

class _WhereNow extends StatelessWidget {
  const _WhereNow();
  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context), p = s.examProgress(s.exam), level = levelFor(s.totalXp).level, share = p.total == 0 ? 0.0 : p.known / p.total;
    final percent = share * 100, shown = percent > 0 && percent < 1 ? L.t(context, '<%1', '<1%') : null;
    Widget fact(String value, String label) => Expanded(
          child: Column(children: [
            FittedBox(fit: BoxFit.scaleDown, child: Text(value, style: T.title.on(GlowTone.ink).tabular)),
            Text(label, textAlign: TextAlign.center, style: T.note.on(GlowTone.ink2)),
          ]),
        );
    return GlowTile(
      tone: GlowTone.sky,
      child: MergeSemantics(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 14, children: [
          _Head(CupertinoIcons.location_fill, L.t(context, 'Şu an neredesin', 'Where you are now'), GlowTone.sky),
          Reveal(
            time: const Duration(milliseconds: 1700),
            builder: (context, t) => SizedBox(
              height: 178,
              child: CustomPaint(
                painter: SunArc(share * t, GlowTone.sky),
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: SizedBox(
                    width: 190,
                    height: 106,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Text(s.exam.title, style: T.sub.bold.on(GlowTone.sky.light)),
                        Text(shown ?? L.t(context, '%${(percent * t).round()}', '${(percent * t).round()}%'), style: T.large.on(GlowTone.ink).copyWith(fontSize: 50, height: 1.1).tabular),
                        Text(L.t(context, '${thousands(p.known)} / ${thousands(p.total)} kelime', '${thousands(p.known)} / ${thousands(p.total)} words'), style: T.sub.on(GlowTone.ink2).tabular),
                      ]),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Row(crossAxisAlignment: CrossAxisAlignment.start, spacing: 8, children: [
            fact(thousands(p.lasting), L.t(context, 'kalıcı', 'mastered')),
            fact(thousands(p.total - p.known), L.t(context, 'kaldı', 'to go')),
            fact('$level', L.t(context, 'seviye', 'level')),
          ]),
        ]),
      ),
    );
  }
}

// ---------- The last week ----------

class _WeekPair extends StatelessWidget {
  const _WeekPair();
  @override
  Widget build(BuildContext context) {
    final big = MediaQuery.textScalerOf(context).scale(1) > 1.25;
    return LayoutBuilder(
      builder: (_, box) => big || box.maxWidth < 300
          ? const Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 18, children: [_Week(), _Accuracy()])
          : const IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 14, children: [Expanded(child: _Week()), Expanded(child: _Accuracy())])),
    );
  }
}

class _Week extends StatelessWidget {
  const _Week();
  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context), today = s.today, initials = L.dayInitials(context), names = L.shortDays(context);
    int words(int day) => s.days[day]?.words ?? 0;
    final days = [for (var d = today - 6; d <= today; d++) d], sum = days.fold(0, (n, d) => n + words(d)), before = days.fold(0, (n, d) => n + words(d - 7));
    final top = days.fold(1, (m, d) => max(m, words(d)));
    return GlowTile(
      tone: GlowTone.ember,
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 8, children: [
        _Head(CupertinoIcons.flame_fill, L.t(context, 'Son 7 gün', 'Last 7 days'), GlowTone.ember),
        Reveal(
          builder: (context, t) => Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 10, children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text.rich(TextSpan(children: [
                TextSpan(text: thousands((sum * t).round()), style: T.large.on(GlowTone.ink).tabular),
                TextSpan(text: L.t(context, ' kelime', ' words'), style: T.sub.on(GlowTone.ink2)),
              ])),
            ),
            SizedBox(
              height: 74,
              child: Row(crossAxisAlignment: CrossAxisAlignment.end, spacing: 5, children: [
                for (final (i, d) in days.indexed)
                  Expanded(
                    child: Semantics(
                      label: L.t(context, '${names[weekdayOf(d)]}, ${words(d)} kelime', '${names[weekdayOf(d)]}, ${words(d)} words'),
                      excludeSemantics: true,
                      child: Column(mainAxisAlignment: MainAxisAlignment.end, spacing: 4, children: [
                        Container(
                          height: max(4, 52 * words(d) / top * Interval(i * .07, .58 + i * .07).transform(t)),
                          decoration: BoxDecoration(
                            color: d == today ? const Color(0xFFFFFFFF) : GlowTone.ember.light.withValues(alpha: words(d) == 0 ? .3 : .8),
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                        MediaQuery.withNoTextScaling(child: Text(initials[weekdayOf(d)], style: T.note.copyWith(fontSize: 11, height: 1.2).on(GlowTone.ink2))),
                      ]),
                    ),
                  ),
              ]),
            ),
          ]),
        ),
        if (sum > 0 && before > 0) _Change(sum - before, L.t(context, '${_signed(sum - before)} önceki haftadan', '${_signed(sum - before)} on last week')),
      ]),
    );
  }
}

class _Accuracy extends StatelessWidget {
  const _Accuracy();
  @override
  Widget build(BuildContext context) {
    final p = Scope.of(context).progress, now = p.accuracy(7), before = p.accuracy(7, ago: 7);
    final change = now == null || before == null ? null : (now * 100).round() - (before * 100).round();
    return GlowTile(
      tone: GlowTone.mint,
      padding: EdgeInsets.zero,
      child: Reveal(
        time: const Duration(milliseconds: 1800),
        builder: (context, t) => CustomPaint(
          // Never quite up to the text: the number says how much, the water only shows it.
          painter: Water((now ?? 0) * t * .5, t, GlowTone.mint),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 172),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 8, children: [
                _Head(CupertinoIcons.scope, L.t(context, 'Hatırlama', 'Recall'), GlowTone.mint),
                Text(now == null ? '–' : L.t(context, '%${(now * 100 * t).round()}', '${(now * 100 * t).round()}%'), style: T.large.on(GlowTone.ink).tabular),
                Text(now == null ? L.t(context, 'İlk turunda belli olur.', 'Your first round will tell.') : L.t(context, 'Son 7 günde bildiğin kartlar', 'Cards you knew in the last 7 days'), style: T.note.on(GlowTone.ink2)),
                if (change != null) _Change(change, L.t(context, '${_signed(change)} puan', '${_signed(change)} points')),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------- How far have I come ----------

class _Growth extends StatefulWidget {
  const _Growth();
  @override
  State<_Growth> createState() => _GrowthState();
}

class _GrowthState extends State<_Growth> {
  static const _ranges = [7, 30, 90];
  int _days = 30;
  int? _mark;

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context), p = s.progress, values = p.last(_days), gained = p.gained(_days);
    String date(int day) => L.dayDate(context, dateOfDay(day));
    void point(double x, double width) {
      final i = GlowLine.indexAt(x, width, values.length);
      if (i == _mark) return;
      buzz(s);
      setState(() => _mark = i);
    }

    return GlowTile(
      tone: GlowTone.violet,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 12, children: [
        _Head(CupertinoIcons.graph_square_fill, L.t(context, 'Ne kadar geliştin', 'How far you have come'), GlowTone.violet),
        Reveal(
          key: ValueKey(_days),
          time: const Duration(milliseconds: 1500),
          builder: (context, t) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 10, children: [
            Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, spacing: 10, runSpacing: 6, children: [
              Text.rich(TextSpan(children: [
                TextSpan(text: thousands(_mark == null ? (values.last * t).round() : values[_mark!]), style: T.large.on(GlowTone.ink).tabular),
                TextSpan(text: L.t(context, ' öğrenilen kelime', ' words learned'), style: T.sub.on(GlowTone.ink2)),
              ])),
              _Change(gained, L.t(context, '${_signed(gained)} · $_days gün', '${_signed(gained)} · $_days days')),
            ]),
            Semantics(
              label: L.t(context, '$_days gün önce ${values.first}, bugün ${values.last} kelime', '${values.first} words $_days days ago, ${values.last} today'),
              child: LayoutBuilder(
                builder: (_, box) => GestureDetector(
                  excludeFromSemantics: true,
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (d) => point(d.localPosition.dx, box.maxWidth),
                  onTapUp: (_) => setState(() => _mark = null),
                  onHorizontalDragStart: (d) => point(d.localPosition.dx, box.maxWidth),
                  onHorizontalDragUpdate: (d) => point(d.localPosition.dx, box.maxWidth),
                  onHorizontalDragEnd: (_) => setState(() => _mark = null),
                  onHorizontalDragCancel: () => setState(() => _mark = null),
                  child: CustomPaint(size: Size(box.maxWidth, 132), painter: GlowLine(values, t, GlowTone.violet, mark: _mark)),
                ),
              ),
            ),
          ]),
        ),
        ExcludeSemantics(
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Flexible(child: Text(_mark == null ? date(s.today - _days + 1) : date(s.today - _days + 1 + _mark!), style: T.note.on(GlowTone.ink2))),
            if (_mark == null) Text(L.t(context, 'Bugün', 'Today').toLowerCase(), style: T.note.on(GlowTone.ink2)),
          ]),
        ),
        Row(spacing: 8, children: [
          for (final r in _ranges)
            Expanded(
              child: Tap(
                onTap: () {
                  buzz(s);
                  setState(() {
                    _days = r;
                    _mark = null;
                  });
                },
                selected: r == _days,
                radius: 16,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 44),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: r == _days ? const Color(0xFFFFFFFF) : GlowTone.faint, borderRadius: BorderRadius.circular(16)),
                  child: Text(L.t(context, '$r gün', '$r days'), textAlign: TextAlign.center, style: T.sub.bold.on(r == _days ? GlowTone.violet.deep : GlowTone.ink)),
                ),
              ),
            ),
        ]),
      ]),
    );
  }
}

// ---------- The way to the exam, or to the next level ----------

class _Journey extends StatelessWidget {
  const _Journey();
  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context), left = s.daysLeft, level = levelFor(s.totalXp);
    final String title, big, from, to, text;
    final double share;
    if (left != null && left >= 0) {
      final start = min(s.progress.firstDay ?? s.today, s.today), all = s.today + left - start, p = s.examProgress(s.exam);
      final more = min(p.total - p.known, (s.progress.gained(14) / 14 * left).round());
      share = all == 0 ? 1 : (s.today - start) / all;
      title = L.t(context, 'Sınava yolculuk', 'The way to your exam');
      big = left == 0 ? L.t(context, 'Sınav bugün', 'Exam day') : L.t(context, '$left gün kaldı', left == 1 ? '1 day left' : '$left days left');
      from = L.longDate(context, dateOfDay(start));
      to = L.longDate(context, dateOfDay(s.today + left));
      text = left == 0
          ? L.t(context, 'Başarılar! Hazırsın.', 'Good luck! You are ready.')
          : more > 0
              ? L.t(context, 'Son iki haftadaki hızınla sınava kadar yaklaşık ${roughly(more)} kelime daha öğrenirsin.', 'At the pace of your last two weeks you will learn about ${roughly(more)} more words by then.')
              : L.t(context, 'Her gün birkaç kart, sınava kadar büyük fark yaratır.', 'A few cards a day make a big difference by then.');
    } else {
      share = level.into / level.cost;
      title = L.t(context, 'Sıradaki seviye', 'Next level');
      big = L.t(context, '${thousands(level.cost - level.into)} XP kaldı', '${thousands(level.cost - level.into)} XP to go');
      from = L.t(context, 'Seviye ${level.level}', 'Level ${level.level}');
      to = L.t(context, 'Seviye ${level.level + 1}', 'Level ${level.level + 1}');
      text = L.t(context, 'Sınav tarihini ekle, sınava yolculuğunu burada gör.', 'Add your exam date to see the way to it here.');
    }
    return Tap(
      onTap: () => openExam(context),
      shrink: false,
      radius: 28,
      child: GlowTile(
        tone: GlowTone.night,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 8, children: [
          _Head(CupertinoIcons.map_fill, title, GlowTone.night),
          Text(big, style: T.title.on(GlowTone.ink).copyWith(fontSize: 26, height: 1.2).tabular),
          ExcludeSemantics(
            child: Reveal(
              time: const Duration(milliseconds: 2200),
              builder: (context, t) => LayoutBuilder(builder: (_, box) {
                final size = Size(box.maxWidth, 104), here = DottedRoute.place(size, share * t);
                return SizedBox.fromSize(
                  size: size,
                  child: CustomPaint(
                    painter: DottedRoute(share * t, GlowTone.night),
                    child: Stack(clipBehavior: Clip.none, children: [
                      Positioned(right: 4, top: -8, child: Icon(CupertinoIcons.flag_fill, size: 22, color: GlowTone.night.light)),
                      Positioned(
                        left: here.at.dx - 16,
                        top: here.at.dy - 16,
                        // The drawing of the plane looks up; the way starts to the right.
                        child: Transform.rotate(angle: here.angle + pi / 2, child: const Icon(Icons.flight, size: 32, color: GlowTone.ink, shadows: [Shadow(color: Color(0x99FFD98A), blurRadius: 14)])),
                      ),
                    ]),
                  ),
                );
              }),
            ),
          ),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, spacing: 12, children: [
            Flexible(child: Text(from, style: T.note.on(GlowTone.ink2))),
            Flexible(child: Text(to, textAlign: TextAlign.right, style: T.note.bold.on(GlowTone.ink))),
          ]),
          Text(text, style: T.sub.on(GlowTone.ink2)),
        ]),
      ),
    );
  }
}

// ---------- Exam by exam ----------

class _Exams extends StatelessWidget {
  const _Exams();
  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context), ice = Ice.of(context), exams = [s.exam, for (final e in Exam.values) if (e != s.exam) e];
    return Frost(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 14, children: [
        CardTitle(CupertinoIcons.rosette, L.t(context, 'Sınavlara göre', 'Exam by exam')),
        Reveal(
          builder: (context, t) => Column(spacing: 13, children: [
            for (final (i, e) in exams.indexed) _row(context, s, e, Interval(i * .06, .58 + i * .06).transform(t)),
          ]),
        ),
        Text(L.t(context, 'Öğrendiğin kelimeler. Ortak bir kelime, geçtiği her sınava sayılır.', 'Words you have learned. A shared word counts for every exam it belongs to.'), style: T.note.on(ice.ink2)),
      ]),
    );
  }

  Widget _row(BuildContext context, Store s, Exam e, double t) {
    final ice = Ice.of(context), p = s.examProgress(e), mine = e == s.exam, share = p.total == 0 ? 0.0 : p.known / p.total;
    return MergeSemantics(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 6, children: [
        Wrap(alignment: WrapAlignment.spaceBetween, spacing: 10, children: [
          Text(mine ? L.t(context, '${e.title} · sınavın', '${e.title} · your exam') : e.title, style: (mine ? T.sub.bold : T.sub).on(ice.ink)),
          Text.rich(TextSpan(children: [
            TextSpan(text: thousands((p.known * t).round()), style: T.sub.bold.on(ice.ink).tabular),
            TextSpan(text: ' / ${thousands(p.total)}', style: T.note.on(ice.ink2).tabular),
          ])),
        ]),
        ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: Container(
            height: mine ? 10 : 7,
            color: ice.fill,
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: p.known == 0 ? 0 : max(.012, share) * t,
              heightFactor: 1,
              child: DecoratedBox(decoration: BoxDecoration(color: mine ? ice.tint : ice.mid, borderRadius: BorderRadius.circular(5))),
            ),
          ),
        ),
      ]),
    );
  }
}

// ---------- Day by day ----------

class _Calendar extends StatefulWidget {
  const _Calendar();
  @override
  State<_Calendar> createState() => _CalendarState();
}

class _CalendarState extends State<_Calendar> {
  int? _day;

  static const _gap = 4.0;

  /// Five steps of one colour, from no study to well over the goal.
  static Color _shade(Ice ice, int words, int goal) {
    if (words == 0) return ice.fill;
    final step = words >= goal * 1.2 ? 1.0 : words >= goal ? .78 : words >= goal / 2 ? .54 : .32;
    return Color.lerp(ice.tint.withValues(alpha: 0), ice.tint, step)!;
  }

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context), ice = Ice.of(context), today = s.today, initials = L.dayInitials(context);
    Widget square(Color c, [double? size]) => Container(width: size, height: size, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(5)));
    int words(int day) => s.days[day]?.words ?? 0;
    final picked = _day;
    return Frost(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 14, children: [
        CardTitle(CupertinoIcons.calendar, L.t(context, 'Çalışma takvimi', 'Study calendar')),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Metric('${s.currentStreak}', L.t(context, 'günlük seri', 'day streak'))),
          Expanded(child: Metric('${s.longestStreak}', L.t(context, 'en uzun seri', 'longest streak'))),
          Expanded(child: Metric('${s.studyDays}', L.t(context, 'çalışılan gün', 'days studied'))),
        ]),
        ExcludeSemantics(
          child: LayoutBuilder(builder: (_, box) {
            const label = 18.0;
            final weeks = ((box.maxWidth - label) / 24).floor().clamp(8, 20), cell = (box.maxWidth - label) / weeks - _gap, monday = today - weekdayOf(today) - 7 * (weeks - 1);
            return Reveal(
              builder: (context, t) => GestureDetector(
                onTapUp: (d) {
                  final x = ((d.localPosition.dx - label) / (cell + _gap)).floor(), y = (d.localPosition.dy / (cell + _gap)).floor(), day = monday + 7 * x + y;
                  if (x < 0 || x >= weeks || y > 6 || day > today) return;
                  buzz(s);
                  setState(() => _day = day == _day ? null : day);
                },
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SizedBox(
                    width: label,
                    child: Column(children: [
                      for (var y = 0; y < 7; y++)
                        SizedBox(
                          height: cell + _gap,
                          child: y.isEven ? MediaQuery.withNoTextScaling(child: Text(initials[y], style: T.note.copyWith(fontSize: 11, height: 1.3).on(ice.ink2))) : null,
                        ),
                    ]),
                  ),
                  for (var x = 0; x < weeks; x++)
                    Opacity(
                      opacity: Interval(x / weeks * .6, x / weeks * .6 + .4).transform(t),
                      child: Column(children: [
                        for (var y = 0; y < 7; y++)
                          Padding(
                            padding: const EdgeInsets.only(right: _gap, bottom: _gap),
                            child: SizedBox.square(
                              dimension: cell,
                              child: monday + 7 * x + y > today
                                  ? null
                                  : DecoratedBox(
                                      position: DecorationPosition.foreground,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(5),
                                        border: monday + 7 * x + y == (picked ?? today) ? Border.all(color: ice.ink, width: 1.5) : null,
                                      ),
                                      child: square(_shade(ice, words(monday + 7 * x + y), s.goal)),
                                    ),
                            ),
                          ),
                      ]),
                    ),
                ]),
              ),
            );
          }),
        ),
        Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, spacing: 12, runSpacing: 8, children: [
          Text(
            picked == null
                ? L.t(context, 'Bugün ${words(today)} kelime', '${words(today)} words today')
                : L.t(context, '${L.dayDate(context, dateOfDay(picked))}: ${words(picked)} kelime', '${L.dayDate(context, dateOfDay(picked))}: ${words(picked)} words'),
            style: T.note.bold.on(ice.ink),
          ),
          ExcludeSemantics(
            child: Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 4, children: [
              Text(L.t(context, 'Az', 'Less'), style: T.note.on(ice.ink2)),
              for (final w in [0, 1, s.goal ~/ 2, s.goal, s.goal * 2]) square(_shade(ice, w, s.goal), 12),
              Text(L.t(context, 'Çok', 'More'), style: T.note.on(ice.ink2)),
            ]),
          ),
        ]),
      ]),
    );
  }
}

// ---------- The rest ----------

class _Treasury extends StatelessWidget {
  const _Treasury();
  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context), ice = Ice.of(context), t = s.treasury;
    Widget amount(Color c, String label, int n, WordFilter f) => Tap(
          onTap: () => openWords(context, f),
          shrink: false,
          radius: 8,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Row(spacing: 10, children: [
              Container(width: 10, height: 10, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
              Expanded(child: Text(label, style: T.sub.on(ice.ink))),
              Text(thousands(n), style: T.sub.bold.on(ice.ink)),
              Icon(CupertinoIcons.chevron_right, size: 13, color: ice.ink3),
            ]),
          ),
        );
    final parts = [(t.lasting, ice.tint), (t.growing, ice.mid), (t.fresh, ice.low)];
    return Frost(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        CardTitle(CupertinoIcons.book_fill, L.t(context, 'Kelime hazinesi', 'Vocabulary')),
        const SizedBox(height: 6),
        _Big(thousands(t.lasting + t.growing), L.t(context, 'çalışılan kelime', 'words studied')),
        const SizedBox(height: 12),
        ExcludeSemantics(
          child: Reveal(
            builder: (_, v) => ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Stack(children: [
                SizedBox(height: 12, child: Row(spacing: 2, children: [for (final (n, c) in parts) if (n > 0) Expanded(flex: n, child: ColoredBox(color: c, child: const SizedBox.expand()))])),
                Positioned.fill(child: Align(alignment: Alignment.centerRight, child: FractionallySizedBox(widthFactor: 1 - v, heightFactor: 1, child: ColoredBox(color: ice.fill)))),
              ]),
            ),
          ),
        ),
        const SizedBox(height: 8),
        amount(ice.tint, L.t(context, 'Kalıcı', 'Mastered'), t.lasting, WordFilter.lasting),
        amount(ice.mid, L.t(context, 'Pekişiyor', 'Learning'), t.growing, WordFilter.growing),
        amount(ice.low, L.t(context, 'Yeni', 'New'), t.fresh, WordFilter.fresh),
      ]),
    );
  }
}

class _Upcoming extends StatelessWidget {
  const _Upcoming();
  @override
  Widget build(BuildContext context) {
    final up = Scope.of(context).upcoming;
    return Frost(
      padding: const EdgeInsets.fromLTRB(12, 18, 12, 18),
      child: Column(spacing: 12, children: [
        Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: CardTitle(CupertinoIcons.arrow_2_circlepath, L.t(context, 'Yaklaşan tekrarlar', 'Upcoming reviews'))),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Metric('${up.tomorrow}', L.t(context, 'yarın', 'tomorrow'))),
          Expanded(child: Metric('${up.threeDays}', L.t(context, '3 gün içinde', 'in 3 days'))),
          Expanded(child: Metric('${up.week}', L.t(context, 'bu hafta', 'this week'))),
        ]),
      ]),
    );
  }
}

class _Tricky extends StatelessWidget {
  const _Tricky();
  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context), ice = Ice.of(context), weak = s.weak.entries.take(3).toList();
    return Frost(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(padding: const EdgeInsets.fromLTRB(16, 18, 16, 6), child: Text(L.t(context, 'Seni zorlayanlar', 'Tricky words'), style: T.headline.on(ice.ink))),
        for (final (i, e) in weak.indexed)
          ListRow(title: s.book.words[e.key]!.lemma, english: true, titleBold: true, subtitle: s.book.words[e.key]!.tr, value: L.t(context, '${e.value} kez', '${e.value}×'), chevron: false, last: i == weak.length - 1, onTap: () => openWord(context, e.key)),
      ]),
    );
  }
}

class _Totals extends StatelessWidget {
  const _Totals();
  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context);
    return Frost(
      padding: const EdgeInsets.fromLTRB(12, 18, 12, 18),
      child: Column(spacing: 12, children: [
        Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: CardTitle(CupertinoIcons.star_fill, L.t(context, 'Toplam', 'All time'))),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Metric(thousands(s.totalXp), 'XP')),
          Expanded(child: Metric('${s.bestCombo}', L.t(context, 'en iyi kombo', 'best combo'))),
          Expanded(child: Metric('${s.unlockedAchievementCount}', L.t(context, 'başarım', 'achievements'))),
        ]),
      ]),
    );
  }
}

class _Big extends StatelessWidget {
  const _Big(this.number, this.unit);
  final String number, unit;
  @override
  Widget build(BuildContext context) {
    final ice = Ice.of(context);
    return Text.rich(TextSpan(children: [
      TextSpan(text: number, style: T.number.on(ice.ink).copyWith(fontSize: 30)),
      TextSpan(text: ' $unit', style: T.sub.bold.on(ice.ink2)),
    ]));
  }
}

/// Words studied in the last seven days against the daily goal.
class StudyCard extends StatelessWidget {
  const StudyCard({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context), ice = Ice.of(context), t = s.today;
    final data = [for (var d = t - 6; d <= t; d++) (day: d, n: s.days[d]?.words ?? 0)];
    final sum = data.fold(0, (n, d) => n + d.n), top = max(s.goal * 1.15, data.fold(0, (m, d) => max(m, d.n)).toDouble());
    const height = 116.0;
    final shorts = L.shortDays(context);
    return Frost(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        CardTitle(CupertinoIcons.chart_bar_fill, L.t(context, 'Çalışma', 'Study')),
        const SizedBox(height: 6),
        Text(L.t(context, 'Son 7 gün', 'Last 7 days'), style: T.note.on(ice.ink2)),
        _Big(thousands(sum), L.t(context, 'kelime', 'words')),
        const SizedBox(height: 14),
        if (sum == 0)
          Padding(padding: const EdgeInsets.symmetric(vertical: 18), child: Text(L.t(context, 'İlk turunu bitirince çalışman burada görünür.', 'Your pace appears here after your first round.'), style: T.sub.on(ice.ink2)))
        else ...[
          SizedBox(
            height: height,
            child: Stack(children: [
              Positioned(left: 0, right: 0, bottom: height * s.goal / top, child: CustomPaint(size: const Size(double.infinity, 1), painter: _Dash(ice.ink3))),
              Positioned.fill(
                child: Row(crossAxisAlignment: CrossAxisAlignment.end, spacing: 12, children: [
                for (final d in data)
                  Expanded(
                    child: Semantics(
                      label: '${shorts[weekdayOf(d.day)]}, ${d.n} ${L.t(context, 'kelime', 'words')}',
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: still(context) ? 1 : 0, end: 1),
                        duration: Duration(milliseconds: still(context) ? 0 : 700),
                        curve: Curves.easeOutCubic,
                        builder: (_, v, _) => Container(
                          height: max(4, height * d.n / top * v),
                          decoration: BoxDecoration(color: d.day == t ? ice.tint : ice.mid, borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ),
                  ),
              ])),
            ]),
          ),
          const SizedBox(height: 7),
          ExcludeSemantics(
            child: Row(spacing: 12, children: [
              for (final d in data) Expanded(child: FittedBox(fit: BoxFit.scaleDown, child: Text(shorts[weekdayOf(d.day)], style: T.note.on(ice.ink2)))),
            ]),
          ),
          const SizedBox(height: 6),
          Text(L.t(context, 'Kesikli çizgi: günlük hedefin, ${s.goal} kelime', 'Dashed line: your daily goal (${s.goal} words)'), style: T.note.on(ice.ink2)),
        ],
      ]),
    );
  }
}

class _Dash extends CustomPainter {
  _Dash(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 1.5;
    for (double x = 0; x < size.width; x += 7) {
      canvas.drawLine(Offset(x, 0), Offset(min(x + 4, size.width), 0), p);
    }
  }

  @override
  bool shouldRepaint(_Dash o) => o.color != color;
}
