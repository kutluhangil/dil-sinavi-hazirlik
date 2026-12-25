import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dilsinavihazirlik/data/cloud_copy.dart';
import 'package:dilsinavihazirlik/data/db.dart';
import 'package:dilsinavihazirlik/services/server_cloud.dart';
import 'package:dilsinavihazirlik/services/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// The app's side of the account against the real server code (needs Node 24). Only the proofs are made up.
final _t0 = DateTime.utc(2026, 12, 1);
CardRow _card(int id) => CardRow(wordId: id, due: _t0, stability: 2.5, difficulty: 5.1, state: 2, reps: 1, lapses: 0, lastReview: _t0, updatedAt: _t0);

class _Box implements SessionBox {
  String? value;
  @override
  Future<String?> read() async => value;
  @override
  Future<void> write(String? v) async => value = v;
}

void main() {
  late Process node;
  late String base;
  setUpAll(() async {
    node = await Process.start('node', ['../server/for_app_test.mjs']);
    node.stderr.transform(utf8.decoder).listen(stderr.write);
    base = 'http://127.0.0.1:${await node.stdout.transform(utf8.decoder).transform(const LineSplitter()).first}';
  });
  tearDownAll(() => node.kill());

  /// [who] is the user the sheet hands over; null closes the sheet.
  Future<ServerCloud> phone(String? Function() who, {_Box? box}) => ServerCloud.start(
      base: base, box: box ?? _Box(), sheet: (_) async => who() == null ? null : (idToken: who()!, nonce: 'n', appleCode: 'code'));
  Matcher says(String text) => throwsA(isA<AppError>().having((e) => e.message, 'message', contains(text)));

  test('the session survives a new start, and signing out ends it', () async {
    final box = _Box(), c = await phone(() => 'ada', box: box);
    var told = 0;
    c.addListener(() => told++);
    expect(await c.signInWith(SocialProvider.google), isTrue);
    expect((c.signedIn, c.email, c.provider, told), (true, 'ada@example.com', SocialProvider.google, 1));
    final again = await phone(() => 'ada', box: box);
    expect((again.userId, again.email, again.provider), (c.userId, 'ada@example.com', SocialProvider.google));
    await again.signOut();
    expect((again.signedIn, box.value), (false, null));
    await expectLater(c.sync(Db.memory(), now: _t0), says('Oturumun kapanmış'));
    expect(c.signedIn, isFalse, reason: 'the server does not know this session any more');
  });

  test('a closed sheet changes nothing, a refused proof says so', () async {
    expect(await (await phone(() => null)).signInWith(SocialProvider.apple), isFalse);
    final c = await phone(() => 'bad');
    await expectLater(c.signInWith(SocialProvider.apple), says('Giriş yapılamadı'));
    expect(c.signedIn, isFalse);
  });

  test('two phones of one account get the same progress, also when they sync at once', () async {
    final a = await phone(() => 'eda'), b = await phone(() => 'eda'), da = Db.memory()..putCard(_card(1)), db = Db.memory()..putCard(_card(2));
    await a.signInWith(SocialProvider.apple);
    await b.signInWith(SocialProvider.apple);
    await Future.wait([a.sync(da, now: _t0), b.sync(db, now: _t0)]);
    await a.sync(da, now: _t0);
    await b.sync(db, now: _t0);
    expect(da.cards().keys, unorderedEquals([1, 2]));
    expect(db.cards().keys, unorderedEquals([1, 2]));
    expect(da.settings()['account'], a.userId);
    await a.reportWord(12, 'meaning');
  });

  test('deleting needs the same account and leaves nothing behind', () async {
    var who = 'can';
    final c = await phone(() => who), db = Db.memory()..putCard(_card(1));
    await c.signInWith(SocialProvider.apple);
    await c.sync(db, now: _t0);
    final id = c.userId;
    who = 'someone else';
    await expectLater(c.deleteAccount(), says('giriş yaptığın hesap değil'));
    expect(c.signedIn, isTrue);
    who = 'can';
    expect(await c.deleteAccount(), isTrue);
    expect(c.signedIn, isFalse);
    await c.signInWith(SocialProvider.apple);
    final empty = Db.memory();
    await c.sync(empty, now: _t0);
    expect(c.userId, isNot(id));
    expect(empty.cards(), isEmpty);
  });

  test('without a server there is no sign-in; without a connection it says so', () async {
    final off = await ServerCloud.start(base: '', box: _Box());
    expect((off.available, off.canSignIn, off.signedIn), (false, false, false));
    final far = await ServerCloud.start(base: 'http://127.0.0.1:1', box: _Box(), sheet: (_) async => (idToken: 'x', nonce: null, appleCode: null));
    await expectLater(far.signInWith(SocialProvider.google), says('İnternet bağlantısı yok'));
  });

  test('a damaged session or a copy of a later version does no harm', () async {
    expect((await phone(() => 'x', box: _Box()..value = '{"token":1}')).signedIn, isFalse);
    final later = gzip.encode(utf8.encode(jsonEncode({'v': CloudCopy.version + 1})));
    expect(() => CloudCopy.read(Uint8List.fromList(later)), throwsA(isA<NewerCopy>()));
  });
}
