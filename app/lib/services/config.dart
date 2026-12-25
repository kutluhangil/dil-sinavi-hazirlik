/// Switches for the parts that need a server or a store account. Everything is off by default:
/// the app then runs entirely on the phone and hides sign-in and purchases.
///
/// Turn on at build time with the file that holds them all (see config/release.example.json):
/// flutter build ipa --dart-define-from-file=config/release.json
/// Only public values belong here; the server checks every request itself.
abstract final class Config {
  /// The address of our own server, without a slash at the end. Empty while accounts are switched off.
  static const server = String.fromEnvironment('SERVER_URL');

  /// Google is offered only when its client IDs are there. iOS needs its own next to the one of the server.
  static const googleWebClientId = String.fromEnvironment('GOOGLE_WEB_CLIENT_ID');
  static const googleIosClientId = String.fromEnvironment('GOOGLE_IOS_CLIENT_ID');

  static const revenueCatIos = String.fromEnvironment('RC_IOS_KEY');
  static const revenueCatAndroid = String.fromEnvironment('RC_ANDROID_KEY');
}
