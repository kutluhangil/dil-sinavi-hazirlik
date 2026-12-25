import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import 'config.dart';
import 'services.dart';

/// What a provider hands over to prove who the user is. The server checks [nonce] against the token.
typedef SocialProof = ({String idToken, String nonce, String? accessToken});

/// The sign-in sheets of Apple and Google themselves; no browser is opened.
/// Every call returns null when the user closes the sheet.
abstract final class SocialSheets {
  static String _nonce() {
    final r = Random.secure();
    return base64Url.encode([for (var i = 0; i < 32; i++) r.nextInt(256)]).replaceAll('=', '');
  }

  static String _hash(String nonce) => sha256.convert(utf8.encode(nonce)).toString();

  static Future<AuthorizationCredentialAppleID?> _apple({String? nonce}) async {
    try {
      // The name is not needed, so it is not asked for.
      return await SignInWithApple.getAppleIDCredential(scopes: const [AppleIDAuthorizationScopes.email], nonce: nonce);
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) return null;
      throw const AppError('Apple ile giriş açılamadı. Telefonunda Apple Hesabı ile oturum açık olduğundan emin ol.', 'Sign in with Apple did not open. Make sure you are signed in to your Apple Account on this phone.');
    } on SignInWithAppleException {
      throw const AppError('Apple ile giriş bu cihazda kullanılamıyor.', 'Sign in with Apple is not available on this device.');
    }
  }

  static Future<SocialProof?> apple() async {
    final nonce = _nonce(), c = await _apple(nonce: _hash(nonce));
    if (c == null) return null;
    final token = c.identityToken;
    if (token == null) throw _failed;
    return (idToken: token, nonce: nonce, accessToken: null);
  }

  /// A short-lived code with which the server can take back the permission at Apple.
  static Future<String?> appleCode() async => (await _apple())?.authorizationCode;

  static final _googleNonce = _nonce();
  static Future<void>? _googleReady;

  static Future<SocialProof?> google() async {
    final google = GoogleSignIn.instance;
    try {
      await (_googleReady ??= google.initialize(
        clientId: defaultTargetPlatform == TargetPlatform.iOS ? Config.googleIosClientId : null,
        serverClientId: Config.googleWebClientId,
        nonce: _hash(_googleNonce),
      ));
      final account = await google.authenticate();
      final token = account.authentication.idToken;
      if (token == null) throw _failed;
      final access = await account.authorizationClient.authorizationForScopes(const ['email']);
      return (idToken: token, nonce: _googleNonce, accessToken: access?.accessToken);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      throw _failed;
    }
  }

  /// The next sign-in asks for the account again.
  static Future<void> forgetGoogle({bool revoke = false}) async {
    if (_googleReady == null) return;
    try {
      await (revoke ? GoogleSignIn.instance.disconnect() : GoogleSignIn.instance.signOut());
    } catch (_) {} // Only a convenience; the session itself is already gone.
  }

  static const _failed = AppError('Giriş yapılamadı. Biraz sonra tekrar dene.', 'Sign-in failed. Try again in a little while.');
}
