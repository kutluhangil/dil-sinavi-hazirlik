import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../data/cloud_copy.dart';
import '../data/db.dart';
import 'config.dart';
import 'services.dart';
import 'social.dart';

/// Accounts and the backup of the progress. `firebase/firestore.rules` lets each user reach only their own copy.
class FirebaseCloud extends Cloud {
  FirebaseCloud._(this._auth, this._store) {
    _sub = _auth?.userChanges().map((u) => u?.uid).distinct().listen((_) => notifyListeners(), onError: (Object _) {});
  }

  static Future<FirebaseCloud> start() async {
    final options = Config.firebase;
    if (options == null) return FirebaseCloud._(null, null);
    try {
      await Firebase.initializeApp(options: options);
      // The phone has its own database; a second copy would only stay behind after signing out.
      final store = FirebaseFirestore.instance..settings = const Settings(persistenceEnabled: false);
      return FirebaseCloud._(FirebaseAuth.instance, store);
    } catch (e) {
      debugPrint('cloud unavailable: ${e.runtimeType}');
      return FirebaseCloud._(null, null);
    }
  }

  final FirebaseAuth? _auth;
  final FirebaseFirestore? _store;
  StreamSubscription<String?>? _sub;

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  static bool get _isApple => defaultTargetPlatform == TargetPlatform.iOS;

  User? get _user => _auth?.currentUser;
  User get _me => _user ?? (throw const AppError('Önce giriş yap.', 'Sign in first.'));
  DocumentReference<Map<String, dynamic>> _copy(String uid) => _store!.collection('users').doc(uid);

  @override
  bool get available => _auth != null;
  @override
  bool get signedIn => _user != null;
  @override
  String? get userId => _user?.uid;
  @override
  String? get email => _user?.email ?? _user?.providerData.firstOrNull?.email;
  @override
  SocialProvider? get provider => switch (_user?.providerData.firstOrNull?.providerId) {
        'apple.com' => SocialProvider.apple,
        'google.com' => SocialProvider.google,
        _ => null,
      };

  @override
  List<SocialProvider> get providers => [
        if (available && _isApple) SocialProvider.apple,
        if (available && Config.googleWebClientId.isNotEmpty && (!_isApple || Config.googleIosClientId.isNotEmpty)) SocialProvider.google,
      ];

  /// Turns every failure into one sentence the user can act on. Nothing personal is logged.
  Future<T> _guard<T>(Future<T> Function() body) async {
    try {
      return await body().timeout(const Duration(seconds: 25));
    } on AppError {
      rethrow;
    } on FirebaseException catch (e) {
      debugPrint('cloud call failed: ${e.plugin}/${e.code}');
      final (tr, en) = switch (e.code) {
        'network-request-failed' || 'unavailable' => ('İnternet bağlantısı yok.', 'No internet connection.'),
        'too-many-requests' || 'resource-exhausted' => ('Sunucu şu an yoğun. Biraz bekleyip tekrar dene.', 'The server is busy right now. Wait a little and try again.'),
        'account-exists-with-different-credential' => ('Bu e-postayla başka bir yöntemle hesap açılmış. O yöntemle giriş yap.', 'This e-mail already has an account with another method. Sign in with that one.'),
        'user-mismatch' => ('Bu, giriş yaptığın hesap değil. Aynı hesabı seç.', 'This is not the account you are signed in with. Choose the same one.'),
        'user-disabled' => ('Bu hesap kapatılmış. Destek adresine yaz.', 'This account is disabled. Write to support.'),
        'user-token-expired' || 'user-not-found' || 'unauthenticated' => ('Oturumun kapanmış. Yeniden giriş yap.', 'Your session has ended. Sign in again.'),
        _ when e is FirebaseAuthException => ('Giriş yapılamadı. Biraz sonra tekrar dene.', 'Sign-in failed. Try again in a little while.'),
        _ => ('Sunucuya ulaşılamadı. Biraz sonra tekrar dene.', 'The server could not be reached. Try again in a little while.'),
      };
      throw AppError(tr, en);
    } on TimeoutException {
      throw const AppError('Bağlantı çok yavaş. Biraz sonra tekrar dene.', 'The connection is very slow. Try again in a little while.');
    } catch (e) {
      debugPrint('cloud call failed: ${e.runtimeType}');
      throw const AppError('Sunucuya ulaşılamadı. Biraz sonra tekrar dene.', 'The server could not be reached. Try again in a little while.');
    }
  }

  // ---------- Account ----------
  static AuthCredential _credential(SocialProvider provider, SocialProof proof) => switch (provider) {
        SocialProvider.apple => OAuthProvider('apple.com').credential(idToken: proof.idToken, rawNonce: proof.nonce),
        SocialProvider.google => GoogleAuthProvider.credential(idToken: proof.idToken),
      };

  @override
  Future<bool> signInWith(SocialProvider provider) async {
    final auth = _auth;
    if (auth == null) throw const AppError('Hesap özelliği şu an kapalı.', 'Accounts are switched off right now.');
    // The user may take their time in the sheet, so only the server call is timed.
    final proof = await SocialSheets.open(provider);
    if (proof == null) return false;
    await _guard(() => auth.signInWithCredential(_credential(provider, proof)));
    return true;
  }

  @override
  Future<void> signOut() async {
    await _guard(() async => _auth?.signOut());
    await SocialSheets.forgetGoogle();
  }

  @override
  Future<bool> deleteAccount() async {
    final me = _me, by = provider;
    String? appleCode;
    if (by != null) {
      // Deleting needs a fresh confirmation. Apple also gives the code that takes back its permission only then.
      final proof = await SocialSheets.open(by);
      if (proof == null) return false;
      await _guard(() => me.reauthenticateWithCredential(_credential(by, proof)));
      appleCode = proof.appleCode;
    }
    if (appleCode != null) {
      try {
        await _auth!.revokeTokenWithAuthorizationCode(appleCode).timeout(const Duration(seconds: 15));
      } catch (e) {
        debugPrint('apple permission was not revoked: ${e.runtimeType}'); // Must not keep somebody's data here.
      }
    }
    await _guard(() async {
      final copy = _copy(me.uid), reports = await copy.collection('reports').get();
      final batch = _store!.batch()..delete(copy);
      for (final r in reports.docs) {
        batch.delete(r.reference);
      }
      await batch.commit();
    });
    await _guard(me.delete);
    await SocialSheets.forgetGoogle(revoke: true);
    return true;
  }

  // ---------- Sync ----------
  @override
  Future<void> sync(Db db, {required DateTime now}) => _guard(() async {
        final uid = _me.uid, first = db.settings()['account'] != uid;
        if (first) db.markFavouritesDirty();
        db.markSynced(now); // From here on an answer may be on the server, so it cannot be undone.
        final local = CloudCopy.of(db), hearts = db.dirtyFavourites(), doc = _copy(uid);

        final merged = await _store!.runTransaction((t) async {
          final data = (await t.get(doc)).data();
          if (data != null && (data['v'] as int) > CloudCopy.version) {
            throw const AppError('Yedeğin daha yeni bir sürümden. Uygulamayı güncelle.', 'Your backup comes from a newer version. Update the app.');
          }
          final old = (data?['data'] as Blob?)?.bytes;
          final next = (old == null ? const CloudCopy() : CloudCopy.read(old)).merge(local, favourites: hearts, first: first), bytes = next.write();
          if (old == null || !listEquals(old, bytes)) t.set(doc, {'v': CloudCopy.version, 'data': Blob(bytes), 'at': FieldValue.serverTimestamp()});
          return next;
        });

        db.cleanFavourites(hearts);
        merged.applyTo(db, first: first);
        db.set('account', uid);
      });

  // ---------- Mistakes in words ----------
  @override
  Future<void> reportWord(int wordId, String reason) =>
      _guard(() => _copy(_me.uid).collection('reports').doc('$wordId').set({'reason': reason, 'at': FieldValue.serverTimestamp()}));
}
