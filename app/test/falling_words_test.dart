import 'package:dilsinavihazirlik/data/words.dart';
import 'package:dilsinavihazirlik/main.dart';
import 'package:dilsinavihazirlik/screens/profile.dart';
import 'package:dilsinavihazirlik/ui/backdrop.dart';
import 'package:dilsinavihazirlik/ui/falling_words.dart';
import 'package:dilsinavihazirlik/ui/l10n.dart';
import 'package:dilsinavihazirlik/ui/parts.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'fakes.dart';

Fixture learner({int words = 25}) {
  final f = Fixture(cloud: FakeCloud(available: false))..store.finishOnboarding();
  f.store.finishTour();
  if (words > 0) f.study(words, missEvery: 5);
  return f;
}

Future<void> show(WidgetTester t, Fixture f, {bool still = false}) async {
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearAllTestValues);
  t.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(390, 844);
  t.platformDispatcher.accessibilityFeaturesTestValue = FakeAccessibilityFeatures(disableAnimations: still);
  await t.pumpWidget(App(store: f.store));
  await t.pump(const Duration(seconds: 1));
}

Finder tab(String s) => find.byWidgetPredicate((w) => w is Tap && w.label == s);

Future<void> run(WidgetTester t, int seconds) async {
  for (var i = 0; i < seconds * 20; i++) {
    await t.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  test('known words: the latest answer was right, newest first, and one miss takes a word out', () {
    final f = learner(words: 10), s = f.store, known = s.knownWords;
    expect(known, hasLength(8), reason: 'two of ten were missed');
    expect(known.every((w) => s.cards.containsKey(w.id)), isTrue);
    for (var i = 1; i < known.length; i++) {
      expect(s.cards[known[i - 1].id]!.lastReview.isBefore(s.cards[known[i].id]!.lastReview), isFalse);
    }
    f.time = f.time.add(const Duration(days: 1));
    s.review(known.first.id, known: false);
    expect(s.knownWords, isNot(contains(known.first)));
  });

  testWidgets('known words fall into the profile, come to rest, and then nothing runs', (t) async {
    await show(t, learner());
    await t.tap(tab('Profil'));
    await run(t, 12);
    expect(find.byType(FallingWords), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Bildiğin 20 kelimeden')), findsOneWidget);
    expect(t.binding.transientCallbackCount, 0, reason: 'a still pile costs no battery');
    expect(t.takeException(), isNull);
  });

  testWidgets('a shake wakes the pile, a trembling hand does not', (t) async {
    addTearDown(() => SpatialTiltHub.instance.force.value = SpatialTiltHub.upright);
    await show(t, learner());
    await t.tap(tab('Profil'));
    await run(t, 12);
    SpatialTiltHub.instance.force.value = const Offset(.05, 1.05);
    await t.pump();
    expect(t.binding.transientCallbackCount, 0);
    SpatialTiltHub.instance.force.value = const Offset(.4, -1.5);
    await t.pump();
    expect(t.binding.transientCallbackCount, greaterThan(0));
    SpatialTiltHub.instance.force.value = SpatialTiltHub.upright;
    await run(t, 12);
    expect(t.binding.transientCallbackCount, 0);
  });

  testWidgets('the page scrolls between the words; with less motion the words just lie there', (t) async {
    await show(t, learner(), still: true);
    await t.tap(tab('Profil'));
    await t.pump(const Duration(milliseconds: 500));
    expect(find.byType(FallingWords), findsOneWidget);
    expect(t.binding.transientCallbackCount, 0);
    final before = t.getTopLeft(find.byType(PortraitAvatar)).dy;
    await t.drag(find.byType(PortraitAvatar), const Offset(0, -200));
    await t.pump(const Duration(milliseconds: 500));
    expect(t.getTopLeft(find.byType(PortraitAvatar)).dy, lessThan(before - 100));
  });

  testWidgets('a new user sees what will come instead of an empty box', (t) async {
    await show(t, learner(words: 0), still: true);
    await t.tap(tab('Profil'));
    await t.pump(const Duration(milliseconds: 500));
    expect(find.byType(FallingWords), findsNothing);
    expect(find.text('Bildiğin kelimeler buraya dökülecek.'), findsOneWidget);
  });

  test('deleting my data also removes the photos', () {
    final f = learner(), s = f.store;
    s
      ..setProfileDetails(nameText: 'Deniz', bioText: 'YDS', avatarIndex: 1, photo: Uint8List.fromList([1, 2, 3]))
      ..setCustomWallpaper(Uint8List.fromList([4, 5, 6]));
    s.deleteAccount();
    expect((s.name, s.bio, s.photoBytes, s.wallpaperBytes), (null, null, null, null));
    expect(f.db.settings().keys.where((k) => k.endsWith('_b64')), isEmpty);
  });

  testWidgets('English leaves no Turkish behind on the screens of this version', (t) async {
    final f = learner();
    f.store.setLang(AppLang.en);
    expect(f.reminders.plannedInEnglish, isTrue);
    final content = {for (final w in f.store.book.words.values) ...[w.tr, w.enTr]}.toList()..sort((a, b) => b.length - a.length);
    final left = <String>{};
    final names = {for (final e in Exam.values) e.title};
    void check(String where) {
      expect(t.takeException(), isNull, reason: where);
      for (final e in find.byType(Text).evaluate()) {
        var text = (e.widget as Text).data ?? '';
        if (names.contains(text)) continue;
        for (final c in content.where(text.contains)) {
          text = text.replaceAll(c, '');
        }
        if (RegExp('[çğışöüÇĞİŞÖÜ]').hasMatch(text.replaceAll('YÖKDİL', '').replaceAll('Türkçe', ''))) left.add('$where: $text');
      }
    }

    Future<void> tap(Finder x) async {
      await t.ensureVisible(x.first);
      await t.pump(const Duration(milliseconds: 300));
      await t.tap(x.first);
      await t.pump();
      await t.pump(const Duration(milliseconds: 600));
    }

    Future<void> back() async {
      await t.binding.handlePopRoute();
      await t.pump();
      await t.pump(const Duration(milliseconds: 600));
    }

    await show(t, f, still: true);
    check('home');
    for (final name in ['Summary', 'Profile']) {
      await tap(tab(name));
      check(name);
    }
    for (final row in ['My Exam', 'My Words', 'My Lists', 'My Data', 'Settings']) {
      await tap(find.text(row));
      check(row);
      await back();
    }
    await tap(find.byType(PortraitAvatar));
    check('edit profile');
    await back();
    await tap(find.text('My Words'));
    await tap(find.text((f.store.order.map((id) => f.store.book.words[id]!.lemma).toList()..sort()).first));
    check('word');
    await back();
    await back();
    await tap(tab('Today'));
    await tap(find.text('Continue'));
    check('card');
    await tap(find.text('Show Meaning'));
    check('meaning');
    await t.pump(const Duration(seconds: 6));
    expect(left, isEmpty);
  });
}
