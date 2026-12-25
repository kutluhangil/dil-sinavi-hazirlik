import 'package:dilsinavihazirlik/data/words.dart';
import 'package:dilsinavihazirlik/logic/progress.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  test('known words day by day: right adds a word once, wrong takes it away', () {
    final p = Progress([
      (word: 1, day: 10, right: true),
      (word: 1, day: 11, right: true),
      (word: 2, day: 11, right: false),
      (word: 3, day: 12, right: true),
      (word: 1, day: 13, right: false),
      (word: 2, day: 13, right: true),
      (word: 1, day: 13, right: true),
    ], known: {1: 13, 2: 13, 3: 12, 9: 12}, today: 14); // 9 was studied on another phone.
    expect(p.last(6), [0, 1, 1, 3, 4, 4]);
    expect(p.last(2), [4, 4]);
    expect((p.firstDay, p.gained(2), p.gained(30)), (10, 1, 4));
    expect((p.accuracy(1), p.accuracy(2), p.accuracy(2, ago: 2)), (null, 2 / 3, 2 / 3));
  });

  test('the curve ends at the words known now, for real study over weeks', () {
    final f = Fixture();
    final start = f.time;
    for (var d = 0; d < 20; d++) {
      f.time = start.add(Duration(days: d));
      f.study(30, missEvery: 4);
    }
    final p = f.store.progress, known = f.store.knownWords.length;
    expect(known, greaterThan(50));
    expect((p.last(7).last, p.last(90).last, p.gained(90), p.last(90).first), (known, known, known, 0));
    expect(p.last(30).every((n) => n >= 0), true);
    expect(p.accuracy(7), inInclusiveRange(.5, .9));
    for (final e in Exam.values) {
      final x = f.store.examProgress(e);
      expect((x.known <= x.total, x.lasting <= x.total, x.known <= known), (true, true, true), reason: e.title);
    }
    expect(f.store.examProgress(f.store.exam).known, known);
  });

  test('before the first card there is nothing to show', () {
    final p = Fixture().store.progress;
    expect((p.firstDay, p.gained(7), p.accuracy(7)), (null, 0, null));
    expect(p.last(7), List.filled(7, 0));
  });
}
