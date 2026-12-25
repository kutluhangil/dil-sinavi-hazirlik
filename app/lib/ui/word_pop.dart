import 'dart:math';

import 'package:flutter/widgets.dart';

import '../data/words.dart';
import 'falling_words.dart' show BadgeColour;
import 'motion.dart';
import 'theme.dart';

/// Large English words that pop in one after another without end, like captions of a video. The one being
/// "said" stands on a colour. With less motion one group simply stands there.
class WordPop extends StatefulWidget {
  const WordPop(this.words, {super.key});
  final List<String> words;

  static const count = 100, perLine = 2, lines = 2;

  /// [count] different words, chosen anew each time, that are short enough to stand next to each other.
  static List<String> pick(WordBook book, Random random) {
    final fit = {
      for (final deck in const ['akademik', 'uluslararasi'])
        for (final id in book.decks[deck] ?? const <int>[])
          if (book.words[id]?.lemma case final w? when _plain.hasMatch(w)) w,
    };
    final chosen = (fit.toList()..shuffle(random)).take(count).toList()..sort((a, b) => a.length - b.length);
    // A long word shares its line with a short one, so all lines need about the same room.
    final pairs = [for (var i = 0; i < chosen.length ~/ 2; i++) (i.isEven ? [chosen[i], chosen[chosen.length - 1 - i]] : [chosen[chosen.length - 1 - i], chosen[i]])]..shuffle(random);
    return [for (final p in pairs) ...p];
  }

  static final _plain = RegExp(r'^[a-z]{5,11}$');

  @override
  State<WordPop> createState() => _WordPopState();
}

class _WordPopState extends State<WordPop> with SingleTickerProviderStateMixin {
  static const _perGroup = WordPop.perLine * WordPop.lines;

  /// Share of the time of a group in which each word takes over, and in which the group leaves.
  static const _step = .21, _leave = .93;
  static const _pop = Cubic(.34, 1.56, .64, 1);

  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2700));
  int _group = 0;

  int get _groups => widget.words.length ~/ _perGroup;

  @override
  void initState() {
    super.initState();
    _c.addStatusListener((s) {
      if (s != AnimationStatus.completed) return;
      setState(() => _group = (_group + 1) % _groups);
      _c.forward(from: 0);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (calm(context) || _groups == 0) {
      _c
        ..stop()
        ..value = _step * (_perGroup - .5);
    } else if (!_c.isAnimating) {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _word(int i, double t, Ice ice) {
    final colour = BadgeColour.values[(_group * _perGroup + i) % BadgeColour.values.length];
    final age = t - i * _step, inn = (age / .13).clamp(0.0, 1.0), said = age >= 0 && (age < _step || i == _perGroup - 1);
    final out = Curves.easeIn.transform(((t - _leave) / (1 - _leave)).clamp(0.0, 1.0));
    return Opacity(
      opacity: min(1, inn * 2) * (1 - out),
      child: Transform.translate(
        offset: Offset(0, 16 * (1 - Curves.easeOut.transform(inn)) - 14 * out),
        child: Transform.scale(
          scale: .6 + .4 * _pop.transform(inn),
          child: DecoratedBox(
            decoration: BoxDecoration(color: said ? colour.fill : colour.fill.withValues(alpha: 0), borderRadius: BorderRadius.circular(14)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(11, 2, 11, 5),
              child: Text(
                widget.words[_group * _perGroup + i],
                textScaler: TextScaler.noScaling,
                style: T.large.copyWith(fontSize: 38, height: 1.14, fontWeight: FontWeight.w800, letterSpacing: -1.4).on(said ? colour.ink : ice.ink),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_groups == 0) return const SizedBox.shrink();
    final ice = Ice.of(context);
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, _) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (var line = 0; line < WordPop.lines; line++)
              SizedBox(
                height: 54,
                // The colour of the first word may stand in the margin, so the letters keep the line of the text below.
                child: Transform.translate(
                  offset: const Offset(-11, 0),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(children: [for (var i = 0; i < WordPop.perLine; i++) _word(line * WordPop.perLine + i, _c.value, ice)]),
                  ),
                ),
              ),
          ]),
        ),
      ),
    );
  }
}
