import 'package:dilsinavihazirlik/main.dart';
import 'package:dilsinavihazirlik/ui/lotus.dart';
import 'package:dilsinavihazirlik/ui/motion.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  Future<Fixture> open(WidgetTester t, {bool calm = false}) async {
    t.platformDispatcher.accessibilityFeaturesTestValue = FakeAccessibilityFeatures(disableAnimations: calm);
    addTearDown(t.platformDispatcher.clearAllTestValues);
    final f = Fixture(cloud: FakeCloud(available: false))..store.finishOnboarding();
    await t.pumpWidget(App(store: f.store));
    await t.pump(const Duration(seconds: 2));
    return f;
  }

  Future<void> wait(WidgetTester t, int ms) async {
    for (var i = 0; i < ms ~/ 100; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('the flower grows to the words done and reads them out', (t) async {
    final f = await open(t);
    f.study(11);
    await wait(t, 4000);
    expect(find.bySemanticsLabel('Bugün 30 kelimeden 11 tanesi tamam'), findsOneWidget);
    expect(find.descendant(of: find.byType(LotusProgress), matching: find.text('11')), findsOneWidget);
    expect(find.byType(Confetti), findsNothing);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('a full day ends in confetti, once', (t) async {
    final f = await open(t);
    f.study(30);
    expect(f.store.bloomDue, isTrue);
    await wait(t, 5500);
    expect(find.byType(Confetti), findsOneWidget);
    expect(f.store.bloomDue, isFalse);
    await wait(t, 4500);
    expect(find.byType(Confetti), findsNothing);
    // Another round and a restart do not repeat it.
    f.study(5);
    await wait(t, 5500);
    expect(find.byType(Confetti), findsNothing);
    expect(f.make().bloomDue, isFalse);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('with calm motion the flower is simply there', (t) async {
    final f = await open(t, calm: true);
    f.study(30);
    await t.pump();
    await t.pump();
    expect(find.descendant(of: find.byType(LotusProgress), matching: find.text('30')), findsOneWidget);
    expect(find.byType(Confetti), findsNothing);
    expect(f.store.bloomDue, isFalse);
    await t.pumpWidget(const SizedBox());
  });
}
