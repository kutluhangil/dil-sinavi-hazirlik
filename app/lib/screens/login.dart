import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart' show SignInWithAppleButton, SignInWithAppleButtonStyle;

import '../services/services.dart';
import '../ui/l10n.dart';
import '../ui/parts.dart';
import '../ui/theme.dart';
import '../ui/word_cards.dart';
import 'account.dart';
import 'legal.dart';
import 'open.dart';
import 'words.dart';

/// The offer to sign in, right after the opening. It can always be skipped.
class LoginStep extends StatelessWidget {
  const LoginStep({super.key, required this.onContinue, required this.onBack});
  final VoidCallback onContinue, onBack;

  @override
  Widget build(BuildContext context) {
    final store = Scope.of(context), cloud = store.cloud, ice = Ice.of(context), wide = isWide(context), screen = MediaQuery.sizeOf(context).height;
    // On a low screen, or with very large letters, the buttons scroll with the page instead of filling it.
    final low = screen < 600 || MediaQuery.textScalerOf(context).scale(10) > 15;
    final cards = WordCards(WordCards.pick(store.book), height: wide ? 320 : (screen * .3).clamp(150, 290));
    final ways = [
      SocialSignIn(onDone: onContinue),
      if (cloud.hasEmailCode) ...[
        if (cloud.providers.isNotEmpty) const OrLine(),
        GlassButton(
          L.t(context, 'E-posta kodu ile devam et', 'Continue with an email code'),
          icon: CupertinoIcons.mail_solid,
          onTap: () async {
            await push(context, const SignInPage());
            if (context.mounted && cloud.signedIn) onContinue();
          },
        ),
      ],
      const LegalLinks(),
    ];
    return Panes(
      key: const ValueKey('login'),
      nav: false,
      centered: true,
      left: [
        if (!wide) cards,
        Semantics(header: true, child: Text(L.t(context, 'Hesabınla giriş yap', 'Sign in to your account'), style: T.large.on(ice.ink))),
        Text(
          L.t(context, 'İlerlemen yedeklenir, cihazların arasında kaldığın yerden devam edersin.', 'Your progress is backed up, and you pick up where you left off on any device.'),
          style: T.body.on(ice.ink2),
        ),
        Row(crossAxisAlignment: CrossAxisAlignment.start, spacing: 8, children: [
          Icon(CupertinoIcons.lock_fill, size: 15, color: ice.tint),
          Expanded(child: Text(L.t(context, 'Reklam ve izleme yok. Hesabını ve tüm verilerini istediğin an silebilirsin.', 'No ads, no tracking. Delete your account and all data anytime.'), style: T.note.on(ice.ink2))),
        ]),
        if (low) ...ways,
      ],
      right: [if (wide) cards],
      footer: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 10, children: [
        if (!low) ...ways,
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, spacing: 12, children: [
          LinkButton(L.t(context, 'Geri', 'Back'), alignment: Alignment.centerLeft, onTap: onBack),
          Flexible(child: LinkButton(L.t(context, 'Şimdilik atla', 'Skip for now'), alignment: Alignment.centerRight, onTap: onContinue)),
        ]),
      ]),
    );
  }
}

class LegalLinks extends StatelessWidget {
  const LegalLinks({super.key});
  @override
  Widget build(BuildContext context) => Tap(
        onTap: () => push(context, const LegalIndex()),
        radius: 12,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          alignment: Alignment.center,
          child: Text.rich(
            TextSpan(text: L.t(context, 'Devam ederek kabul edersin: ', 'By continuing you accept: '), children: [
              TextSpan(text: L.t(context, 'Gizlilik ve koşullar', 'Privacy & terms'), style: T.note.bold.on(Ice.of(context).tint)),
            ]),
            textAlign: TextAlign.center,
            style: T.note.on(Ice.of(context).ink2),
          ),
        ),
      );
}

class OrLine extends StatelessWidget {
  const OrLine({super.key});
  @override
  Widget build(BuildContext context) {
    final ice = Ice.of(context), line = Expanded(child: Container(height: .5, color: ice.line));
    return Row(spacing: 10, children: [line, Text(L.t(context, 'veya', 'or'), style: T.note.on(ice.ink2)), line]);
  }
}

/// The buttons of Apple and Google, as far as this phone offers them.
class SocialSignIn extends StatefulWidget {
  const SocialSignIn({super.key, required this.onDone});

  /// Called once the session is there.
  final VoidCallback onDone;
  @override
  State<SocialSignIn> createState() => _SocialSignInState();
}

class _SocialSignInState extends State<SocialSignIn> {
  bool _busy = false;

  Future<void> _signIn(SocialProvider provider) async {
    if (_busy) return;
    final cloud = Scope.read(context).cloud;
    setState(() => _busy = true);
    AppError? error;
    var done = false;
    try {
      // The progress follows on its own; nobody has to wait for it here.
      done = await cloud.signInWith(provider);
    } on AppError catch (e) {
      error = e;
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (done) return widget.onDone();
    if (error != null) await note(context, L.error(context, error));
  }

  @override
  Widget build(BuildContext context) => AnimatedOpacity(
        opacity: _busy ? .5 : 1,
        duration: const Duration(milliseconds: 160),
        child: IgnorePointer(
          ignoring: _busy,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 12, children: [
            for (final p in Scope.of(context).cloud.providers) SocialSignInButton(p, onTap: () => _signIn(p)),
          ]),
        ),
      );
}

/// Both follow the rules of their owner: the marks and words are theirs, and neither is larger than the other.
class SocialSignInButton extends StatelessWidget {
  const SocialSignInButton(this.provider, {super.key, required this.onTap});
  final SocialProvider provider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1,
        child: LayoutBuilder(builder: (context, box) {
          final dark = Ice.of(context).dark, height = (box.maxWidth / 5.6).clamp(40.0, 50.0), round = BorderRadius.circular(height / 2);
          if (provider == SocialProvider.apple) {
            return SignInWithAppleButton(
              text: L.t(context, 'Apple ile Giriş Yap', 'Sign in with Apple'),
              height: height,
              borderRadius: round,
              style: dark ? SignInWithAppleButtonStyle.white : SignInWithAppleButtonStyle.black,
              onPressed: onTap,
            );
          }
          return Tap(
            onTap: onTap,
            radius: height / 2,
            child: Container(
              height: height,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: dark ? const Color(0xFF131314) : const Color(0xFFFFFFFF),
                borderRadius: round,
                border: Border.all(color: dark ? const Color(0xFF8E918F) : const Color(0xFF747775)),
              ),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, spacing: 10, children: [
                CustomPaint(size: Size.square(height * .4), painter: const _GoogleMark()),
                Flexible(
                  child: Text(
                    L.t(context, 'Google ile Giriş Yap', 'Sign in with Google'),
                    maxLines: 1,
                    style: TextStyle(fontSize: height * .4, height: 1.2, fontWeight: FontWeight.w500, color: dark ? const Color(0xFFE3E3E3) : const Color(0xFF1F1F1F)),
                  ),
                ),
              ]),
            ),
          );
        }),
      );
}

/// The "G" with the outlines from Google's own sign-in button, on a field of 48 by 48.
class _GoogleMark extends CustomPainter {
  const _GoogleMark();

  static final _parts = <(Color, Path)>[
    (
      const Color(0xFFEA4335),
      Path()
        ..moveTo(24, 9.5)
        ..relativeCubicTo(3.54, 0, 6.71, 1.22, 9.21, 3.6)
        ..relativeLineTo(6.85, -6.85)
        ..cubicTo(35.9, 2.38, 30.47, 0, 24, 0)
        ..cubicTo(14.62, 0, 6.51, 5.38, 2.56, 13.22)
        ..relativeLineTo(7.98, 6.19)
        ..cubicTo(12.43, 13.72, 17.74, 9.5, 24, 9.5)
        ..close(),
    ),
    (
      const Color(0xFF4285F4),
      Path()
        ..moveTo(46.98, 24.55)
        ..relativeCubicTo(0, -1.57, -.15, -3.09, -.38, -4.55)
        ..lineTo(24, 20)
        ..relativeLineTo(0, 9.02)
        ..relativeLineTo(12.94, 0)
        ..relativeCubicTo(-.58, 2.96, -2.26, 5.48, -4.78, 7.18)
        ..relativeLineTo(7.73, 6)
        ..relativeCubicTo(4.51, -4.18, 7.09, -10.36, 7.09, -17.65)
        ..close(),
    ),
    (
      const Color(0xFFFBBC05),
      Path()
        ..moveTo(10.53, 28.59)
        ..relativeCubicTo(-.48, -1.45, -.76, -2.99, -.76, -4.59)
        ..relativeCubicTo(0, -1.6, .27, -3.14, .76, -4.59)
        ..relativeLineTo(-7.98, -6.19)
        ..cubicTo(.92, 16.46, 0, 20.12, 0, 24)
        ..relativeCubicTo(0, 3.88, .92, 7.54, 2.56, 10.78)
        ..relativeLineTo(7.97, -6.19)
        ..close(),
    ),
    (
      const Color(0xFF34A853),
      Path()
        ..moveTo(24, 48)
        ..relativeCubicTo(6.48, 0, 11.93, -2.13, 15.89, -5.81)
        ..relativeLineTo(-7.73, -6)
        ..relativeCubicTo(-2.15, 1.45, -4.92, 2.3, -8.16, 2.3)
        ..relativeCubicTo(-6.26, 0, -11.57, -4.22, -13.47, -9.91)
        ..relativeLineTo(-7.98, 6.19)
        ..cubicTo(6.51, 42.62, 14.62, 48, 24, 48)
        ..close(),
    ),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 48);
    for (final (colour, path) in _parts) {
      canvas.drawPath(path, Paint()..color = colour);
    }
  }

  @override
  bool shouldRepaint(_GoogleMark o) => false;
}
