import 'dart:math';

import 'package:dilsinavihazirlik/data/words.dart';
import 'package:dilsinavihazirlik/logic/questions.dart';
import 'package:dilsinavihazirlik/logic/store.dart';
import 'package:dilsinavihazirlik/main.dart';
import 'package:dilsinavihazirlik/screens/open.dart';
import 'package:dilsinavihazirlik/screens/profile.dart' show SwitchRow;
import 'package:dilsinavihazirlik/screens/question.dart';
import 'package:dilsinavihazirlik/screens/round.dart';
import 'package:dilsinavihazirlik/screens/swipe_guide.dart';
import 'package:dilsinavihazirlik/services/services.dart';
import 'package:dilsinavihazirlik/ui/backdrop.dart';
import 'package:dilsinavihazirlik/ui/l10n.dart';
import 'package:dilsinavihazirlik/ui/motion.dart';
import 'package:dilsinavihazirlik/ui/parts.dart';
import 'package:dilsinavihazirlik/ui/theme.dart';
import 'package:dilsinavihazirlik/ui/word_pop.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoSwitch;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

/// Pumps the whole app at a phone size. [still] switches animations off.
Future<void> open(WidgetTester t, Fixture f, {Size size = const Size(390, 844), double text = 1, bool still = true}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  t.platformDispatcher.textScaleFactorTestValue = text;
  t.platformDispatcher.accessibilityFeaturesTestValue = FakeAccessibilityFeatures(disableAnimations: still);
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearAllTestValues);
  await t.pumpWidget(App(store: f.store));
  await t.pump();
}

Future<void> tap(WidgetTester t, Finder f) async {
  await t.ensureVisible(f.first);
  await t.tap(f.first);
  await t.pump();
  await t.pump(const Duration(milliseconds: 500));
}

void main() {
  testWidgets('a new user picks an exam, sees the pop-up tour, then starts cards', (t) async {
    final f = Fixture();
    await open(t, f);
    expect(find.text('Kelimeleri gerçekten öğren.'), findsOneWidget);
    await tap(t, find.text('Başla'));
    await tap(t, find.text('Şimdilik atla'));
    await tap(t, find.text('YÖKDİL Sağlık'));
    await tap(t, find.text('Devam Et'));
    await tap(t, find.text('10'));
    await tap(t, find.text('Uygulamayı Keşfet'));
    await t.pump(const Duration(milliseconds: 500));
    expect((f.store.exam, f.store.goal, f.store.onboarded, f.store.tourDone), (Exam.yokdilSaglik, 10, true, false));
    // Lands on Home with interactive pop-up tutorial instead of jumping straight into cards.
    expect(find.text('Günlük hedefin burada'), findsOneWidget);
    await tap(t, find.text('Sonraki'));
    expect(find.text('Eşleştirme ve sınav soruları'), findsOneWidget);
    await tap(t, find.text('Sonraki'));
    expect(find.text('Hafıza durumunu takip et'), findsOneWidget);
    await tap(t, find.text('Sonraki'));
    expect(find.text('Profilini ve rozetlerini keşfet'), findsOneWidget);
    await tap(t, find.text('Hadi Başlayalım!'));
    expect(f.store.tourDone, true);
    await tap(t, find.text('Başla'));
    await t.pump(const Duration(seconds: 1));
    expect(find.text('0 / 10'), findsOneWidget);
    expect(find.text(f.store.book.words[f.store.queue().first]!.lemma), findsOneWidget);
    // The first card comes with a guide that shows which way means what; it takes the swipes until it is closed.
    expect(find.text('Kartları kaydır'), findsOneWidget);
    await t.dragFrom(const Offset(195, 600), const Offset(-200, 0));
    await t.pump();
    expect(f.store.cards, isEmpty);
    await tap(t, find.text('Anladım'));
    expect((f.store.swipeGuideDone, find.text('Kartları kaydır').evaluate().length), (true, 0));
    f.store = f.make();
    expect(f.store.swipeGuideDone, true);
    f.store.resetTour();
    expect((f.store.swipeGuideDone, f.store.tourDone), (false, false));
  });

  testWidgets('the swipe guide moves, and rests when less motion is asked for', (t) async {
    for (final still in [false, true]) {
      final f = Fixture()..store.finishOnboarding(markGuideDone: false);
      await t.pumpWidget(const SizedBox());
      await open(t, f, still: still);
      await t.pump(const Duration(seconds: 1));
      await tap(t, find.text('Başla'));
      await t.pump(const Duration(seconds: 1));
      final card = find.text('achieve'), seen = <Offset>{};
      for (var i = 0; i < 40; i++) {
        await t.pump(const Duration(milliseconds: 190));
        seen.add(t.getCenter(card));
      }
      final home = t.getCenter(find.byType(SwipeGuide));
      if (still) {
        expect(seen.length, 1);
      } else {
        expect(seen.map((o) => o.dx).reduce(max) - home.dx, greaterThan(30));
        expect(home.dx - seen.map((o) => o.dx).reduce(min), greaterThan(30));
        expect(seen.map((o) => o.dy).reduce(max) - seen.map((o) => o.dy).reduce(min), greaterThan(50));
      }
      await tap(t, find.text('Anladım'));
      expect(find.byType(SwipeGuide), findsNothing);
    }
  });

  testWidgets('every start begins on the welcome page; whoever is signed in goes from there to Today', (t) async {
    final f = Fixture(cloud: FakeCloud(email: 'a@example.com'))..store.finishOnboarding();
    f.store = f.make(); // The app was closed and opened again.
    await open(t, f);
    expect(find.text('Kelimeleri gerçekten öğren.'), findsOneWidget);
    expect(find.text('Yedekten geri yükle'), findsNothing);
    await tap(t, find.text('Devam Et'));
    expect((find.text('Hesabınla giriş yap').evaluate().length, find.text('Hangi sınava hazırlanıyorsun?').evaluate().length), (0, 0));
    expect(find.text('Bugün'), findsWidgets);
    // Coming back from the background is not a new start.
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pump();
    expect(find.text('Kelimeleri gerçekten öğren.'), findsNothing);
  });

  testWidgets('without an account the login comes after the welcome, and the exam is not asked again', (t) async {
    for (final button in ['Şimdilik atla', 'Google ile Giriş Yap']) {
      final f = Fixture()..store.finishOnboarding();
      f.store = f.make();
      await t.pumpWidget(const SizedBox());
      await open(t, f);
      await tap(t, find.text('Devam Et'));
      expect(find.text('Hesabınla giriş yap'), findsOneWidget);
      await tap(t, find.text(button));
      expect(find.text('Hangi sınava hazırlanıyorsun?'), findsNothing);
      expect(find.text('Bugün'), findsWidgets);
      expect(f.cloud.signedIn, button != 'Şimdilik atla');
    }
  });

  testWidgets('swipes answer, save and go back', (t) async {
    final f = Fixture()..store.finishOnboarding();
    await open(t, f);
    await tap(t, find.text('Başla'));
    final ids = f.store.queue();
    Finder card(int i) => find.text(f.store.book.words[ids[i]]!.lemma);
    await t.drag(card(0), const Offset(200, 0));
    await t.pump();
    expect((f.store.cards[ids[0]]!.lapses, find.text('1 / 30').evaluate().length), (0, 1));
    await t.drag(card(1), const Offset(-200, 0));
    await t.pump();
    expect(f.store.cards[ids[1]]!.lapses, 1);
    // Up and down mean the same as right. Every fourth known word opens a quick check, so not all four here.
    await t.drag(card(2), const Offset(0, -300));
    await t.pump();
    expect((f.store.cards.length, f.store.cards[ids[2]]!.lapses), (3, 0));
    await t.drag(card(3), const Offset(0, 300));
    await t.pump();
    expect((f.store.cards.length, f.store.cards[ids[3]]!.lapses), (4, 0));
    await t.drag(card(4), const Offset(40, 0));
    await t.pump();
    await t.drag(card(4), const Offset(-20, 60));
    await t.pump();
    expect(f.store.cards.length, 4, reason: 'a small drag is not an answer');
    // The star keeps the word and leaves the card where it is.
    await tap(t, find.bySemanticsLabel('Favorilere ekle'));
    expect(f.store.favourites, {ids[4]});
    expect(f.store.cards.length, 4);
    expect(find.bySemanticsLabel('Favorilerden çıkar'), findsOneWidget);
    await tap(t, find.text('Anlamını Göster'));
    expect(find.text(f.store.book.words[ids[4]]!.en), findsOneWidget);
    await tap(t, find.text('Bilmiyorum'));
    expect(f.store.cards.length, 5);
    await tap(t, find.text('Son kartı geri al'));
    expect(f.store.cards.length, 4);
    await tap(t, find.bySemanticsLabel('Turu kapat'));
    expect(find.text('Bugün'), findsWidgets);
    expect(f.store.rounds, 1);
    await t.pump(const Duration(seconds: 6));
  });

  testWidgets('a word from a real exam says so on the card, the word page and in the list', (t) async {
    final f = Fixture()..store.finishOnboarding(), book = f.store.book;
    Word word(String lemma) => book.words.values.firstWhere((w) => w.lemma == lemma);
    for (final (lemma, label) in [('deterioration', 'Çıkmış soru · YDS 2014/1'), ('agriculture', 'Çıkmış kelime · 12 sınavda')]) {
      final w = word(lemma);
      await t.pumpWidget(Directionality(
        textDirection: TextDirection.ltr,
        child: Scope(store: f.store, child: FlipCard(word: w, past: book.pastUse(w), flipped: false, onSay: () {})),
      ));
      expect(find.text(label), findsOneWidget);
    }
    await open(t, f);
    openWords(t.element(find.text('Başla')), WordFilter.past);
    await t.pumpAndSettle();
    await t.enterText(find.byType(EditableText), 'agriculture');
    await t.pumpAndSettle();
    await tap(t, find.text('agriculture').last);
    await t.pumpAndSettle();
    expect(find.textContaining('12 / $pastExams (YDS ve YDT, 2018–2026)'), findsOneWidget);
  });

  testWidgets('a whole round ends with the summary, checks included', (t) async {
    final f = Fixture()
      ..store.finishOnboarding()
      ..store.setGoal(10);
    await open(t, f);
    await tap(t, find.text('Başla'));
    for (var i = 0; i < 10; i++) {
      final w = f.store.book.words[f.store.queue().first]!;
      await tap(t, find.text('Anlamını Göster'));
      await tap(t, find.text('Biliyorum'));
      if (find.text('${w.lemma} ne demek?').evaluate().isNotEmpty) {
        await tap(t, find.text(w.tr).last);
        await t.pump(const Duration(seconds: 1));
      }
    }
    await t.pump(const Duration(seconds: 2));
    expect(find.text('Bugünlük tamam'), findsOneWidget);
    expect(find.text('10'), findsWidgets);
    await tap(t, find.text('Bitti'));
    expect(find.text('Bir Tur Daha'), findsOneWidget);
    await t.pump(const Duration(seconds: 6));
  });

  testWidgets('buying asks for no account and shows price and renewal', (t) async {
    final f = Fixture(shop: FakeShop(available: true))..store.finishOnboarding();
    await open(t, f);
    await tap(t, find.text('Profil'));
    await tap(t, find.text('Premium'));
    expect(find.text('Abone Ol: ₺699,99 / yıl'), findsOneWidget);
    await t.scrollUntilVisible(find.textContaining('kendiliğinden yenilenir'), 100, scrollable: find.byType(Scrollable).last);
    expect(find.text('Satın almayı geri yükle'), findsOneWidget);
    await t.scrollUntilVisible(find.text('Aylık abonelik'), -50, scrollable: find.byType(Scrollable).last);
    await tap(t, find.text('Aylık abonelik'));
    await tap(t, find.text('Abone Ol: ₺99,99 / ay'));
    expect((f.shop.boughtFor, f.store.unlimited), ('anon', true));
  });

  testWidgets('sign in, then delete the account', (t) async {
    final f = Fixture()..store.finishOnboarding();
    f.study(5);
    await open(t, f);
    await tap(t, find.text('Profil'));
    await tap(t, find.text('Hesap'));
    await tap(t, find.text('Giriş yap'));
    await tap(t, find.text('Kod Gönder'));
    expect(find.text('E-posta adresini kontrol et.'), findsOneWidget);
    await t.enterText(find.byType(EditableText), 'a@example.com');
    await tap(t, find.text('Kod Gönder'));
    await t.enterText(find.byType(EditableText), '000000');
    await tap(t, find.text('Onayla'));
    expect(find.textContaining('Kod yanlış'), findsOneWidget);
    await t.enterText(find.byType(EditableText), '123456');
    await tap(t, find.text('Onayla'));
    await t.pump(const Duration(seconds: 1));
    expect(find.text('a@example.com'), findsOneWidget);
    await tap(t, find.text('Hesabımı sil'));
    await tap(t, find.text('Kalıcı olarak sil'));
    await t.pump(const Duration(seconds: 1));
    expect((f.cloud.deleted, f.store.totalXp), (true, 0));
  });

  testWidgets('without a server the app is complete and offers nothing it cannot do', (t) async {
    final f = Fixture(cloud: FakeCloud(available: false))..store.finishOnboarding();
    f.store.setExam(Exam.yokdilFen);
    await open(t, f);
    expect(find.text('Lig'), findsNothing);
    await tap(t, find.text('Profil'));
    for (final absent in ['Premium', 'Hesap']) {
      expect(find.text(absent), findsNothing);
    }
    await tap(t, find.text('Verilerim'));
    expect(find.text('Giriş yap'), findsNothing);
    f.study(5);
    await tap(t, find.text('Verilerimi sil'));
    await tap(t, find.text('Kalıcı olarak sil'));
    await t.pump(const Duration(seconds: 1));
    expect((f.store.totalXp, f.store.unlimited), (0, true));
  });

  testWidgets('practice: ten questions, then the mistakes as cards', (t) async {
    final f = Fixture()..store.finishOnboarding();
    f.study(9);
    await open(t, f);
    expect(find.textContaining('9 / 10'), findsOneWidget);
    f.study(3);
    await t.pump();
    await tap(t, find.text('Sınav soruları'));
    for (var i = 0; i < 10; i++) {
      final q = t.widget<OptionList>(find.byType(OptionList)).question;
      expect(find.text(L.prompt(t.element(find.byType(OptionList)), q)), findsOneWidget);
      if (q.ask == Ask.gap) expect(find.text(q.word.enTr), findsOneWidget);
      await tap(t, find.text(q.options[i < 2 ? (q.right + 1) % 3 : q.right]).last);
      expect(find.text(i < 2 ? 'Doğrusu: ${q.options[q.right]}' : 'Doğru'), findsOneWidget);
      await tap(t, find.text('Devam Et'));
    }
    expect((find.text('8 / 10').evaluate().length, find.text('Prova bitti').evaluate().length), (1, 1));
    await tap(t, find.text('Yanlışları Çalış'));
    await t.pump(const Duration(seconds: 1));
    expect(find.text('0 / 2'), findsOneWidget);
    await t.pump(const Duration(seconds: 6));
  });

  testWidgets('a new user can take the level test first', (t) async {
    final f = Fixture();
    await open(t, f);
    await tap(t, find.text('Başla'));
    await tap(t, find.text('Şimdilik atla'));
    await tap(t, find.text('Devam Et'));
    await tap(t, find.text('Seviyemi ölç'));
    await t.pump(const Duration(seconds: 1));
    for (var i = 0; i < 20; i++) {
      final q = t.widget<OptionList>(find.byType(OptionList)).question;
      await tap(t, i < 4 ? find.text(q.options[q.right]) : find.text('Bilmiyorum'));
    }
    expect(find.text('Test bitti'), findsOneWidget);
    expect(find.textContaining('${f.store.later.length} kelimeyi sona aldık'), findsOneWidget);
    expect((f.store.later.length > 100, f.store.cards.length), (true, 0));
    await tap(t, find.text('Kartlara Başla'));
    await t.pump(const Duration(seconds: 1));
    expect(find.text('Anlamını Göster'), findsOneWidget);
  });

  testWidgets('name, bio and picture are saved and unlock profile achievement', (t) async {
    final f = Fixture()..store.finishOnboarding();
    await open(t, f);
    await tap(t, find.text('Profil'));
    await tap(t, find.text('Adını ekle'));
    await t.drag(find.byType(ListView).last, const Offset(0, -480));
    await t.pumpAndSettle();
    await tap(t, find.bySemanticsLabel('Roket'));
    await t.drag(find.byType(ListView).last, const Offset(0, -450));
    await t.pumpAndSettle();
    await t.enterText(find.byType(EditableText).first, 'Deniz');
    await t.enterText(find.byType(EditableText).last, 'YDS 90+ hedefi');
    await tap(t, find.text('Kaydet'));
    expect((f.store.name, f.store.bio, f.store.avatar, find.text('Deniz').evaluate().length), ('Deniz', 'YDS 90+ hedefi', 6, 1));
    expect(find.text('BAŞARIM AÇILDI'), findsOneWidget);
    expect(find.text('Kendi Tarzın'), findsOneWidget);
    await t.pump(const Duration(seconds: 5));
  });

  testWidgets('back up here, restore on a new phone; a wrong file changes nothing', (t) async {
    final a = Fixture(cloud: FakeCloud(available: false))..store.finishOnboarding();
    a.study(12);
    await open(t, a);
    await tap(t, find.text('Profil'));
    await tap(t, find.text('Verilerim'));
    await tap(t, find.text('Yedek al'));
    final b = Fixture(cloud: FakeCloud(available: false));
    b.files.chosen = 'not a backup';
    await t.pumpWidget(const SizedBox());
    await open(t, b);
    await tap(t, find.text('Yedekten geri yükle'));
    expect(find.textContaining('geçerli bir Hafızamda yedeği değil'), findsOneWidget);
    await tap(t, find.text('Tamam'));
    b.files.chosen = a.files.shared;
    await tap(t, find.text('Yedekten geri yükle'));
    expect(find.textContaining('12 kelime'), findsOneWidget);
    await tap(t, find.text('Vazgeç'));
    expect((b.store.cards.length, b.store.onboarded), (0, false));
    await tap(t, find.text('Yedekten geri yükle'));
    await tap(t, find.text('Yedeği Yükle'));
    await t.pump(const Duration(seconds: 1));
    expect((b.store.cards.length, b.store.totalXp, find.text('Bugün').evaluate().isNotEmpty), (12, a.store.totalXp, true));
  });

  testWidgets('moving between tabs: one screen left at the end, also after quick taps', (t) async {
    final f = Fixture(cloud: FakeCloud(available: false))..store.finishOnboarding();
    f.study(12);
    await open(t, f, still: false);
    await t.pump(const Duration(seconds: 2));
    Finder title(String s) => find.descendant(of: find.byType(Panes), matching: find.text(s));
    Finder tab(String s) => find.byWidgetPredicate((w) => w is Tap && w.label == s);
    await t.tap(tab('Özet'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 120));
    expect(find.byType(Panes), findsNWidgets(2), reason: 'both screens take part in the move');
    await t.tapAt(const Offset(195, 480)); // Where the old screen had its button.
    await t.pump(const Duration(milliseconds: 60));
    expect(find.byType(RoundScreen), findsNothing, reason: 'the leaving screen takes no taps');
    for (final s in ['Profil', 'Bugün', 'Özet', 'Profil', 'Bugün']) {
      await t.tap(tab(s));
      await t.pump(const Duration(milliseconds: 70));
    }
    await t.pump(const Duration(seconds: 1));
    await t.pump(const Duration(seconds: 1));
    expect(find.byType(Panes), findsOneWidget);
    expect(title('Bugün'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('a finished day is celebrated once; less motion switches it all off', (t) async {
    for (final still in [false, true]) {
      final f = Fixture(cloud: FakeCloud(available: false))
        ..store.finishOnboarding()
        ..store.setGoal(10);
      f.study(8);
      await t.pumpWidget(const SizedBox());
      await open(t, f, still: still);
      await t.pump(const Duration(seconds: 2));
      await tap(t, find.text('Devam Et'));
      await t.pump(const Duration(seconds: 1));
      for (var i = 0; i < 2; i++) {
        await tap(t, find.text('Anlamını Göster'));
        await tap(t, find.text('Bilmiyorum'));
        await t.pump(const Duration(milliseconds: 400));
      }
      expect(find.byType(Celebration), findsOneWidget);
      expect(find.text('Bugünlük tamam'), findsOneWidget);
      if (still) {
        await t.pump(const Duration(milliseconds: 50));
        expect(t.binding.transientCallbackCount, 0, reason: 'nothing moves');
      }
      await t.pump(const Duration(seconds: 6));
      await t.pump(const Duration(seconds: 1));
      expect(t.binding.transientCallbackCount, 0, reason: 'nothing keeps running');
      expect(t.takeException(), isNull);
    }
  });

  // Every main screen on a small phone, a phone and an open foldable, normal and very large text.
  for (final size in const [Size(320, 568), Size(390, 844), Size(852, 393), Size(700, 900), Size(890, 626), Size(984, 1092)]) {
    for (final text in const [1.0, 2.0]) {
      for (final platform in const [TargetPlatform.iOS, TargetPlatform.android]) {
        testWidgets('fits $size, text x$text, ${platform.name}', (t) async {
          debugDefaultTargetPlatformOverride = platform;
          try {
            final f = Fixture(cloud: FakeCloud(email: 'a@example.com'))..store.finishOnboarding();
            f.cloud.table = [for (var i = 1; i <= 30; i++) (place: i, nickname: 'Hızlı Martı $i', xp: 3000 - i * 40, isMe: i == 5, tier: 2)];
            f.study(20, missEvery: 4);
            await open(t, f, size: size, text: text);
            for (final tab in ['Özet', 'Lig', 'Profil', 'Kartlar']) {
              await tap(t, find.bySemanticsLabel(tab));
              expect(t.takeException(), isNull, reason: tab);
            }
            await tap(t, find.text('Anlamını Göster'));
            expect(t.takeException(), isNull, reason: 'back of the card');
            await tap(t, find.bySemanticsLabel('Turu kapat'));
            await tap(t, find.bySemanticsLabel('Bugün'));
            await tap(t, find.text('Sınav soruları'));
            for (var i = 0; i < 10; i++) {
              final q = t.widget<OptionList>(find.byType(OptionList)).question;
              await tap(t, find.text(q.options[(q.right + i) % 3]).last);
              expect(t.takeException(), isNull, reason: 'question ${q.word.lemma}, ${q.ask}');
              await tap(t, find.text('Devam Et'));
            }
            expect(t.takeException(), isNull, reason: 'practice result');
            await tap(t, find.text('Bitti'));
            await tap(t, find.bySemanticsLabel('Profil'));
            await tap(t, find.text('Adını ekle'));
            expect(t.takeException(), isNull, reason: 'edit profile');
            await t.pump(const Duration(seconds: 6));
          } finally {
            debugDefaultTargetPlatformOverride = null;
          }
        });
      }
    }
  }

  testWidgets('tap targets are big enough and labelled', (t) async {
    final handle = t.ensureSemantics(), f = Fixture()..store.finishOnboarding();
    await open(t, f);
    for (final tab in ['Bugün', 'Özet', 'Lig', 'Profil']) {
      await tap(t, find.bySemanticsLabel(tab));
      await expectLater(t, meetsGuideline(androidTapTargetGuideline));
      await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
    }
    handle.dispose();
  });

  test('text colours are readable on the ice', () {
    double contrast(Color a, Color b) {
      final x = a.computeLuminance(), y = b.computeLuminance();
      return (x > y ? x + .05 : y + .05) / (x > y ? y + .05 : x + .05);
    }

    for (final ice in [Ice.light, Ice.night]) {
      for (final facet in ice.facets) {
        final surface = Color.alphaBlend(ice.mat, facet);
        for (final (name, c, min) in [('ink', ice.ink, 7.0), ('ink2', ice.ink2, 4.5), ('tint', ice.tint, 3.9), ('no', ice.no, 4.0)]) {
          expect(contrast(c, surface), greaterThanOrEqualTo(min), reason: '$name on $surface, dark ${ice.dark}');
          if (name != 'tint') expect(contrast(c, facet), greaterThanOrEqualTo(name == 'no' ? 3.0 : min - .7), reason: '$name on bare ice $facet, dark ${ice.dark}');
        }
      }
    }
  });

  testWidgets('a screen reader can answer without swiping', (t) async {
    final handle = t.ensureSemantics(), f = Fixture()..store.finishOnboarding();
    await open(t, f);
    await tap(t, find.text('Başla'));
    expect(find.byType(RoundGlass), findsNWidgets(2), reason: 'close and favourite');
    await tap(t, find.text('Anlamını Göster'));
    await tap(t, find.bySemanticsLabel(RegExp('^Biliyorum')));
    expect(f.store.cards, hasLength(1));
    handle.dispose();
    await t.pump(const Duration(seconds: 6));
  });

  testWidgets('only the tab bar blurs live; the simple look has no blur and no movement', (t) async {
    final f = Fixture(cloud: FakeCloud(available: false))..store.finishOnboarding();
    f.study(12);
    await open(t, f, still: false);
    await t.pump(const Duration(seconds: 3));
    expect(find.byType(BackdropFilter), findsOneWidget);
    await tap(t, find.byWidgetPredicate((w) => w is Tap && w.label == 'Profil'));
    await t.pump(const Duration(seconds: 2));
    await t.drag(find.byType(SingleChildScrollView).first, const Offset(0, -800));
    await t.pump(const Duration(milliseconds: 600));
    await tap(t, find.text('Ayarlar'));
    await t.pump(const Duration(seconds: 1));
    await t.scrollUntilVisible(find.widgetWithText(SwitchRow, 'Sade görünüm'), 200, scrollable: find.byType(Scrollable).last);
    await t.pump(const Duration(milliseconds: 300));
    await tap(t, find.descendant(of: find.widgetWithText(SwitchRow, 'Sade görünüm'), matching: find.byType(CupertinoSwitch)));
    expect(f.store.simple, isTrue);
    await t.pump(const Duration(seconds: 2));
    expect(find.byType(BackdropFilter), findsNothing);
    await tap(t, find.byWidgetPredicate((w) => w is RoundGlass && w.label == 'Geri'));
    await t.pump(const Duration(seconds: 1));
    expect(find.byType(BackdropFilter), findsNothing);
    await t.tap(find.byWidgetPredicate((w) => w is Tap && w.label == 'Özet'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 20));
    expect(find.byType(Panes), findsOneWidget, reason: 'the old screen is gone at once');
    expect(t.takeException(), isNull);
  });

  testWidgets('matching game pairs words and finishes cleanly', (t) async {
    final f = Fixture(cloud: FakeCloud(available: false))..store.finishOnboarding();
    await open(t, f);
    await tap(t, find.text('Eşleştirme oyunu'));
    expect(find.text('0 / 6'), findsOneWidget);
    final words = f.store.book.words.values.where((w) => find.text(w.lemma).evaluate().isNotEmpty).toList();
    expect(words, hasLength(6));
    for (final w in words) {
      await tap(t, find.text(w.lemma));
      await tap(t, find.text(w.tr));
    }
    expect(find.text('Hatasız eşleşti'), findsOneWidget);
    await tap(t, find.text('Bitti'));
    await t.pump(const Duration(seconds: 5));
    expect(t.takeException(), isNull);
  });

  testWidgets('custom lists can be created, filled and studied', (t) async {
    final f = Fixture(cloud: FakeCloud(available: false))..store.finishOnboarding();
    await open(t, f);
    await tap(t, find.text('Profil'));
    await tap(t, find.text('Listelerim'));
    await tap(t, find.text('Yeni Liste'));
    await t.enterText(find.byType(EditableText), 'Zor fiiller');
    await tap(t, find.text('Oluştur'));
    expect(find.text('Zor fiiller'), findsOneWidget);
    expect(f.store.customLists.single.name, 'Zor fiiller');
    await tap(t, find.byWidgetPredicate((w) => w is RoundGlass && w.label == 'Geri'));
    await tap(t, find.text('Kelimelerim'));
    final sorted = [for (final id in f.store.order) f.store.book.words[id]!]..sort((a, b) => a.lemma.compareTo(b.lemma));
    await tap(t, find.text(sorted.first.lemma));
    await t.drag(find.byType(ListView).last, const Offset(0, -400));
    await t.pumpAndSettle();
    await tap(t, find.text('Listeye ekle'));
    await tap(t, find.text('Zor fiiller'));
    expect(f.store.customLists.single.wordIds, contains(sorted.first.id));
    await t.pump(const Duration(seconds: 5));
    expect(t.takeException(), isNull);
  });

  testWidgets('friends tab adds and removes a friend by invite code', (t) async {
    final f = Fixture(cloud: FakeCloud(email: 'a@example.com'))..store.finishOnboarding();
    await open(t, f);
    await tap(t, find.bySemanticsLabel('Lig'));
    await tap(t, find.text('Arkadaşlar'));
    expect(find.text('A7K9-M2P4'), findsOneWidget);
    await tap(t, find.text('Kodla arkadaş ekle'));
    await t.enterText(find.byType(EditableText), 'Z9X8C7V6');
    await tap(t, find.text('Ekle'));
    await tap(t, find.text('Tamam'));
    expect(find.text('Bilge Baykuş 33'), findsOneWidget);
    await tap(t, find.byWidgetPredicate((w) => w is Tap && w.label == 'Bilge Baykuş 33 arkadaşlıktan çıkar'));
    expect(find.text('Bilge Baykuş 33'), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('AI explanation asks explicit consent before calling the server', (t) async {
    final f = Fixture(cloud: FakeCloud(email: 'a@example.com'))..store.finishOnboarding();
    await open(t, f);
    await tap(t, find.text('Profil'));
    await tap(t, find.text('Kelimelerim'));
    final sorted = [for (final id in f.store.order) f.store.book.words[id]!]..sort((a, b) => a.lemma.compareTo(b.lemma));
    await tap(t, find.text(sorted.first.lemma));
    await t.drag(find.byType(ListView).last, const Offset(0, -400));
    await t.pumpAndSettle();
    await tap(t, find.text('Yapay zekâ açıklaması'));
    expect(find.text('Onayla ve Açıkla'), findsOneWidget);
    await tap(t, find.text('Onayla ve Açıkla'));
    expect(f.store.aiConsent, true);
    expect(find.text('Sınav ipucu'), findsOneWidget);
    expect(f.cloud.aiCalls, [sorted.first.id]);
    expect(t.takeException(), isNull);
  });

  testWidgets('Sana laptop intro cycles real words with Word Pop Captions', (t) async {
    final f = Fixture(cloud: FakeCloud(available: false));
    await open(t, f, still: false);
    await t.pump(const Duration(milliseconds: 1400));
    expect(find.textContaining('mitigate'), findsWidgets);
    await t.pump(const Duration(milliseconds: 2800));
    expect(find.textContaining('ubiquitous'), findsWidgets);
    expect(t.takeException(), isNull);
  });

  Future<void> on(TargetPlatform platform, Future<void> Function() body) async {
    debugDefaultTargetPlatformOverride = platform;
    try {
      await body();
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  }

  test('a hundred different words pop by, and no line is much longer than another', () {
    final words = WordPop.pick(Fixture().store.book, Random(1));
    expect((words.length, words.toSet().length), (WordPop.count, WordPop.count));
    final lines = [for (var i = 0; i < words.length; i += WordPop.perLine) words[i].length + words[i + 1].length];
    expect(lines.reduce(max) - lines.reduce(min), lessThanOrEqualTo(4));
    expect(WordPop.pick(Fixture().store.book, Random(2)), isNot(words));
  });

  testWidgets('the words at the top go on by themselves, and stand still with less motion', (t) async {
    Set<String> seen() => {for (final e in find.descendant(of: find.byType(WordPop), matching: find.byType(Text)).evaluate()) (e.widget as Text).data!};
    await open(t, Fixture(), still: false);
    final first = seen();
    for (var i = 0; i < 60; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(seen().intersection(first), isEmpty);
    await t.pumpWidget(const SizedBox());
    await open(t, Fixture());
    final quiet = seen();
    await t.pump(const Duration(seconds: 6));
    expect(seen(), quiet);
  });

  testWidgets('iPhone offers Apple and Google, and closing the sheet changes nothing', (t) => on(TargetPlatform.iOS, () async {
        final f = Fixture();
        await open(t, f);
        await tap(t, find.text('Başla'));
        expect(find.text('Google ile Giriş Yap'), findsOneWidget);
        expect(find.text('Şimdilik atla'), findsOneWidget);
        f.cloud.closesSheet = true;
        await tap(t, find.text('Apple ile Giriş Yap'));
        expect((f.cloud.signedIn, find.text('Şimdilik atla').evaluate().length), (false, 1));
        f.cloud.closesSheet = false;
        await tap(t, find.text('Apple ile Giriş Yap'));
        expect(f.cloud.lastSocial, SocialProvider.apple);
        expect(find.text('Hangi sınava hazırlanıyorsun?'), findsOneWidget);
      }));

  testWidgets('Android offers Google only', (t) => on(TargetPlatform.android, () async {
        final f = Fixture();
        await open(t, f);
        await tap(t, find.text('Başla'));
        expect(find.text('Apple ile Giriş Yap'), findsNothing);
        f.cloud.online = false;
        await tap(t, find.text('Google ile Giriş Yap'));
        expect(find.text('İnternete bağlanılamadı.'), findsOneWidget);
        await tap(t, find.text('Tamam'));
        f.cloud.online = true;
        await tap(t, find.text('Google ile Giriş Yap'));
        expect(f.cloud.email, 'google@example.com');
        expect(find.text('Hangi sınava hazırlanıyorsun?'), findsOneWidget);
      }));

  testWidgets('without a server nobody is asked to sign in, and a signed-in user is not asked again', (t) async {
    await open(t, Fixture(cloud: FakeCloud(available: false)));
    await tap(t, find.text('Başla'));
    expect(find.text('Hangi sınava hazırlanıyorsun?'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await open(t, Fixture(cloud: FakeCloud(email: 'a@example.com')));
    await tap(t, find.text('Başla'));
    expect(find.text('Hangi sınava hazırlanıyorsun?'), findsOneWidget);
  });

  testWidgets('the profile has sign-out and account deletion right under the settings row', (t) async {
    final f = Fixture(cloud: FakeCloud(email: 'a@example.com')..provider = SocialProvider.apple)..store.finishOnboarding();
    f.study(5);
    await open(t, f);
    await tap(t, find.text('Profil'));
    final settings = t.getTopLeft(find.text('Ayarlar')).dy, out = t.getTopLeft(find.text('Çıkış yap')).dy;
    expect(out, inExclusiveRange(settings, t.getTopLeft(find.text('Hesabımı sil')).dy));
    await tap(t, find.text('Çıkış yap'));
    await tap(t, find.text('Çıkış Yap'));
    await t.pump(const Duration(seconds: 1));
    await tap(t, find.text('Tamam'));
    expect((f.cloud.signedIn, f.store.totalXp), (false, 0));
  });

  testWidgets('settings show how you are signed in, and sign you out', (t) async {
    final f = Fixture(cloud: FakeCloud(email: 'a@example.com')..provider = SocialProvider.apple)..store.finishOnboarding();
    f.study(5);
    await open(t, f);
    await tap(t, find.text('Profil'));
    await tap(t, find.text('Ayarlar'));
    expect(find.text('Apple ile giriş yapıldı'), findsOneWidget);
    expect(find.text('a@example.com'), findsOneWidget);
    await tap(t, find.text('Çıkış yap'));
    await tap(t, find.text('Vazgeç'));
    expect(f.cloud.signedIn, isTrue);
    // What is not on the server yet must not be lost.
    f.cloud.online = false;
    await tap(t, find.text('Çıkış yap'));
    await tap(t, find.text('Çıkış Yap'));
    await t.pump(const Duration(seconds: 1));
    expect(find.textContaining('henüz yedeklenmedi'), findsOneWidget);
    await tap(t, find.text('Tamam'));
    expect((f.cloud.signedIn, f.store.totalXp > 0), (true, true));
    f.cloud.online = true;
    await tap(t, find.text('Çıkış yap'));
    await tap(t, find.text('Çıkış Yap'));
    await t.pump(const Duration(seconds: 1));
    expect(find.text('Çıkış yapıldı.'), findsOneWidget);
    await tap(t, find.text('Tamam'));
    expect((f.cloud.signedIn, f.store.totalXp), (false, 0));
    expect(find.text('Giriş yap'), findsOneWidget);
  });

  testWidgets('settings delete the account, unless you stop at the sheet of Apple', (t) async {
    final f = Fixture(cloud: FakeCloud(email: 'a@example.com')..provider = SocialProvider.apple)..store.finishOnboarding();
    f.study(5);
    await open(t, f);
    await tap(t, find.text('Profil'));
    await tap(t, find.text('Ayarlar'));
    f.cloud.closesSheet = true;
    await tap(t, find.text('Hesabımı sil'));
    await tap(t, find.text('Kalıcı olarak sil'));
    await t.pump(const Duration(seconds: 1));
    expect((f.cloud.deleted, f.store.totalXp > 0), (false, true));
    f.cloud.closesSheet = false;
    await tap(t, find.text('Hesabımı sil'));
    await tap(t, find.text('Kalıcı olarak sil'));
    await t.pump(const Duration(seconds: 1));
    expect(find.text('Hesabın ve verilerin silindi.'), findsOneWidget);
    expect((f.cloud.deleted, f.store.totalXp), (true, 0));
  });

  testWidgets('Turkish and English language switcher updates UI live', (t) async {
    final f = Fixture(cloud: FakeCloud(available: false))..store.finishOnboarding();
    await open(t, f);
    expect(find.text('Bugün'), findsWidgets);
    await tap(t, find.text('Profil'));
    await tap(t, find.text('Ayarlar'));
    await tap(t, find.text('English'));
    await t.pump();
    expect(f.store.lang.code, 'en');
    expect(find.text('Wallpaper & Theme'), findsOneWidget);
    expect(find.text('App Language / Dil'), findsOneWidget);
    await tap(t, find.byWidgetPredicate((w) => w is RoundGlass && w.label == 'Back'));
    expect(find.text('Profile'), findsWidgets);
    expect(find.text('Achievements'), findsOneWidget);
    await tap(t, find.bySemanticsLabel('Today'));
    expect(find.text('Today'), findsWidgets);
  });

  testWidgets('achievements page opens and triggers unlock celebration animation', (t) async {
    final f = Fixture(cloud: FakeCloud(available: false))..store.finishOnboarding();
    await open(t, f);
    await tap(t, find.text('Profil'));
    await tap(t, find.text('Başarımlar'));
    expect(find.text('Başarım animasyonunu dene'), findsOneWidget);
    await tap(t, find.text('Başarım animasyonunu dene'));
    expect(find.text('BAŞARIM AÇILDI'), findsOneWidget);
    await tap(t, find.text('BAŞARIM AÇILDI'));
    expect(find.text('BAŞARIM AÇILDI'), findsNothing);
    await t.pump(const Duration(seconds: 5));
  });

  testWidgets('wallpaper themes, bokeh blur and 3D spatial motion can be configured in Settings', (t) async {
    final f = Fixture(cloud: FakeCloud(available: false))..store.finishOnboarding();
    await open(t, f);
    await tap(t, find.text('Profil'));
    await t.drag(find.byType(SingleChildScrollView).first, const Offset(0, -800));
    await t.pump(const Duration(milliseconds: 500));
    await tap(t, find.text('Ayarlar'));
    await tap(t, find.text('Arka Plan & Tema'));
    expect(find.text('Bokeh Buğulu'), findsOneWidget);
    await tap(t, find.text('Bokeh Buğulu'));
    expect(f.store.wallpaperBlur, closeTo(0.55, 0.01));
    await tap(t, find.text('Orijinal'));
    expect(f.store.wallpaperBlur, closeTo(0.0, 0.01));
    await tap(t, find.text('Bokeh'));
    expect(f.store.wallpaperBlur, closeTo(0.90, 0.01));
    await t.scrollUntilVisible(find.text('Kelime Takımyıldızı'), 250, scrollable: find.byType(Scrollable).last);
    await t.ensureVisible(find.text('Kelime Takımyıldızı'));
    await t.pump(const Duration(milliseconds: 300));
    await tap(t, find.text('Kelime Takımyıldızı'));
    expect(f.store.wallpaperIndex, 2);
    expect(t.takeException(), isNull);
  });

  testWidgets('leaving in the middle of a round updates the home screen widget', (t) async {
    final f = Fixture(cloud: FakeCloud(available: false))..store.finishOnboarding();
    await open(t, f);
    f.store.review(f.store.queue().first, known: true);
    f.homeWidget.updates.clear();
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    expect(f.homeWidget.updates.single.days.first.done, 1);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pump();
  });

  testWidgets('a drawing shows light paper by day and dark paper by night', (t) async {
    final f = Fixture(cloud: FakeCloud(available: false))..store.finishOnboarding();
    ColorFilter? filter() {
      final box = t.widget<DecoratedBox>(find.descendant(of: find.byType(WallpaperArt), matching: find.byType(DecoratedBox)).first);
      return (box.decoration as BoxDecoration).image!.colorFilter;
    }

    addTearDown(t.platformDispatcher.clearPlatformBrightnessTestValue);
    for (final (index, theme) in wallpaperThemes.indexed.where((e) => e.$2.asset != null)) {
      f.store.setWallpaper(index);
      for (final dark in const [false, true]) {
        t.platformDispatcher.platformBrightnessTestValue = dark ? Brightness.dark : Brightness.light;
        await open(t, f);
        expect(filter() == null, theme.darkArt == dark, reason: '${theme.id}, dark: $dark');
      }
    }
  });

  testWidgets('the appearance chosen in the app wins over the phone and survives a restart', (t) async {
    final f = Fixture(cloud: FakeCloud(available: false))..store.finishOnboarding();
    addTearDown(t.platformDispatcher.clearPlatformBrightnessTestValue);
    bool dark() => Ice.of(t.element(find.byType(WallpaperArt).first)).dark;
    t.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await open(t, f);
    expect(dark(), isTrue);
    await tap(t, find.text('Profil'));
    await t.drag(find.byType(SingleChildScrollView).first, const Offset(0, -800));
    await t.pump(const Duration(milliseconds: 500));
    await tap(t, find.text('Ayarlar'));
    await tap(t, find.text('Arka Plan & Tema'));
    await t.scrollUntilVisible(find.text('Telefon gibi'), 250, scrollable: find.byType(Scrollable).last);
    await tap(t, find.text('Açık'));
    expect(f.store.look, Look.light);
    expect(f.db.settings()['look'], 'light');
    expect(dark(), isFalse);
    await tap(t, find.text('Koyu'));
    t.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    await t.pump(const Duration(milliseconds: 400));
    expect(dark(), isTrue);
    expect(t.takeException(), isNull);
  });

  testWidgets('app icon switcher switches native icon and persists selection', (t) async {
    final f = Fixture(cloud: FakeCloud(available: false))..store.finishOnboarding();
    await open(t, f);
    await tap(t, find.text('Profil'));
    await t.drag(find.byType(SingleChildScrollView).first, const Offset(0, -800));
    await t.pump(const Duration(milliseconds: 500));
    await tap(t, find.text('Ayarlar'));
    await tap(t, find.text('Uygulama İkonu'));
    expect(find.text('10 Stüdyo 3D İkon'), findsOneWidget);
    await t.ensureVisible(find.text('Gökyüzü Mavisi'));
    await t.pump(const Duration(milliseconds: 300));
    await tap(t, find.text('Gökyüzü Mavisi'));
    expect(f.store.appIcon, 'v3');
    expect(f.appIconSwitcher.switched, contains('v3'));
    expect(f.homeWidget.updates.last.iconId, 'v3');
    expect(t.takeException(), isNull);
  });

  testWidgets('home screen widget studio shows live progress previews and refreshes widget', (t) async {
    final f = Fixture(cloud: FakeCloud(available: false))..store.finishOnboarding();
    f.study(6);
    await open(t, f);
    await tap(t, find.text('Profil'));
    await t.drag(find.byType(SingleChildScrollView).first, const Offset(0, -800));
    await t.pump(const Duration(milliseconds: 500));
    await tap(t, find.text('Ayarlar'));
    await tap(t, find.text('Ana Ekran Widget’ı'));
    expect(find.text('Orta Boy Widget (4×2 · iOS & Android)'), findsOneWidget);
    expect(find.text('GÜNÜN KELİMESİ'), findsOneWidget);
    await tap(t, find.text('Koyu Widget'));
    await t.scrollUntilVisible(find.text('Widget’ı Şimdi Güncelle'), 240, scrollable: find.byType(Scrollable).last);
    await tap(t, find.text('Widget’ı Şimdi Güncelle'));
    expect(find.text('Widget Güncellendi ✓'), findsOneWidget);
    expect(f.homeWidget.updates.last.days.first.done, 6);
    expect(f.homeWidget.updates.last.exam, 'YDS');
    expect(t.takeException(), isNull);
  });
}
