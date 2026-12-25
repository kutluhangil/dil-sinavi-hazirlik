import 'dart:math';

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';

import '../data/words.dart';
import 'falling_words.dart' show BadgeColour;
import 'l10n.dart';
import 'motion.dart';
import 'theme.dart';

/// A small stack of word cards. The front one gets its tick, flies off to the side and joins the back again:
/// what you learned is put away safely.
class WordCards extends StatefulWidget {
  const WordCards(this.words, {super.key, this.height = 250});

  /// At least four, or the same word would be on two cards.
  final List<Word> words;
  final double height;

  static const _lemmas = ['resilient', 'mitigate', 'eloquent', 'pragmatic', 'ubiquitous', 'alleviate', 'coherent', 'scrutiny'];

  static List<Word> pick(WordBook book) {
    final byLemma = {for (final w in book.words.values) w.lemma: w}, found = [for (final l in _lemmas) ?byLemma[l]];
    return found.length >= 4 ? found : book.words.values.take(6).toList();
  }

  @override
  State<WordCards> createState() => _WordCardsState();
}

class _WordCardsState extends State<WordCards> with SingleTickerProviderStateMixin {
  static const _shown = 4;
  static const _colours = [BadgeColour.lime, BadgeColour.pink, BadgeColour.blue, BadgeColour.mint, BadgeColour.orange, BadgeColour.purple];

  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 3000));
  int _front = 0;

  @override
  void initState() {
    super.initState();
    _c.addStatusListener((s) {
      if (s != AnimationStatus.completed) return;
      setState(() => _front++);
      _c.forward(from: 0);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (calm(context)) {
      _c
        ..stop()
        ..value = .5; // The tick is there, the card has not left yet.
    } else if (!_c.isAnimating) {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// Where a card lies that has [depth] cards in front of it.
  static (Offset, double, double) _place(double depth) => (Offset(depth * 15, -depth * 17), .09 * depth - .05, 1 - depth * .05);

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: RepaintBoundary(
          child: SizedBox(
            height: widget.height,
            child: Center(
              child: FittedBox(
                child: SizedBox(
                  width: 330,
                  height: 250,
                  child: AnimatedBuilder(
                    animation: _c,
                    builder: (context, _) {
                      final tick = Curves.easeOutBack.transform(((_c.value - .22) / .14).clamp(0.0, 1.0)), go = Curves.easeInOutCubic.transform(((_c.value - .68) / .32).clamp(0.0, 1.0));
                      return Stack(alignment: Alignment.center, children: [
                        for (var i = _shown - 1; i >= 0; i--)
                          () {
                            final (at, turn, size) = _place(i - (i == 0 ? 0 : go));
                            final leaves = i == 0 ? go : 0.0;
                            // The last card only appears as the others move up.
                            final seen = i == _shown - 1 ? go : 1 - ((leaves - .6) / .4).clamp(0.0, 1.0);
                            return Opacity(
                              opacity: seen.clamp(0, 1),
                              child: Transform.translate(
                                offset: at + Offset(-340 * leaves - 14, 30 - 26 * sin(leaves * pi)),
                                child: Transform.rotate(
                                  angle: turn - .32 * leaves,
                                  child: Transform.scale(
                                    scale: size,
                                    child: _Card(widget.words[(_front + i) % widget.words.length], _colours[(_front + i) % _colours.length], tick: i == 0 ? tick : 0),
                                  ),
                                ),
                              ),
                            );
                          }(),
                      ]);
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

class _Card extends StatelessWidget {
  const _Card(this.word, this.colour, {required this.tick});
  final Word word;
  final BadgeColour colour;
  final double tick;

  @override
  Widget build(BuildContext context) {
    Text line(String s, TextStyle style, [double alpha = 1]) => Text(s, maxLines: 1, overflow: TextOverflow.ellipsis, textScaler: TextScaler.noScaling, style: style.on(colour.ink.withValues(alpha: alpha)));
    return Container(
      width: 250,
      height: 164,
      padding: const EdgeInsets.fromLTRB(20, 16, 16, 16),
      decoration: BoxDecoration(
        color: colour.fill,
        borderRadius: BorderRadius.circular(26),
        boxShadow: const [BoxShadow(color: Color(0x38000000), blurRadius: 22, offset: Offset(0, 10))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        line('/${word.ipa}/', T.note.bold, .8),
        const Spacer(),
        FittedBox(fit: BoxFit.scaleDown, child: line(word.lemma, T.large.copyWith(fontSize: 36, fontWeight: FontWeight.w800, letterSpacing: -1.3))),
        Row(spacing: 8, children: [
          Expanded(child: line(word.tr.split(RegExp('[,;]')).first, T.sub.bold, .85)),
          Opacity(
            opacity: tick.clamp(0, 1),
            child: Transform.scale(
              scale: .5 + .5 * tick,
              child: Container(
                padding: const EdgeInsets.fromLTRB(7, 4, 10, 4),
                decoration: BoxDecoration(color: colour.ink, borderRadius: BorderRadius.circular(99)),
                child: Row(mainAxisSize: MainAxisSize.min, spacing: 4, children: [
                  Icon(CupertinoIcons.checkmark_alt, size: 14, color: colour.fill),
                  Text(L.t(context, 'Yedeklendi', 'Backed up'), textScaler: TextScaler.noScaling, style: T.note.bold.on(colour.fill)),
                ]),
              ),
            ),
          ),
        ]),
      ]),
    );
  }
}
