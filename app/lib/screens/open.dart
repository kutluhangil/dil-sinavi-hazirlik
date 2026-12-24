import 'package:material_ui/material_ui.dart' show MaterialPageRoute;
import 'package:flutter/widgets.dart';

import '../logic/session.dart';
import '../ui/l10n.dart';
import '../ui/motion.dart';
import '../ui/parts.dart';
import '../ui/theme.dart';
import 'exam.dart';
import 'lists.dart';
import 'match.dart';
import 'paywall.dart';
import 'quiz.dart';
import 'round.dart';
import 'words.dart';

/// Every way to move between screens, in one place.
enum WordFilter {
  all('Tümü'), past('Çıkmış'), weak('Zayıf'), favourites('Favori'), growing('Pekişiyor'), lasting('Kalıcı'), fresh('Yeni');

  const WordFilter(this.label);
  final String label;
}

Future<void> push(BuildContext c, Widget page) => Navigator.of(c).push(MaterialPageRoute<void>(builder: (_) => page));

Future<void> pushFocus(BuildContext c, Widget page) => Navigator.of(c).push(FocusRoute<void>(page));

void openExam(BuildContext c) => push(c, const ExamPage());
void openPaywall(BuildContext c) => push(c, const PaywallPage());
void openWords(BuildContext c, WordFilter f) => push(c, WordsPage(filter: f));
void openWord(BuildContext c, int id) => push(c, WordPage(id));
void openLists(BuildContext c) => push(c, const ListsPage());
void openMatch(BuildContext c, {List<int>? only, String? title}) => pushFocus(c, MatchScreen(only: only, title: title));

/// Opens today's cards, or an extra round when today is done. [only] studies exactly those words.
void openRound(BuildContext c, {List<int>? only}) {
  final s = Scope.read(c);
  final today = only ?? s.queue(), ids = today.isNotEmpty ? today : s.queue(limit: 10);
  if (ids.isEmpty) {
    push(c, const NothingLeftPage());
    return;
  }
  pushFocus(c, RoundScreen(session: Session(s, ids, trackGoal: only == null && today.isNotEmpty)));
}

void openPractice(BuildContext c) => pushFocus(c, QuizScreen.practice(Scope.read(c)));
void openPlacement(BuildContext c) => pushFocus(c, QuizScreen.placement(Scope.read(c)));

class NothingLeftPage extends StatelessWidget {
  const NothingLeftPage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context), ice = Ice.of(context), capped = !s.unlimited && s.unseen > 0;
    return SubPage(title: L.t(context, 'Bugünlük bu kadar', 'That is all for today'), footer: capped ? PrimaryButton(L.t(context, 'Premium\'a Bak', 'See Premium'), onTap: () => openPaywall(context)) : null, children: [
      Text(
          capped
              ? L.t(context, 'Bugünün yeni kelimelerini bitirdin. Yarın 15 yeni kelime daha açılır. Tekrarların her zaman ücretsiz.', 'You finished the new words of today. 15 more open tomorrow. Reviews are always free.')
              : L.t(context, 'Tekrarı gelen kelime kalmadı. Aralık bırakmak hatırlamayı güçlendirir; yarın devam edelim.', 'No reviews are due. A gap makes memory stronger; let us go on tomorrow.'),
          style: T.body.on(ice.ink2)),
    ]);
  }
}
