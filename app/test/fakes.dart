import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:dilsinavihazirlik/data/db.dart';
import 'package:dilsinavihazirlik/data/words.dart';
import 'package:dilsinavihazirlik/logic/store.dart';
import 'package:dilsinavihazirlik/services/services.dart';
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform;

class FakeSpeech implements Speech {
  final said = <String>[];
  @override
  Future<void> say(String english) async => said.add(english);
}

class FakeFiles implements Files {
  String? shared, chosen;
  Uint8List? pickedImage;
  @override
  Future<void> share(String name, String text, Rect? from) async => shared = text;
  @override
  Future<String?> open() async => chosen;
  @override
  Future<Uint8List?> pickImage() async => pickedImage;
}

class FakeReminders implements Reminders {
  bool allow = true;
  List<DateTime> planned = const [];
  bool plannedInEnglish = false;
  @override
  Future<bool> askPermission() async => allow;
  @override
  Future<void> schedule(List<DateTime> times, {required bool english}) async {
    planned = times;
    plannedInEnglish = english;
  }
}

class FakeHomeWidget implements HomeWidget {
  final updates = <({List<WidgetDay> days, String exam, int lasting, String iconId, bool english})>[];
  @override
  Future<void> update({
    required List<WidgetDay> days,
    required String exam,
    required int lasting,
    required String iconId,
    required bool english,
  }) async =>
      updates.add((days: days, exam: exam, lasting: lasting, iconId: iconId, english: english));
}

class FakeAppIconSwitcher implements AppIconSwitcher {
  final switched = <String>[];
  @override
  Future<bool> setIcon(String id) async {
    switched.add(id);
    return true;
  }
}

class FakeShop extends Shop {
  FakeShop({this.available = false, this.premium = false});
  @override
  bool available, premium;
  String? boughtFor;

  void grant(bool on) {
    premium = on;
    notifyListeners();
  }

  @override
  Future<List<Offer>> offers() async => const [(id: 'y', title: 'Yıllık', price: '₺699,99', period: 'yıl'), (id: 'm', title: 'Aylık', price: '₺99,99', period: 'ay')];
  @override
  Future<bool> buy(String offerId, String? userId) async {
    boughtFor = userId;
    grant(true);
    return true;
  }

  @override
  Future<bool> restore(String? userId) async => premium;
}

class FakeCloud extends Cloud {
  FakeCloud({this.email, this.available = true});
  @override
  String? email;
  bool online = true, deleted = false;
  int syncs = 0;
  List<LeagueRow> table = const [];

  @override
  final bool available;
  @override
  bool get signedIn => email != null;
  @override
  String? get userId => email == null ? null : 'u1';
  void _check() {
    if (!online) throw const AppError('İnternete bağlanılamadı.');
  }

  SocialProvider? lastSocial;

  /// The user closes the sheet of Apple or Google.
  bool closesSheet = false;
  @override
  SocialProvider? provider;
  @override
  List<SocialProvider> get providers => [
        if (available && defaultTargetPlatform == TargetPlatform.iOS) SocialProvider.apple,
        if (available) SocialProvider.google,
      ];
  @override
  bool get hasEmailCode => available;
  @override
  bool get hasLeague => available;
  @override
  bool get hasAi => available;

  @override
  Future<bool> signInWith(SocialProvider provider) async {
    _check();
    if (closesSheet) return false;
    lastSocial = this.provider = provider;
    email = '${provider.name}@example.com';
    notifyListeners();
    return true;
  }

  @override
  Future<void> sendCode(String email) async => _check();
  @override
  Future<void> verify(String email, String code) async {
    if (code != '123456') throw const AppError('Kod yanlış veya süresi dolmuş.');
    this.email = email;
    notifyListeners();
  }

  @override
  Future<String?> ensureUserId() async {
    _check();
    return userId ?? 'anon';
  }

  @override
  Future<void> signOut() async => email = null;
  @override
  Future<bool> deleteAccount() async {
    _check();
    if (closesSheet) return false;
    deleted = true;
    email = null;
    return true;
  }

  @override
  Future<void> sync(Db db, Profile profile, {required DateTime now}) async {
    _check();
    syncs++;
  }

  @override
  Future<List<LeagueRow>> league() async {
    _check();
    return table;
  }

  @override
  Future<String?> nickname({bool roll = false}) async => roll ? 'Sakin Vaşak 12' : 'Hızlı Martı 47';
  String myFriendCode = 'A7K9M2P4';
  List<FriendRow> friendTable = [(place: 1, nickname: 'Hızlı Martı 47', code: 'A7K9M2P4', xp: 120, isMe: true, tier: 0)];
  final aiCalls = <int>[];

  @override
  Future<String?> friendCode({bool roll = false}) async {
    _check();
    if (roll) myFriendCode = 'B8N3Q5R6';
    return myFriendCode;
  }

  @override
  Future<String> addFriend(String code) async {
    _check();
    if (code.trim().toUpperCase() == myFriendCode) throw const AppError('Kendi kodunu ekleyemezsin.');
    friendTable = [
      ...friendTable,
      (place: friendTable.length + 1, nickname: 'Bilge Baykuş 33', code: code.trim().toUpperCase(), xp: 80, isMe: false, tier: 0),
    ];
    return 'Bilge Baykuş 33';
  }

  @override
  Future<bool> removeFriend(String code) async {
    _check();
    final before = friendTable.length;
    friendTable = [for (final f in friendTable) if (f.code != code) f];
    return friendTable.length != before;
  }

  @override
  Future<List<FriendRow>> friends() async {
    _check();
    return friendTable;
  }

  @override
  Future<String> explainWord(int wordId) async {
    _check();
    aiCalls.add(wordId);
    return 'Bu kelime akademik metinlerde sık geçer ve bağlamla kolayca ayırt edilir.';
  }

  @override
  Future<List<Word>> downloadDeck(String deck) async => const [];
  @override
  Future<void> reportWord(int wordId, String reason) async => _check();
}

final realBook = File('assets/words.json').readAsStringSync();

class Fixture {
  Fixture({FakeShop? shop, FakeCloud? cloud, DateTime? at, Db? db})
      : shop = shop ?? FakeShop(),
        cloud = cloud ?? FakeCloud(),
        time = at ?? DateTime(2026, 11, 14, 19),
        db = db ?? Db.memory() {
    store = make();
  }
  final FakeShop shop;
  final FakeCloud cloud;
  final Db db;
  final speech = FakeSpeech();
  final files = FakeFiles();
  final reminders = FakeReminders();
  final homeWidget = FakeHomeWidget();
  final appIconSwitcher = FakeAppIconSwitcher();
  DateTime time;
  late Store store;

  Store make() => Store(db: db, book: WordBook.parse(realBook), cloud: cloud, shop: shop, reminders: reminders, speech: speech, files: files, homeWidget: homeWidget, appIconSwitcher: appIconSwitcher, clock: () => time);

  void later(Duration d) => time = time.add(d);

  /// Studies [n] cards of today's queue; every [missEvery]th is missed.
  void study(int n, {int missEvery = 0}) {
    var i = 0;
    for (final id in store.queue().take(n).toList()) {
      later(const Duration(seconds: 6));
      store.review(id, known: missEvery == 0 || ++i % missEvery != 0);
    }
    store.endRound();
    store.clearAchievementQueue();
  }
}
