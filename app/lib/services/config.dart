import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform;

/// Switches for the parts that need a server or a store account. Everything is off by default:
/// the app then runs entirely on the phone and hides sign-in and purchases.
///
/// Turn on at build time with the file that holds them all (see config/release.example.json):
/// flutter build ipa --dart-define-from-file=config/release.json
/// Only public values belong here; the Firestore rules protect the data.
abstract final class Config {
  static const _project = String.fromEnvironment('FIREBASE_PROJECT');
  static const _sender = String.fromEnvironment('FIREBASE_SENDER');
  static const _iosKey = String.fromEnvironment('FIREBASE_IOS_KEY');
  static const _iosApp = String.fromEnvironment('FIREBASE_IOS_APP');
  static const _androidKey = String.fromEnvironment('FIREBASE_ANDROID_KEY');
  static const _androidApp = String.fromEnvironment('FIREBASE_ANDROID_APP');

  /// Null while accounts are switched off.
  static FirebaseOptions? get firebase {
    final ios = defaultTargetPlatform == TargetPlatform.iOS, app = ios ? _iosApp : _androidApp;
    if (_project.isEmpty || app.isEmpty) return null;
    return FirebaseOptions(
      apiKey: ios ? _iosKey : _androidKey,
      appId: app,
      messagingSenderId: _sender,
      projectId: _project,
      iosBundleId: ios ? 'app.dilsinavihazirlik' : null,
      iosClientId: ios && googleIosClientId.isNotEmpty ? googleIosClientId : null,
    );
  }

  /// Google is offered only when its client IDs are there. iOS needs its own next to the one of the server.
  static const googleWebClientId = String.fromEnvironment('GOOGLE_WEB_CLIENT_ID');
  static const googleIosClientId = String.fromEnvironment('GOOGLE_IOS_CLIENT_ID');

  static const revenueCatIos = String.fromEnvironment('RC_IOS_KEY');
  static const revenueCatAndroid = String.fromEnvironment('RC_ANDROID_KEY');
}
