import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data' show BytesBuilder;

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../data/cloud_copy.dart';
import '../data/db.dart';
import 'config.dart';
import 'services.dart';
import 'social.dart';

/// Where the session stays between two starts. Tests replace it.
abstract class SessionBox {
  Future<String?> read();
  Future<void> write(String? value);
}

class _Keychain implements SessionBox {
  static const _box = FlutterSecureStorage(iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock_this_device));
  static const _key = 'session';
  @override
  Future<String?> read() => _box.read(key: _key);
  @override
  Future<void> write(String? value) => value == null ? _box.delete(key: _key) : _box.write(key: _key, value: value);
}

typedef _Session = ({String token, String id, SocialProvider provider, String? email});
typedef _Reply = ({int status, Uint8List body, int version});

/// Accounts and the backup of the progress on our own server (folder `server`).
class ServerCloud extends Cloud {
  ServerCloud._(this._base, this._box, this._sheet, this._session);

  static Future<ServerCloud> start({
    String base = Config.server,
    SessionBox? box,
    Future<SocialProof?> Function(SocialProvider) sheet = SocialSheets.open,
  }) async {
    final keep = box ?? _Keychain();
    _Session? session;
    if (base.isNotEmpty) {
      try {
        if (await keep.read() case final text?) session = _read(jsonDecode(text) as Map<String, dynamic>);
      } catch (e) {
        debugPrint('session unreadable: ${e.runtimeType}'); // Signing in again puts it right.
      }
    }
    return ServerCloud._(base, keep, sheet, session);
  }

  static _Session _read(Map<String, dynamic> m) {
    final u = m['user'] as Map<String, dynamic>;
    return (token: m['token'] as String, id: u['id'] as String, provider: SocialProvider.values.byName(u['provider'] as String), email: u['email'] as String?);
  }

  final String _base;
  final SessionBox _box;
  final Future<SocialProof?> Function(SocialProvider) _sheet;
  _Session? _session;
  final _http = HttpClient()
    ..connectionTimeout = const Duration(seconds: 10)
    ..userAgent = 'Hafizamda';

  @override
  void dispose() {
    _http.close(force: true);
    super.dispose();
  }

  static bool get _isApple => defaultTargetPlatform == TargetPlatform.iOS;

  @override
  bool get available => _base.isNotEmpty;
  @override
  bool get signedIn => _session != null;
  @override
  String? get userId => _session?.id;
  @override
  String? get email => _session?.email;
  @override
  SocialProvider? get provider => _session?.provider;

  @override
  List<SocialProvider> get providers => [
        if (available && _isApple) SocialProvider.apple,
        if (available && Config.googleWebClientId.isNotEmpty && (!_isApple || Config.googleIosClientId.isNotEmpty)) SocialProvider.google,
      ];

  // ---------- Requests ----------
  static const _ended = AppError('Oturumun kapanmış. Yeniden giriş yap.', 'Your session has ended. Sign in again.');
  static const _down = AppError('Sunucuya ulaşılamadı. Biraz sonra tekrar dene.', 'The server could not be reached. Try again in a little while.');
  static const _refused = AppError('Giriş yapılamadı. Biraz sonra tekrar dene.', 'Sign-in failed. Try again in a little while.');

  Future<_Reply> _send(String method, String path, String? token, Object? json, Uint8List? bytes, int? version) async {
    final q = await _http.openUrl(method, Uri.parse('$_base$path'));
    q.followRedirects = false;
    if (token != null) q.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
    if (version != null) q.headers.set('copy-version', '$version');
    final body = json == null ? bytes : utf8.encode(jsonEncode(json));
    if (body != null) {
      q.headers.contentType = json == null ? ContentType.binary : ContentType.json;
      q.contentLength = body.length;
      q.add(body);
    }
    final r = await q.close(), all = BytesBuilder(copy: false);
    await r.forEach(all.add);
    return (status: r.statusCode, body: all.takeBytes(), version: int.tryParse(r.headers.value('copy-version') ?? '') ?? 0);
  }

  /// Turns every failure into one sentence the user can act on, except the [expected] ones. Nothing personal is logged.
  Future<_Reply> _ask(String method, String path, {String? token, Object? json, Uint8List? bytes, int? version, Set<int> expected = const {}}) async {
    final _Reply r;
    try {
      r = await _send(method, path, token, json, bytes, version).timeout(const Duration(seconds: 25));
    } on TimeoutException {
      throw const AppError('Bağlantı çok yavaş. Biraz sonra tekrar dene.', 'The connection is very slow. Try again in a little while.');
    } on IOException catch (e) {
      debugPrint('request failed: ${e.runtimeType}');
      throw const AppError('İnternet bağlantısı yok ya da sunucuya ulaşılamıyor.', 'There is no internet connection, or the server cannot be reached.');
    }
    if (r.status == 200 || r.status == 204 || expected.contains(r.status)) return r;
    debugPrint('request refused: ${r.status}');
    if (r.status == 401) {
      if (_session?.token == token) await _keep(null);
      throw _ended;
    }
    throw r.status == 429 ? const AppError('Sunucu şu an yoğun. Biraz bekleyip tekrar dene.', 'The server is busy right now. Wait a little and try again.') : _down;
  }

  String get _token => _session?.token ?? (throw const AppError('Önce giriş yap.', 'Sign in first.'));

  Future<void> _keep(Map<String, dynamic>? answer) async {
    final next = answer == null ? null : _read(answer);
    try {
      await _box.write(answer == null ? null : jsonEncode(answer));
    } catch (e) {
      debugPrint('session not stored: ${e.runtimeType}'); // It then lasts until the app is closed.
    }
    _session = next;
    notifyListeners();
  }

  // ---------- Account ----------
  static Map<String, Object?> _proof(SocialProvider by, SocialProof p) => {'provider': by.name, 'idToken': p.idToken, 'nonce': ?p.nonce};

  @override
  Future<bool> signInWith(SocialProvider provider) async {
    if (!available) throw const AppError('Hesap özelliği şu an kapalı.', 'Accounts are switched off right now.');
    // The user may take their time in the sheet, so only the server call is timed.
    final proof = await _sheet(provider);
    if (proof == null) return false;
    final r = await _ask('POST', '/v1/session', json: _proof(provider, proof), expected: {403});
    if (r.status == 403) throw _refused;
    await _keep(jsonDecode(utf8.decode(r.body)) as Map<String, dynamic>);
    return true;
  }

  @override
  Future<void> signOut() async {
    final token = _session?.token;
    if (token != null) await _ask('DELETE', '/v1/session', token: token, expected: {401});
    await _keep(null);
    await SocialSheets.forgetGoogle();
  }

  @override
  Future<bool> deleteAccount() async {
    final token = _token, by = provider!;
    // Deleting needs a fresh confirmation. Apple also gives the code that takes back its permission only then.
    final proof = await _sheet(by);
    if (proof == null) return false;
    final r = await _ask('POST', '/v1/account/delete', token: token, json: {..._proof(by, proof), 'appleCode': ?proof.appleCode}, expected: {403});
    if (r.status == 403) throw const AppError('Bu, giriş yaptığın hesap değil. Aynı hesabı seç.', 'This is not the account you are signed in with. Choose the same one.');
    await _keep(null);
    await SocialSheets.forgetGoogle(revoke: true);
    return true;
  }

  // ---------- Sync ----------
  @override
  Future<void> sync(Db db, {required DateTime now}) async {
    final token = _token, uid = _session!.id, first = db.settings()['account'] != uid;
    if (first) db.markFavouritesDirty();
    db.markSynced(now); // From here on an answer may be on the server, so it cannot be undone.
    final local = CloudCopy.of(db), hearts = db.dirtyFavourites();

    for (var i = 0; i < 4; i++) {
      final r = await _ask('GET', '/v1/copy', token: token), old = r.status == 200 ? r.body : null;
      final CloudCopy next;
      try {
        next = (old == null ? const CloudCopy() : CloudCopy.read(old)).merge(local, favourites: hearts, first: first);
      } on NewerCopy {
        throw const AppError('Yedeğin daha yeni bir sürümden. Uygulamayı güncelle.', 'Your backup comes from a newer version. Update the app.');
      } catch (e) {
        debugPrint('copy unreadable: ${e.runtimeType}');
        throw const AppError('Yedeğin okunamadı. Telefonundaki ilerleme duruyor; destek adresine yaz.', 'Your backup could not be read. The progress on this phone is safe; write to support.');
      }
      final bytes = next.write();
      if (old == null || !listEquals(old, bytes)) {
        final put = await _ask('PUT', '/v1/copy', token: token, bytes: bytes, version: r.version, expected: {412});
        if (put.status == 412) continue; // Another phone was faster: start again from what it wrote.
      }
      db.cleanFavourites(hearts);
      next.applyTo(db, first: first);
      db.set('account', uid);
      return;
    }
    throw _down;
  }

  // ---------- Mistakes in words ----------
  @override
  Future<void> reportWord(int wordId, String reason) => _ask('PUT', '/v1/reports/$wordId', token: _token, json: {'reason': reason});
}
