import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../ui/l10n.dart';
import '../ui/parts.dart';
import '../ui/theme.dart';
import 'app_icon.dart';

class WidgetStudioPage extends StatefulWidget {
  const WidgetStudioPage({super.key});

  @override
  State<WidgetStudioPage> createState() => _WidgetStudioPageState();
}

class _WidgetStudioPageState extends State<WidgetStudioPage> {
  bool? _darkPreview;
  bool _synced = false;

  Future<void> _refreshNow() async {
    final s = Scope.of(context);
    buzz(s);
    await s.refreshWidget();
    if (!mounted) return;
    setState(() => _synced = true);
  }

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context), ice = Ice.of(context), en = L.en(context);
    final dark = _darkPreview ?? ice.dark;
    final done = s.doneToday;
    final goal = s.target;
    final pct = (done / math.max(1, goal)).clamp(0.0, 1.0);
    final streak = s.currentStreak;
    final lasting = s.treasury.lasting;
    final word = s.order.isNotEmpty ? s.dailyWord : null;
    final lemma = word?.lemma ?? 'ubiquitous';
    final meaning = word?.tr ?? 'her yerde bulunan';
    final exam = s.exam.title;
    final icon = appIconById(s.appIcon);
    final isIos = defaultTargetPlatform == TargetPlatform.iOS || defaultTargetPlatform == TargetPlatform.macOS;

    return SubPage(
      title: L.t(context, 'Ana Ekran Widget’ı', 'Home Screen Widget'),
      children: [
        // Preview theme toggle (Light / Dark)
        Frost(
          padding: const EdgeInsets.all(5),
          child: Row(
            children: [
              for (final (isDark, label) in [
                (false, L.t(context, 'Açık Widget', 'Light Widget')),
                (true, L.t(context, 'Koyu Widget', 'Dark Widget')),
              ])
                Expanded(
                  child: Tap(
                    onTap: () {
                      buzz(s);
                      setState(() => _darkPreview = isDark);
                    },
                    selected: dark == isDark,
                    radius: 21,
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 42),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: dark == isDark ? Ice.button : null,
                        borderRadius: BorderRadius.circular(21),
                      ),
                      child: Text(
                        label,
                        style: T.body.copyWith(fontWeight: FontWeight.w600).on(dark == isDark ? const Color(0xFFFFFFFF) : ice.ink),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),

        // Medium 4x2 Widget Live Preview
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            L.t(context, 'Orta Boy Widget (4×2 · iOS & Android)', 'Medium Widget (4×2 · iOS & Android)'),
            style: T.headline.on(ice.ink),
          ),
        ),
        _MediumWidgetPreview(
          dark: dark,
          done: done,
          goal: goal,
          pct: pct,
          streak: streak,
          lasting: lasting,
          exam: exam,
          lemma: lemma,
          meaning: meaning,
          iconAsset: icon.asset,
          en: en,
        ),

        // Small 2x2 + Lock Screen Widgets Preview Row
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            L.t(context, 'Küçük Boy (2×2) & Kilit Ekranı', 'Small (2×2) & Lock Screen'),
            style: T.headline.on(ice.ink),
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Expanded(
              flex: 5,
              child: _SmallWidgetPreview(
                dark: dark,
                done: done,
                goal: goal,
                pct: pct,
                streak: streak,
                lemma: lemma,
                meaning: meaning,
                iconAsset: icon.asset,
                en: en,
              ),
            ),
            Expanded(
              flex: 4,
              child: Column(
                spacing: 12,
                children: [
                  _LockScreenRingCard(dark: dark, done: done, goal: goal, pct: pct, en: en),
                  _LockScreenRectCard(dark: dark, streak: streak, lemma: lemma, meaning: meaning, en: en),
                ],
              ),
            ),
          ],
        ),

        // Sync now button
        PrimaryButton(
          _synced
              ? L.t(context, 'Widget Güncellendi ✓', 'Widget Synced ✓')
              : L.t(context, 'Widget’ı Şimdi Güncelle', 'Refresh Widget Now'),
          onTap: _refreshNow,
        ),

        // Platform guide
        Frost(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Row(
                spacing: 10,
                children: [
                  const IconTile(CupertinoIcons.sparkles, Color(0xFFFF941A)),
                  Expanded(
                    child: Text(
                      L.t(context, 'Ana Ekrana Nasıl Eklenir?', 'How to Add to Home Screen'),
                      style: T.headline.on(ice.ink),
                    ),
                  ),
                ],
              ),
              _StepLine(
                num: '1',
                text: isIos
                    ? L.t(context, 'iPhone ana ekranında boş bir alana basılı tut, sol üstteki (+) Düzenle simgesine dokun.', 'Touch and hold an empty area on your iPhone Home Screen, then tap (+) Edit.')
                    : L.t(context, 'Android ana ekranında boş bir alana basılı tut ve “Widget’lar” menüsünü aç.', 'Touch and hold an empty area on your Android Home Screen and open “Widgets”.'),
              ),
              _StepLine(
                num: '2',
                text: L.t(context, 'Listeden “Dil Sınavı” uygulamasını bul (Küçük 2×2, Orta 4×2 veya Kilit Ekranı).', 'Find “Dil Sınavı” in the list (Small 2×2, Medium 4×2, or Lock Screen).'),
              ),
              _StepLine(
                num: '3',
                text: L.t(context, 'Her tur bitirdiğinde ilerleme halkan, serin ve günün kelimesi otomatik yenilenir.', 'Your progress ring, streak, and Word of the Day update automatically after every round.'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MediumWidgetPreview extends StatelessWidget {
  const _MediumWidgetPreview({
    required this.dark,
    required this.done,
    required this.goal,
    required this.pct,
    required this.streak,
    required this.lasting,
    required this.exam,
    required this.lemma,
    required this.meaning,
    required this.iconAsset,
    required this.en,
  });

  final bool dark, en;
  final int done, goal, streak, lasting;
  final double pct;
  final String exam, lemma, meaning, iconAsset;

  @override
  Widget build(BuildContext context) {
    final bgA = dark ? const Color(0xFF1A1B20) : const Color(0xFFFFFBF4);
    final bgB = dark ? const Color(0xFF232530) : const Color(0xFFF3F6FD);
    final ink = dark ? const Color(0xFFF8F9FC) : const Color(0xFF171717);
    final sub = dark ? const Color(0xFFA7AFBF) : const Color(0xFF6B6967);
    final cardBg = dark ? const Color(0xFF2A2D38) : const Color(0xFFFFFFFF);
    final border = dark ? const Color(0x26FFFFFF) : const Color(0x14000000);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [bgA, bgB], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: border, width: 1),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF000000).withValues(alpha: dark ? 0.34 : 0.09),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        spacing: 14,
        children: [
          // Left column: progress ring + streak + lasting
          SizedBox(
            width: 112,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 10,
              children: [
                SizedBox(
                  width: 82,
                  height: 82,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CustomPaint(
                        size: const Size(82, 82),
                        painter: _RingPainter(progress: pct, dark: dark),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('$done/$goal', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: ink, letterSpacing: -0.4)),
                          Text(en ? 'today' : 'bugün', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: sub)),
                        ],
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 6,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF941A).withValues(alpha: dark ? 0.24 : 0.16),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 3,
                        children: [
                          const Icon(CupertinoIcons.flame_fill, size: 12, color: Color(0xFFFF7A00)),
                          Text('$streak ${en ? 'd' : 'gün'}', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: dark ? const Color(0xFFFFC074) : const Color(0xFFC85408))),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Right column: exam + mini app icon + word of the day card
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.asset(iconAsset, width: 20, height: 20, fit: BoxFit.cover),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        exam,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: ink),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                      decoration: BoxDecoration(
                        color: Ice.button.withValues(alpha: dark ? 0.24 : 0.12),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '$lasting ${en ? 'mastered' : 'kalıcı'}',
                        style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: dark ? const Color(0xFF93C5FD) : Ice.button),
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: border, width: 1),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 3,
                    children: [
                      Text(
                        en ? 'WORD OF THE DAY' : 'GÜNÜN KELİMESİ',
                        style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, letterSpacing: 0.7, color: Color(0xFFD97757)),
                      ),
                      Text(lemma, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: ink, letterSpacing: -0.3)),
                      Text(meaning, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: sub)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SmallWidgetPreview extends StatelessWidget {
  const _SmallWidgetPreview({
    required this.dark,
    required this.done,
    required this.goal,
    required this.pct,
    required this.streak,
    required this.lemma,
    required this.meaning,
    required this.iconAsset,
    required this.en,
  });

  final bool dark, en;
  final int done, goal, streak;
  final double pct;
  final String lemma, meaning, iconAsset;

  @override
  Widget build(BuildContext context) {
    final bgA = dark ? const Color(0xFF1A1B20) : const Color(0xFFFFFBF4);
    final bgB = dark ? const Color(0xFF232530) : const Color(0xFFF3F6FD);
    final ink = dark ? const Color(0xFFF8F9FC) : const Color(0xFF171717);
    final sub = dark ? const Color(0xFFA7AFBF) : const Color(0xFF6B6967);
    final border = dark ? const Color(0x26FFFFFF) : const Color(0x14000000);

    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [bgA, bgB], begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: border, width: 1),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF000000).withValues(alpha: dark ? 0.34 : 0.08),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SizedBox(
                  width: 44,
                  height: 44,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CustomPaint(size: const Size(44, 44), painter: _RingPainter(progress: pct, dark: dark, stroke: 5)),
                      Text('${(pct * 100).round()}%', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: ink)),
                    ],
                  ),
                ),
                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  spacing: 3,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(5),
                      child: Image.asset(iconAsset, width: 18, height: 18, fit: BoxFit.cover),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 2,
                      children: [
                        const Icon(CupertinoIcons.flame_fill, size: 12, color: Color(0xFFFF7A00)),
                        Text('$streak', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: ink)),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            const Spacer(),
            Text('$done/$goal ${en ? 'words' : 'kelime'}', style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: Color(0xFFD97757))),
            const SizedBox(height: 2),
            Text(lemma, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: ink, letterSpacing: -0.3)),
            Text(meaning, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w500, color: sub)),
          ],
        ),
      ),
    );
  }
}

class _LockScreenRingCard extends StatelessWidget {
  const _LockScreenRingCard({required this.dark, required this.done, required this.goal, required this.pct, required this.en});
  final bool dark, en;
  final int done, goal;
  final double pct;

  @override
  Widget build(BuildContext context) {
    final bg = dark ? const Color(0xFF1F222B) : const Color(0xFF262A34);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x28FFFFFF)),
      ),
      child: Row(
        spacing: 10,
        children: [
          SizedBox(
            width: 40,
            height: 40,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(size: const Size(40, 40), painter: _RingPainter(progress: pct, dark: true, stroke: 4.5)),
                Text('$done', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: Color(0xFFFFFFFF))),
              ],
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(en ? 'Lock Ring' : 'Kilit Halkası', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFFFFFFFF))),
                Text('$done / $goal', style: const TextStyle(fontSize: 10.5, color: Color(0xFFAAB4C8))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LockScreenRectCard extends StatelessWidget {
  const _LockScreenRectCard({required this.dark, required this.streak, required this.lemma, required this.meaning, required this.en});
  final bool dark, en;
  final int streak;
  final String lemma, meaning;

  @override
  Widget build(BuildContext context) {
    final bg = dark ? const Color(0xFF1F222B) : const Color(0xFF262A34);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x28FFFFFF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 2,
        children: [
          Row(
            spacing: 4,
            children: [
              const Icon(CupertinoIcons.flame_fill, size: 11, color: Color(0xFFFFA933)),
              Text('$streak ${en ? 'day streak' : 'gün seri'}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Color(0xFFFFC97A))),
            ],
          ),
          Text(lemma, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: Color(0xFFFFFFFF))),
          Text(meaning, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10.5, color: Color(0xFFAAB4C8))),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({required this.progress, required this.dark, this.stroke = 7.5});
  final double progress;
  final bool dark;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - stroke) / 2;
    final track = Paint()
      ..color = dark ? const Color(0x28FFFFFF) : const Color(0x1A171717)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawCircle(center, radius, track);

    final sweep = math.max(0.06, progress) * math.pi * 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final arc = Paint()
      ..shader = const SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: 1.5 * math.pi,
        colors: [Color(0xFFFF941A), Color(0xFF2B9BFF), Color(0xFF1476E8)],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke;
    canvas.drawArc(rect, -math.pi / 2, sweep, false, arc);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress || old.dark != dark || old.stroke != stroke;
}

class _StepLine extends StatelessWidget {
  const _StepLine({required this.num, required this.text});
  final String num, text;

  @override
  Widget build(BuildContext context) {
    final ice = Ice.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        Container(
          width: 22,
          height: 22,
          alignment: Alignment.center,
          decoration: const BoxDecoration(color: Ice.button, shape: BoxShape.circle),
          child: Text(num, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: Color(0xFFFFFFFF))),
        ),
        Expanded(child: Text(text, style: T.note.on(ice.ink2))),
      ],
    );
  }
}
