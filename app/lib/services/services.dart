/// What the app needs from the outside world. Tests replace these with fakes.
library;

import 'dart:ui' show Rect;

import 'package:flutter/foundation.dart';

import '../data/db.dart';
import '../data/words.dart';

abstract class Speech {
  Future<void> say(String english);
}

abstract class Reminders {
  Future<bool> askPermission();

  /// Replaces every pending reminder with [times].
  Future<void> schedule(List<DateTime> times, {required bool english});
}

/// The user's own files: hands a copy to the share sheet, reads one they choose.
abstract class Files {
  Future<void> share(String name, String text, Rect? from);

  /// Null when the user cancels.
  Future<String?> open();

  /// Picks an image (profile photo or wallpaper) from device storage/gallery. Null when cancelled.
  Future<Uint8List?> pickImage() async => null;
}

/// What the home screen widget shows on one calendar day ([day] as in `dayOf`).
typedef WidgetDay = ({int day, int done, int goal, int streak, String word, String meaning});

/// Home screen widget bridge (Android AppWidget + iOS WidgetKit). The widget gets the coming
/// days in advance, so it turns the page at midnight without the app being opened.
abstract class HomeWidget {
  Future<void> update({
    required List<WidgetDay> days,
    required String exam,
    required int lasting,
    required String iconId,
    required bool english,
  });
}

/// Native dynamic launcher icon switcher (iOS alternate icons + Android activity-alias).
abstract class AppIconSwitcher {
  Future<bool> setIcon(String id);
}

typedef Offer = ({String id, String title, String price, String period});

/// Store purchases. [available] is false until store keys are configured.
abstract class Shop extends ChangeNotifier {
  bool get available;
  bool get premium;
  Future<List<Offer>> offers();

  /// Returns false when the user cancels.
  Future<bool> buy(String offerId, String? userId);
  Future<bool> restore(String? userId);
}

typedef LeagueRow = ({int place, String nickname, int xp, bool isMe, int tier});
typedef FriendRow = ({int place, String nickname, String code, int xp, bool isMe, int tier});

enum SocialProvider { apple, google }

/// Something the user can be told about, already in Turkish.
class AppError implements Exception {
  const AppError(this.message, [this.english]);
  final String message;

  /// Missing for what can only happen with the server, which opens in Turkish first.
  final String? english;
  @override
  String toString() => message;
}

/// Accounts and the backup of the progress. The parts below "Not open yet" have no server behind them:
/// their screens stay hidden until an implementation says otherwise.
abstract class Cloud extends ChangeNotifier {
  bool get available;

  /// What can be used to sign in on this phone, in the order of the buttons.
  List<SocialProvider> get providers;
  bool get canSignIn => providers.isNotEmpty || hasEmailCode;

  bool get signedIn;
  String? get userId;
  String? get email;

  /// How the user signed in; null for an e-mail code.
  SocialProvider? get provider;

  /// Shows the sheet of [provider] and waits for the session. False when the user closed the sheet.
  Future<bool> signInWith(SocialProvider provider);
  Future<void> signOut();

  /// Asks for a fresh confirmation first. False when the user closed that sheet; then nothing was deleted.
  Future<bool> deleteAccount();

  /// Brings the phone and the account to the same state.
  Future<void> sync(Db db, {required DateTime now});
  Future<void> reportWord(int wordId, String reason);

  // ---------- Not open yet ----------
  static const _closed = AppError('Bu bölüm şu an kapalı.', 'This part is switched off right now.');

  bool get hasEmailCode => false;
  Future<void> sendCode(String email) async => throw _closed;
  Future<void> verify(String email, String code) async => throw _closed;

  /// An id for a purchase, so that buying never requires an account.
  Future<String?> ensureUserId() async => userId;
  Future<List<Word>> downloadDeck(String deck) async => throw _closed;

  bool get hasAi => false;
  Future<String> explainWord(int wordId) async => throw _closed;

  bool get hasLeague => false;
  Future<List<LeagueRow>> league() async => throw _closed;
  Future<String?> nickname({bool roll = false}) async => throw _closed;
  Future<String?> friendCode({bool roll = false}) async => throw _closed;
  Future<String> addFriend(String code) async => throw _closed;
  Future<bool> removeFriend(String code) async => throw _closed;
  Future<List<FriendRow>> friends() async => throw _closed;
}
