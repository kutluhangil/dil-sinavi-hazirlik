import 'dart:math';

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';

import '../logic/rules.dart';
import '../ui/l10n.dart';
import '../ui/parts.dart';
import '../ui/theme.dart';
import 'open.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context), ice = Ice.of(context), t = s.treasury, up = s.upcoming, wide = isWide(context);
    final weak = s.weak.entries.take(3).toList();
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

    return Panes(left: [
      Semantics(header: true, child: Text(L.t(context, 'Özet', 'Summary'), style: T.large.on(ice.ink))),
      const StudyCard(tall: true),
    ], right: [
      Frost(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          CardTitle(CupertinoIcons.book_fill, L.t(context, 'Kelime hazinesi', 'Vocabulary')),
          const SizedBox(height: 6),
          _Big(thousands(t.lasting + t.growing), L.t(context, 'öğrenilen kelime', 'words learned')),
          const SizedBox(height: 12),
          ExcludeSemantics(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: SizedBox(
                height: 12,
                child: Row(spacing: 2, children: [
                  if (t.lasting > 0) Expanded(flex: t.lasting, child: ColoredBox(color: ice.tint, child: const SizedBox.expand())),
                  if (t.growing > 0) Expanded(flex: t.growing, child: ColoredBox(color: ice.mid, child: const SizedBox.expand())),
                  if (t.fresh > 0) Expanded(flex: t.fresh, child: ColoredBox(color: ice.low, child: const SizedBox.expand())),
                ]),
              ),
            ),
          ),
          const SizedBox(height: 8),
          amount(ice.tint, L.t(context, 'Kalıcı', 'Mastered'), t.lasting, WordFilter.lasting),
          amount(ice.mid, L.t(context, 'Pekişiyor', 'Learning'), t.growing, WordFilter.growing),
          amount(ice.low, L.t(context, 'Yeni', 'New'), t.fresh, WordFilter.fresh),
        ]),
      ),
      Frost(
        padding: const EdgeInsets.fromLTRB(12, 18, 12, 18),
        child: Column(spacing: 12, children: [
          Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: CardTitle(CupertinoIcons.arrow_2_circlepath, L.t(context, 'Yaklaşan tekrarlar', 'Upcoming reviews'))),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: Metric('${up.tomorrow}', L.t(context, 'yarın', 'tomorrow'))),
            Expanded(child: Metric('${up.threeDays}', L.t(context, '3 gün içinde', 'in 3 days'))),
            Expanded(child: Metric('${up.week}', L.t(context, 'bu hafta', 'this week'))),
          ]),
        ]),
      ),
      if (wide && weak.isNotEmpty)
        Frost(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(padding: const EdgeInsets.fromLTRB(16, 18, 16, 6), child: Text(L.t(context, 'Seni zorlayanlar', 'Tricky words'), style: T.headline.on(ice.ink))),
            for (final (i, e) in weak.indexed)
              ListRow(title: s.book.words[e.key]!.lemma, english: true, titleBold: true, subtitle: s.book.words[e.key]!.tr, value: L.t(context, '${e.value} kez', '${e.value}×'), chevron: false, last: i == weak.length - 1, onTap: () => openWord(context, e.key)),
          ]),
        ),
    ]);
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
  const StudyCard({super.key, this.tall = false});

  /// Fills the height of a wide pane.
  final bool tall;

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context), ice = Ice.of(context), t = s.today;
    final data = [for (var d = t - 6; d <= t; d++) (day: d, n: s.days[d]?.words ?? 0)];
    final sum = data.fold(0, (n, d) => n + d.n), top = max(s.goal * 1.15, data.fold(0, (m, d) => max(m, d.n)).toDouble());
    final height = tall && isWide(context) ? (MediaQuery.sizeOf(context).height - 440).clamp(120.0, 340.0) : 116.0;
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
