import 'dart:async';
import 'dart:math';

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';

import '../data/words.dart';
import '../ui/falling_words.dart';
import '../ui/hero_button.dart';
import '../ui/l10n.dart';
import '../ui/motion.dart';
import '../ui/parts.dart';
import '../ui/theme.dart';

/// Sana Learn inspired editorial opening hero: a crisp aluminum laptop perched
/// on a studio stack of academic books, running a live Word Pop Captions kinetic
/// typography loop driven by real vocabulary from the app's [WordBook]. More words drop from above
/// and pile up on and around the picture.
class IntroHero extends StatefulWidget {
  const IntroHero({super.key, this.bleed = 0});

  /// How far the stage reaches into the page margin on both sides, to give the words more room.
  final double bleed;

  @override
  State<IntroHero> createState() => _IntroHeroState();
}

class _IntroHeroState extends State<IntroHero> with TickerProviderStateMixin {
  static const _featured = [
    'mitigate', 'ubiquitous', 'corroborate', 'alleviate', 'ephemeral',
    'pragmatic', 'resilient', 'eloquent', 'discrepancy', 'catalyst',
    'ambiguous', 'inevitable', 'proliferate', 'scrutiny', 'coherent',
  ];

  // 2.6 s per word showcase: smooth word-by-word spring pop + active highlight + settle.
  late final AnimationController _beat = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600));
  late final AnimationController _drift = AnimationController(vsync: this, duration: const Duration(seconds: 6));
  Timer? _next;
  List<Word> _slides = const [];
  int _index = 0;
  bool _running = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_slides.isEmpty) _slides = _pickSlides(Scope.read(context).book);
    final quiet = calm(context);
    if (quiet) {
      _stop();
      _beat.value = 0.62; // Settled mid-highlight frame when motion is off.
      _drift.value = 0;
    } else if (!_running) {
      _running = true;
      _drift.repeat(reverse: true);
      _playSlide();
    }
  }

  void _playSlide() {
    _next?.cancel();
    _beat.forward(from: 0);
    _next = Timer(const Duration(milliseconds: 2800), () {
      if (!mounted || !_running) return;
      setState(() => _index = (_index + 1) % _slides.length);
      _playSlide();
    });
  }

  void _stop() {
    _running = false;
    _next?.cancel();
    _beat.stop();
    _drift.stop();
  }

  @override
  void dispose() {
    _stop();
    _beat.dispose();
    _drift.dispose();
    super.dispose();
  }

  static List<Word> _pickSlides(WordBook book) {
    final byLemma = {for (final w in book.words.values) w.lemma.toLowerCase(): w};
    final out = <Word>[
      for (final lemma in _featured) ?byLemma[lemma],
    ];
    if (out.length < 6) {
      for (final w in book.words.values) {
        if (!out.contains(w)) out.add(w);
        if (out.length >= 12) break;
      }
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final word = _slides[_index % _slides.length];
    return LayoutBuilder(builder: (context, box) {
      final stage = min(box.maxWidth, 520.0) + widget.bleed * 2, picture = min(stage * .64, 330.0);
      final laptop = picture * .9, lid = laptop * .62, books = picture * _booksShape;
      final base = laptop * _MacBookFrame.lip / _MacBookFrame.width;
      const sink = 5.0, above = 112.0;
      final height = above + lid + base - sink + books, floor = above + lid + base - sink;
      Rect middle(double width, double top, double h) => Rect.fromLTWH((stage - width) / 2, top, width, h);

      return Center(
        child: SizedBox(
          width: stage - widget.bleed * 2,
          height: height,
          child: OverflowBox(
            minWidth: stage,
            maxWidth: stage,
            child: FallingWords(
              words: _rain,
              height: height,
              label: L.t(context, 'Laptop ve kitaplar, üzerlerine düşen İngilizce kelimeler', 'A laptop on books, with English words falling around them'),
              style: T.note.bold,
              clip: false,
              dropFrom: 420,
              obstacles: [
                middle(laptop * .92, above, lid),
                middle(laptop, above + lid, base),
                middle(picture * .84, floor, books * .68),
                middle(picture * .95, floor + books * .68, books * .32),
              ],
              child: Align(
                alignment: Alignment.bottomCenter,
                child: SizedBox(
                  width: picture,
                  height: lid + base - sink + books,
                  child: Stack(alignment: Alignment.topCenter, children: [
                    Positioned(bottom: 0, child: Image.asset('assets/intro/books_stack.png', width: picture, height: books, fit: BoxFit.contain, filterQuality: FilterQuality.medium)),
                    SizedBox(
                      width: laptop,
                      height: lid + base,
                      child: FittedBox(
                        child: _MacBookFrame(
                          word: word,
                          beat: _beat,
                          drift: _drift,
                          onTap: () {
                            if (_running) {
                              setState(() => _index = (_index + 1) % _slides.length);
                              _playSlide();
                            }
                          },
                        ),
                      ),
                    ),
                  ]),
                ),
              ),
            ),
          ),
        ),
      );
    });
  }

  /// Height of the books picture for a width of one.
  static const _booksShape = 574 / 900;

  late final List<WordBadge> _rain = [
    for (final (i, e) in const ['YDS', 'YÖKDİL', 'IELTS', 'TOEFL'].indexed) (text: e, colour: BadgeColour.values[i]),
    for (final (i, w) in _slides.take(8).indexed) (text: w.lemma, colour: i % 3 == 0 ? BadgeColour.values[(i ~/ 3 + 4) % BadgeColour.values.length] : null),
  ];
}

/// Drawn at one size and scaled as a whole, so its small print fits on every phone.
class _MacBookFrame extends StatelessWidget {
  const _MacBookFrame({required this.word, required this.beat, required this.drift, required this.onTap});
  static const width = 320.0, lip = 11.0;
  final Word word;
  final Animation<double> beat, drift;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const screenH = width * 0.62, lidW = width * 0.92;
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Lid & obsidian bezel
          Container(
            width: lidW,
            height: screenH,
            padding: EdgeInsets.fromLTRB(width * 0.022, width * 0.022, width * 0.022, width * 0.028),
            decoration: BoxDecoration(
              color: const Color(0xFF14161D),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(15), bottom: Radius.circular(4)),
              border: Border.all(color: const Color(0xFF3A4150), width: 1.2),
              boxShadow: const [BoxShadow(color: Color(0x2E0B1524), blurRadius: 22, offset: Offset(0, 10))],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(7),
              child: Stack(
                children: [
                  Positioned.fill(child: _SanaWordPopCanvas(word: word, beat: beat, drift: drift)),
                  // Subtle MacBook camera notch centered at top edge
                  Align(
                    alignment: Alignment.topCenter,
                    child: Container(
                      width: lidW * 0.14,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: Color(0xFF14161D),
                        borderRadius: BorderRadius.vertical(bottom: Radius.circular(5)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Aluminum unibody base lip + center thumb notch
          Container(
            width: width,
            height: lip,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFE7ECF2), Color(0xFFC5CED8), Color(0xFF9AA4B2)],
              ),
              borderRadius: BorderRadius.vertical(top: Radius.circular(2), bottom: Radius.circular(9)),
              boxShadow: [BoxShadow(color: Color(0x280B1524), blurRadius: 8, offset: Offset(0, 4))],
            ),
            alignment: Alignment.topCenter,
            child: Container(
              width: width * 0.14,
              height: 3.5,
              decoration: const BoxDecoration(
                color: Color(0xFF8C96A5),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(4)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The vibrant editorial Sana Learn screen canvas hosting the live Word Pop Captions animation.
class _SanaWordPopCanvas extends StatelessWidget {
  const _SanaWordPopCanvas({required this.word, required this.beat, required this.drift});
  final Word word;
  final Animation<double> beat, drift;

  // Sana's iconic warm studio yellow canvas + deep ink typography.
  static const _canvas = Color(0xFFF6E952);
  static const _ink = Color(0xFF111214);

  /// Builds 4–6 punchy caption tokens centered around [word.lemma] from its real example sentence.
  List<({String text, bool focus})> _tokens(Word w) {
    final raw = w.en.replaceAll(RegExp(r'[.,!?;:"]'), '').split(RegExp(r'\s+')).where((t) => t.isNotEmpty).toList();
    final stem = w.lemma.toLowerCase().substring(0, min(w.lemma.length, max(3, w.lemma.length - 2)));
    var hit = raw.indexWhere((t) => t.toLowerCase().contains(stem));
    if (hit < 0) {
      return [
        (text: w.lemma, focus: true),
        (text: '·', focus: false),
        for (final part in w.tr.split(',').first.trim().split(RegExp(r'\s+')).take(2)) (text: part, focus: false),
      ];
    }
    // Window of up to 5 words centered on the target vocabulary word so it always fits cleanly.
    const maxWords = 5;
    final start = (hit - 2).clamp(0, max(0, raw.length - maxWords)).toInt();
    final end = min(raw.length, start + maxWords);
    return [
      for (var i = start; i < end; i++) (text: raw[i], focus: i == hit),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final tokens = _tokens(word);
    return ColoredBox(
      color: _canvas,
      child: LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth, compact = w < 250;
          return Stack(
            children: [
              // Subtle top browser chrome matching Sana's clean toolbar
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: compact ? 18 : 22,
                child: Container(
                  color: const Color(0xF5FFFFFF),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    children: [
                      const _Dot(Color(0xFFFF5F56)),
                      const SizedBox(width: 4),
                      const _Dot(Color(0xFFFFBD2E)),
                      const SizedBox(width: 4),
                      const _Dot(Color(0xFF27C93F)),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(color: const Color(0x14000000), borderRadius: BorderRadius.circular(4)),
                        child: Text(
                          'Hafızamda',
                          textScaler: TextScaler.noScaling,
                          style: TextStyle(fontSize: compact ? 6.5 : 7.5, fontWeight: FontWeight.w600, color: const Color(0xFF475569)),
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: Ice.button, borderRadius: BorderRadius.circular(5)),
                        child: Text(
                          'FSRS',
                          textScaler: TextScaler.noScaling,
                          style: TextStyle(fontSize: compact ? 6.5 : 7.5, fontWeight: FontWeight.w700, color: const Color(0xFFFFFFFF)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Floating Sana-style collaborative tag pills tucked cleanly in the margins away from the headline
              AnimatedBuilder(
                animation: drift,
                builder: (_, _) {
                  final dy = sin(drift.value * pi) * 3;
                  return Stack(children: [
                    Positioned(left: w * 0.06, top: (compact ? 22 : 27) + dy, child: _TagPill('YDS', const Color(0xFF2E9E5B), compact)),
                    Positioned(right: w * 0.06, top: (compact ? 22 : 27) - dy * 0.8, child: _TagPill('YÖKDİL', Ice.button, compact)),
                    Positioned(left: w * 0.06, bottom: (compact ? 36 : 42) - dy * 0.6, child: _TagPill('IELTS', const Color(0xFF7C5CFC), compact)),
                  ]);
                },
              ),
              // Center Word Pop Captions kinetic stage
              Positioned.fill(
                top: compact ? 22 : 28,
                bottom: compact ? 32 : 40,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 18),
                  child: AnimatedBuilder(
                    animation: beat,
                    builder: (_, _) => FittedBox(
                      fit: BoxFit.scaleDown,
                      child: SizedBox(
                        width: max(120, w - (compact ? 24 : 36)),
                        child: _WordPopStage(
                          word: word,
                          tokens: tokens,
                          progress: beat.value,
                          compact: compact,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // Bottom floating white pill (Sana's signature crisp white bottom capsule)
              Positioned(
                left: 14,
                right: 14,
                bottom: compact ? 8 : 11,
                child: Center(
                  child: AnimatedBuilder(
                    animation: beat,
                    builder: (_, child) {
                      final p = const Interval(0.32, 0.52, curve: Curves.easeOutBack).transform(beat.value);
                      return Opacity(
                        opacity: p.clamp(0.0, 1.0),
                        child: Transform.translate(offset: Offset(0, 6 * (1 - p)), child: child),
                      );
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: compact ? 10 : 14, vertical: compact ? 5 : 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFFFF),
                        borderRadius: BorderRadius.circular(99),
                        boxShadow: const [BoxShadow(color: Color(0x1F000000), blurRadius: 10, offset: Offset(0, 3))],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 6,
                        children: [
                          Container(width: 6, height: 6, decoration: const BoxDecoration(color: Ice.button, shape: BoxShape.circle)),
                          Flexible(
                            child: Text(
                              '${word.lemma}  ·  ${word.tr.split(',').first.trim()}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textScaler: TextScaler.noScaling,
                              style: TextStyle(fontSize: compact ? 9.5 : 11, fontWeight: FontWeight.w700, color: _ink, letterSpacing: -0.2),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Word-by-word spring pop + active-word highlight (Word Pop Captions style).
class _WordPopStage extends StatelessWidget {
  const _WordPopStage({required this.word, required this.tokens, required this.progress, required this.compact});
  final Word word;
  final List<({String text, bool focus})> tokens;
  final double progress;
  final bool compact;

  static const _springPop = Cubic(0.34, 1.56, 0.64, 1.0);
  static const _ink = Color(0xFF111214);

  @override
  Widget build(BuildContext context) {
    final n = tokens.length;
    // Active word sweeps across tokens during 0.08..0.68, then locks onto the vocabulary word.
    final sweep = ((progress - 0.06) / 0.56 * n).floor();
    final focusIdx = tokens.indexWhere((t) => t.focus);
    final activeIdx = progress >= 0.62 && focusIdx >= 0 ? focusIdx : sweep.clamp(0, n - 1);

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          '${word.pos.toUpperCase()}  ·  /${word.ipa}/',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textScaler: TextScaler.noScaling,
          style: TextStyle(fontSize: compact ? 7.5 : 8.5, fontWeight: FontWeight.w700, letterSpacing: 0.9, color: const Color(0x99111214)),
        ),
        SizedBox(height: compact ? 5 : 7),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: compact ? 4 : 6,
          runSpacing: compact ? 3 : 5,
          children: [
            for (final (i, token) in tokens.indexed)
              () {
                final start = (i * 0.085).clamp(0.0, 0.55);
                final end = (start + 0.16).clamp(start + 0.05, 1.0);
                final raw = ((progress - start) / (end - start)).clamp(0.0, 1.0);
                final pop = _springPop.transform(raw);
                final scale = 0.68 + 0.32 * pop;
                final dy = 8.0 * (1 - raw);
                final isActive = i == activeIdx && raw > 0.15;
                final isFocus = token.focus;
                return Opacity(
                  opacity: raw,
                  child: Transform.translate(
                    offset: Offset(0, dy),
                    child: Transform.scale(
                      scale: isActive ? scale * 1.05 : scale,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 120),
                        padding: EdgeInsets.symmetric(horizontal: isActive ? (compact ? 6 : 8) : 2, vertical: compact ? 1.5 : 2.5),
                        decoration: BoxDecoration(
                          color: isActive
                              ? (isFocus ? _ink : const Color(0x26111214))
                              : const Color(0x00000000),
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: Text(
                          token.text,
                          textScaler: TextScaler.noScaling,
                          style: TextStyle(
                            fontSize: compact ? 15 : 19,
                            height: 1.12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.6,
                            color: isActive && isFocus
                                ? const Color(0xFFF6E952)
                                : isFocus
                                    ? _ink
                                    : const Color(0xC9111214),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }(),
          ],
        ),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot(this.color);
  final Color color;
  @override
  Widget build(BuildContext context) => Container(width: 5.5, height: 5.5, decoration: BoxDecoration(color: color, shape: BoxShape.circle));
}

class _TagPill extends StatelessWidget {
  const _TagPill(this.label, this.color, this.compact);
  final String label;
  final Color color;
  final bool compact;
  @override
  Widget build(BuildContext context) => Container(
        padding: EdgeInsets.symmetric(horizontal: compact ? 5 : 7, vertical: compact ? 2 : 2.5),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(99),
          boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 5, offset: Offset(0, 2))],
        ),
        child: Text(
          label,
          textScaler: TextScaler.noScaling,
          style: TextStyle(fontSize: compact ? 6.5 : 7.5, fontWeight: FontWeight.w700, color: const Color(0xFFFFFFFF), letterSpacing: 0.3),
        ),
      );
}

/// What the app does: a strip of four on a phone, with a line of explanation each where there is room.
class IntroFeatures extends StatelessWidget {
  const IntroFeatures({super.key});

  @override
  Widget build(BuildContext context) {
    final ice = Ice.of(context);
    final items = [
      (CupertinoIcons.sparkles, L.t(context, 'Öğren', 'Learn'), L.t(context, 'FSRS ile kalıcı tekrar', 'Lasting recall with FSRS')),
      (CupertinoIcons.checkmark_shield_fill, L.t(context, 'Kanıtla', 'Prove'), L.t(context, 'Uyarlanabilir hızlı kontrol', 'Adaptive quick checks')),
      (CupertinoIcons.doc_text_fill, L.t(context, 'Prova', 'Practise'), L.t(context, 'Sınav tipi sorular', 'Exam-style questions')),
      (CupertinoIcons.wifi_slash, L.t(context, 'Çevrimdışı', 'Offline'), L.t(context, 'Reklamsız, hesap şart değil', 'No ads, account optional')),
    ];
    Widget cell((IconData, String, String) item) => Frost(
          radius: 20,
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 4, children: [
            Row(spacing: 6, children: [
              Icon(item.$1, size: 16, color: ice.tint),
              Expanded(child: Text(item.$2, style: T.sub.bold.on(ice.ink))),
            ]),
            Text(item.$3, style: T.note.on(ice.ink2)),
          ]),
        );

    if (!isWide(context) && MediaQuery.textScalerOf(context).scale(10) <= 12) {
      return Frost(
        radius: 22,
        padding: const EdgeInsets.fromLTRB(4, 12, 4, 11),
        child: Row(children: [
          for (final (icon, title, _) in items)
            Expanded(
              child: Column(spacing: 5, children: [
                Icon(icon, size: 20, color: ice.tint),
                FittedBox(fit: BoxFit.scaleDown, child: Text(title, style: T.note.bold.on(ice.ink))),
              ]),
            ),
        ]),
      );
    }
    return Column(spacing: 10, children: [
      Row(crossAxisAlignment: CrossAxisAlignment.start, spacing: 10, children: [Expanded(child: cell(items[0])), Expanded(child: cell(items[1]))]),
      Row(crossAxisAlignment: CrossAxisAlignment.start, spacing: 10, children: [Expanded(child: cell(items[2])), Expanded(child: cell(items[3]))]),
    ]);
  }
}

/// Replayable standalone preview page accessible from Settings.
class IntroPreviewPage extends StatelessWidget {
  const IntroPreviewPage({super.key});
  @override
  Widget build(BuildContext context) {
    final ice = Ice.of(context);
    return SubPage(
      title: 'Hafızamda',
      footer: HeroButton(L.t(context, 'Devam Et', 'Continue'), onTap: () => Navigator.of(context).pop()),
      children: [
        Text(L.t(context, 'Akademik sınav kelimelerini günde birkaç dakikada öğren ve gerçekten bildiğini kanıtla.', 'Learn academic exam words in minutes a day, and prove you really know them.'), style: T.body.on(ice.ink2)),
        const IntroHero(bleed: 20),
        const IntroFeatures(),
      ],
    );
  }
}
