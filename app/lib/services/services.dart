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
  Future<void> schedule(List<DateTime> times);
}

/// The user's own files: hands a copy to the share sheet, reads one they choose.
abstract class Files {
  Future<void> share(String name, String text, Rect? from);

  /// Null when the user cancels.
  Future<String?> open();

  /// Picks an image (profile avatar or cover banner) from device storage/gallery. Null when cancelled.
  Future<Uint8List?> pickImage() async => null;
}

/// Home screen widget bridge (Android AppWidget + iOS WidgetKit).
abstract class HomeWidget {
  Future<void> update({
    required int done,
    required int goal,
    required int streak,
    required String word,
    required String meaning,
    String exam = 'YDS',
    int lasting = 0,
    int xp = 0,
    String iconId = 'v1',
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
typedef Profile = ({Exam exam, DateTime? examDate, int goal, bool inLeague, bool aiConsent});

enum SocialProvider { apple, google }

/// Something the user can be told about, already in Turkish.
class AppError implements Exception {
  const AppError(this.message);
  final String message;
  @override
  String toString() => message;
}

abstract class Cloud extends ChangeNotifier {
  bool get available;

  /// Signed in with an e-mail address, not just an anonymous purchase id.
  bool get signedIn;
  String? get userId;
  String? get email;

  Future<void> sendCode(String email);
  Future<void> verify(String email, String code);
  Future<void> signInWith(SocialProvider provider);

  /// An anonymous id, so that buying never requires an account.
  Future<String?> ensureUserId();
  Future<void> signOut();
  Future<void> deleteAccount();

  Future<void> sync(Db db, Profile profile, {required DateTime now});
  Future<List<LeagueRow>> league();
  Future<String?> nickname({bool roll = false});
  Future<String?> friendCode({bool roll = false});
  Future<String> addFriend(String code);
  Future<bool> removeFriend(String code);
  Future<List<FriendRow>> friends();
  Future<String> explainWord(int wordId);
  Future<List<Word>> downloadDeck(String deck);
  Future<void> reportWord(int wordId, String reason);
}
