import 'dart:typed_data';

import 'package:dilsinavihazirlik/data/cloud_copy.dart';
import 'package:dilsinavihazirlik/data/db.dart';
import 'package:flutter_test/flutter_test.dart';

final _t0 = DateTime.utc(2026, 12, 1);
CardRow _card(int id, {int hour = 0, int reps = 1}) => CardRow(
    wordId: id, due: _t0.add(const Duration(days: 3)), stability: 2.5, difficulty: 5.1, state: 2, reps: reps, lapses: 0, lastReview: _t0, updatedAt: _t0.add(Duration(hours: hour)));

/// A phone and what `ServerCloud.sync` does with it, with [server] in place of the real one.
class _Phone {
  final db = Db.memory();
  static Uint8List? server;
  static int writes = 0;

  void sync({void Function()? meanwhile}) {
    final first = db.settings()['account'] != 'u1';
    if (first) db.markFavouritesDirty();
    final local = CloudCopy.of(db), hearts = db.dirtyFavourites(), old = server;
    final merged = (old == null ? const CloudCopy() : CloudCopy.read(old)).merge(local, favourites: hearts, first: first), bytes = merged.write();
    if (old == null || !_same(old, bytes)) {
      server = bytes;
      writes++;
    }
    meanwhile?.call();
    db.cleanFavourites(hearts);
    merged.applyTo(db, first: first);
    db.set('account', 'u1');
  }

  static bool _same(Uint8List a, Uint8List b) => a.length == b.length && [for (var i = 0; i < a.length; i++) a[i] == b[i]].every((x) => x);
}

void main() {
  late _Phone a, b;
  setUp(() {
    _Phone.server = null;
    _Phone.writes = 0;
    (a, b) = (_Phone(), _Phone());
  });

  test('a new phone gets everything back', () {
    a.db
      ..putCard(_card(1))
      ..putCard(_card(2, hour: 4, reps: 3))
      ..setFavourite(2, true)
      ..putDay(20788, const DayRow(30, 420, true))
      ..set('exam', 'ielts')
      ..set('goal', '50')
      ..set('rounds', '7')
      ..set('unlocked_achievements', '["ten_words"]')
      ..set('name', 'Deniz');
    final list = a.db.createList('Sınav haftası', _t0);
    a.db.setListWord(list, 2, true);
    a.sync();
    b.sync();
    expect((b.db.cards()[2]!.reps, b.db.cards()[2]!.stability, b.db.cards()[1]!.updatedAt), (3, 2.5, _t0));
    expect(b.db.favourites(), {2});
    expect(b.db.days()[20788], const DayRow(30, 420, true));
    expect([b.db.lists().single.name, b.db.lists().single.wordIds], ['Sınav haftası', [2]]);
    final s = b.db.settings();
    expect((s['exam'], s['goal'], s['rounds'], s['unlocked_achievements']), ('ielts', '50', '7', '["ten_words"]'));
    expect(s['name'], isNull, reason: 'the name never leaves the phone');
  });

  test('the newer card wins on both phones, whichever syncs last', () {
    a.db.putCard(_card(1, hour: 1, reps: 1));
    b.db.putCard(_card(1, hour: 2, reps: 2));
    b.sync();
    a.sync();
    b.sync();
    expect((a.db.cards()[1]!.reps, b.db.cards()[1]!.reps), (2, 2));
  });

  test('nothing is written when nothing changed', () {
    a.db.putCard(_card(1));
    a.db.createList('Liste', _t0);
    a.sync();
    b.sync();
    a.sync();
    final revision = a.db.revision;
    a.sync();
    expect(_Phone.writes, 1);
    expect(a.db.revision - revision, lessThanOrEqualTo(1), reason: 'only the account mark');
  });

  test('a heart taken away on one phone goes on the other', () {
    a.db.setFavourite(1, true);
    a.db.setFavourite(2, true);
    a.sync();
    b.sync();
    b.db.setFavourite(1, false);
    b.sync();
    a.sync();
    expect([a.db.favourites(), b.db.favourites()], [{2}, {2}]);
  });

  test('progress made before signing in joins the account', () {
    a.db
      ..putCard(_card(1))
      ..putDay(5, const DayRow(10, 100, false))
      ..setListWord(a.db.createList('Fiiller', _t0), 1, true);
    a.sync();
    b.db
      ..putCard(_card(2))
      ..setFavourite(9, true)
      ..putDay(5, const DayRow(30, 90, true))
      ..set('exam', 'yds')
      ..setListWord(b.db.createList('Fiiller', _t0), 2, true)
      ..createList('Yeni', _t0);
    b.sync();
    a.sync();
    for (final p in [a, b]) {
      expect([p.db.cards().keys.toSet(), p.db.favourites(), p.db.days()[5]], [{1, 2}, {9}, const DayRow(30, 100, true)]);
      expect({for (final l in p.db.lists()) l.name: l.wordIds}, {'Fiiller': [1, 2], 'Yeni': <int>[]});
    }
    expect(b.db.settings()['exam'], 'yds', reason: 'the choice on this phone stays');
  });

  test('a list deleted later stays deleted', () async {
    final id = a.db.createList('Liste', _t0);
    a.sync();
    b.sync();
    await Future<void>.delayed(const Duration(milliseconds: 3));
    a.db.deleteList(id);
    a.sync();
    b.sync();
    expect(b.db.lists(), isEmpty);
  });

  test('what the user does during a sync is kept', () {
    a.db.putCard(_card(1, reps: 1));
    a.db.setFavourite(1, true);
    a.sync(meanwhile: () {
      a.db.putCard(_card(1, hour: 1, reps: 2));
      a.db.setFavourite(1, false);
      a.db.set('goal', '20');
    });
    expect([a.db.cards()[1]!.reps, a.db.favourites(), a.db.settings()['goal']], [2, <int>{}, '20']);
    a.sync();
    b.sync();
    expect([b.db.cards()[1]!.reps, b.db.favourites(), b.db.settings()['goal']], [2, <int>{}, '20']);
  });

  test('a damaged copy is refused instead of replacing progress', () {
    a.db.putCard(_card(1));
    _Phone.server = Uint8List.fromList([1, 2, 3]);
    expect(a.sync, throwsA(anything));
    expect((a.db.cards().length, _Phone.server!.length), (1, 3));
  });

  test('every word learned still fits well into one document', () {
    a.db.transaction(() {
      for (var i = 1; i <= 6000; i++) {
        a.db.putCard(CardRow(wordId: i, due: _t0.add(Duration(minutes: i * 7919 % 99991)), stability: i * 1.2345678901 % 97, difficulty: 1 + i * .7654321 % 9, state: 2, reps: i % 23, lapses: i % 5,
            lastReview: _t0.add(Duration(milliseconds: i * 104729)), updatedAt: _t0.add(Duration(milliseconds: i * 104729))));
      }
    });
    final size = CloudCopy.of(a.db).write().length;
    expect(size, lessThan(500000), reason: '$size bytes');
  });
}
