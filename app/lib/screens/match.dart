import 'dart:async';
import 'dart:math';

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';

import '../data/words.dart';
import '../logic/session.dart' show Answer;
import '../ui/l10n.dart';
import '../ui/mascot.dart';
import '../ui/motion.dart';
import '../ui/parts.dart';
import '../ui/theme.dart';
import 'open.dart';
import 'round.dart';

/// Pairs English words with their Turkish meanings. Changes no FSRS schedule.
class MatchScreen extends StatefulWidget {
  const MatchScreen({super.key, this.only, this.title});
  final List<int>? only;
  final String? title;

  @override
  State<MatchScreen> createState() => _MatchScreenState();
}

class _MatchScreenState extends State<MatchScreen> {
  late List<Word> _left, _right;
  final Set<int> _matched = {}, _wrongWords = {};
  int? _pickLeft, _pickRight, _badLeft, _badRight;
  int _mistakes = 0;
  late DateTime _started;
  Duration? _elapsed;
  Timer? _flash;
  bool _ready = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    _ready = true;
    _reset();
  }

  @override
  void dispose() {
    _flash?.cancel();
    super.dispose();
  }

  void _reset() {
    _flash?.cancel();
    final words = Scope.read(context).matchWords(only: widget.only);
    _left = List.of(words);
    _right = List.of(words)..shuffle(Random());
    _matched.clear();
    _wrongWords.clear();
    _pickLeft = _pickRight = _badLeft = _badRight = null;
    _mistakes = 0;
    _elapsed = null;
    _started = DateTime.now();
  }

  void _tapLeft(int id) {
    if (_matched.contains(id) || _badLeft != null) return;
    if (_pickRight != null) return _check(id, _pickRight!);
    setState(() => _pickLeft = _pickLeft == id ? null : id);
  }

  void _tapRight(int id) {
    if (_matched.contains(id) || _badLeft != null) return;
    if (_pickLeft != null) return _check(_pickLeft!, id);
    setState(() => _pickRight = _pickRight == id ? null : id);
  }

  void _check(int leftId, int rightId) {
    final s = Scope.read(context);
    if (leftId == rightId) {
      buzz(s);
      setState(() {
        _matched.add(leftId);
        _pickLeft = _pickRight = null;
        if (_matched.length == _left.length) {
          _elapsed = DateTime.now().difference(_started);
          buzz(s, strong: true);
          s.recordMatchCompleted();
        }
      });
      return;
    }
    buzz(s, strong: true);
    setState(() {
      _mistakes++;
      _wrongWords.add(leftId);
      _badLeft = leftId;
      _badRight = rightId;
      _pickLeft = _pickRight = null;
    });
    _flash?.cancel();
    _flash = Timer(const Duration(milliseconds: 450), () {
      if (mounted) setState(() => _badLeft = _badRight = null);
    });
  }

  void _studyWrong() {
    final nav = Navigator.of(context)..pop();
    final ids = _wrongWords.toList();
    WidgetsBinding.instance.addPostFrameCallback((_) => openRound(nav.context, only: ids));
  }

  @override
  Widget build(BuildContext context) {
    final ice = Ice.of(context), finished = _left.isNotEmpty && _matched.length == _left.length;
    return ColoredBox(
      color: ice.bg,
      child: Stack(children: [
        const Positioned.fill(child: IceBackground()),
        if (finished && _mistakes == 0) const Positioned.fill(child: Celebration()),
        Positioned.fill(
          child: SlideSwitch(
            index: finished ? 1 : 0,
            axis: Axis.vertical,
            child: _left.isEmpty
                ? SubPage(title: widget.title ?? L.t(context, 'Eşleştirme', 'Matching'), children: [
                    Text(L.t(context, 'Eşleştirme için en az iki farklı kelime gerekir.', 'Matching needs at least two different words.'), style: T.body.on(ice.ink2)),
                  ])
                : finished
                    ? _result(context)
                    : _board(context),
          ),
        ),
      ]),
    );
  }

  Widget _board(BuildContext context) {
    final ice = Ice.of(context), safe = MediaQuery.paddingOf(context);
    Widget tile({required Word w, required String text, required bool english, required bool done, required bool active, required bool bad, required VoidCallback onTap}) {
      const white = Color(0xFFFFFFFF);
      final bg = done
          ? ice.soft
          : bad
              ? Ice.danger
              : active
                  ? Ice.button
                  : Frost.surface(context);
      final fg = bad || active ? white : done ? ice.tint : ice.ink;
      return Tap(
        onTap: done ? null : onTap,
        selected: active,
        radius: 20,
        child: AnimatedContainer(
          duration: Duration(milliseconds: still(context) ? 0 : 180),
          constraints: const BoxConstraints(minHeight: 62),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: active ? Ice.button : bad ? Ice.danger : ice.edge, width: active || bad ? 1.5 : .75),
          ),
          alignment: Alignment.centerLeft,
          child: Row(spacing: 8, children: [
            Expanded(child: Text(text, locale: english ? const Locale('en', 'GB') : null, style: (english ? T.headline : T.sub).on(fg))),
            if (done) Icon(CupertinoIcons.checkmark_alt, size: 18, color: ice.tint, semanticLabel: L.t(context, 'eşleşti', 'matched')),
          ]),
        ),
      );
    }

    return Sides(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(children: [
            Padding(
              padding: EdgeInsets.fromLTRB(20, safe.top + 14, 20, 12),
              child: Row(spacing: 14, children: [
                RoundGlass(icon: CupertinoIcons.xmark, label: 'Oyunu kapat', onTap: () => Navigator.of(context).maybePop()),
                Expanded(flex: 4, child: ProgressBar(value: _matched.length / _left.length, label: L.t(context, '${_left.length} eşten ${_matched.length} tanesi tamam', '${_matched.length} of ${_left.length} pairs done'))),
                Flexible(child: ExcludeSemantics(child: FittedBox(fit: BoxFit.scaleDown, child: Text('${_matched.length} / ${_left.length}', style: T.sub.bold.on(ice.ink2))))),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(children: [
                Expanded(child: Text(widget.title ?? L.t(context, 'Eşleştirme oyunu', 'Matching game'), style: T.headline.on(ice.ink))),
                Text(_mistakes == 0 ? L.t(context, 'Hatasız', 'Flawless') : L.t(context, '$_mistakes hata', '$_mistakes mistakes'), style: T.sub.bold.on(_mistakes == 0 ? ice.ink2 : ice.no)),
              ]),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(20, 6, 20, safe.bottom + 24),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, spacing: 12, children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 10, children: [
                      for (final w in _left)
                        tile(w: w, text: w.lemma, english: true, done: _matched.contains(w.id), active: _pickLeft == w.id, bad: _badLeft == w.id, onTap: () => _tapLeft(w.id)),
                    ]),
                  ),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 10, children: [
                      for (final w in _right)
                        tile(w: w, text: w.tr, english: false, done: _matched.contains(w.id), active: _pickRight == w.id, bad: _badRight == w.id, onTap: () => _tapRight(w.id)),
                    ]),
                  ),
                ]),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _result(BuildContext context) {
    final ice = Ice.of(context), secs = max(1, _elapsed?.inSeconds ?? 1);
    final history = <Answer>[for (final w in _left) (word: w, known: !_wrongWords.contains(w.id))];
    final perfect = _mistakes == 0;
    return Panes(
      nav: false,
      centered: true,
      left: [
        const Center(child: MascotFloat(asset: MascotFloat.trophy, size: 112, bob: 5)),
        Semantics(header: true, child: Text(perfect ? L.t(context, 'Hatasız eşleşti', 'Flawless match!') : L.t(context, 'Eşleştirme bitti', 'Match complete'), textAlign: TextAlign.center, style: T.large.on(ice.ink))),
        Text(
          perfect
              ? L.t(context, 'Hepsini tek seferde eşleştirdin.', 'You matched every single pair without a miss.')
              : L.t(context, 'Tekrar planını değiştirmez. Takıldıklarını kartlarla çalışabilirsin.', 'Does not affect your review schedule. Study missed words as cards.'),
          textAlign: TextAlign.center,
          style: T.body.on(ice.ink2),
        ),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Metric('${_left.length}', L.t(context, 'çift', 'pairs'))),
          Expanded(child: Metric('$_mistakes', L.t(context, 'hata', 'misses'))),
          Expanded(child: Metric('${secs}s', L.t(context, 'süre', 'time'))),
        ]),
        PrimaryButton(L.t(context, 'Tekrar Oyna', 'Play Again'), onTap: () => setState(_reset)),
        if (_wrongWords.isNotEmpty) LinkButton(L.t(context, 'Takıldıklarımı kartla çalış', 'Study missed words'), onTap: _studyWrong),
        LinkButton(L.t(context, 'Bitti', 'Done'), onTap: () => Navigator.of(context).pop()),
      ],
      right: [
        HistoryCard(history, limit: history.length, missed: L.t(context, 'Karıştı', 'Missed')),
      ],
    );
  }
}
