import 'dart:math';

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';

import '../services/services.dart';
import '../ui/l10n.dart';
import '../ui/parts.dart';
import '../ui/theme.dart';
import 'account.dart';
import 'exam.dart';
import 'legal.dart';
import 'onboarding.dart';
import 'open.dart';
import 'words.dart';

/// Platform-aware sign-in step shown right after the opening hero:
/// - iOS: Sign in with Apple + Sign in with Google
/// - Android: Sign in with Google
/// Includes a temporary Skip action for testing while OAuth credentials are not yet wired.
class LoginStep extends StatefulWidget {
  const LoginStep({super.key, required this.onContinue, required this.onBack});
  final VoidCallback onContinue;
  final VoidCallback onBack;

  @override
  State<LoginStep> createState() => _LoginStepState();
}

class _LoginStepState extends State<LoginStep> {
  SocialProvider? _busy;

  Future<void> _signIn(SocialProvider provider) async {
    if (_busy != null) return;
    final s = Scope.read(context);
    if (!s.cloud.available) {
      final label = provider == SocialProvider.apple ? 'Apple' : 'Google';
      final skip = await sheet<bool>(
        context,
        title: L.read(context, '$label ile giriş', 'Sign in with $label'),
        child: (c) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 8, children: [
          Text(
            L.read(context, '$label ile giriş arayüzü ve OAuth bağlantısı hazır; sunucu anahtarları bağlandığında doğrudan çalışır. Şimdilik atlayıp uygulamayı tam olarak deneyebilirsin.', 'Signing in with $label opens together with the server. Until then you can skip this step and use the whole app.'),
            style: T.body.on(Ice.of(c).ink2),
          ),
          const SizedBox(height: 6),
          PrimaryButton(L.read(context, 'Şimdilik atla ve devam et', 'Skip for now and continue'), onTap: () => Navigator.of(c).pop(true)),
          LinkButton(L.read(context, 'Kapat', 'Close'), onTap: () => Navigator.of(c).pop(false)),
        ]),
      );
      if ((skip ?? false) && mounted) widget.onContinue();
      return;
    }

    setState(() => _busy = provider);
    String? error;
    try {
      await s.cloud.signInWith(provider);
      await s.syncNow();
      if (mounted) widget.onContinue();
    } on AppError catch (e) {
      if (mounted) error = L.error(context, e);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
    if (error != null && mounted) await note(context, error);
  }

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context), ice = Ice.of(context);
    return Panes(
      key: const ValueKey('login'),
      nav: false,
      centered: true,
      left: [
        const Align(alignment: Alignment.centerLeft, child: AppMark(52)),
        Semantics(header: true, child: Text(L.t(context, 'Hesabınla giriş yap', 'Sign in to your account'), style: T.large.on(ice.ink))),
        Text(
          isApple
              ? L.t(context, 'Apple veya Google hesabınla ilerlemeni yedekle, cihazların arasında kaldığın yerden devam et.', 'Back up your progress with Apple or Google and pick up seamlessly on any device.')
              : L.t(context, 'Google hesabınla ilerlemeni yedekle, cihazların arasında kaldığın yerden devam et.', 'Back up your progress with Google and pick up seamlessly on any device.'),
          style: T.body.on(ice.ink2),
        ),
        Frost(
          radius: 22,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, spacing: 12, children: [
            const IconTile(CupertinoIcons.lock_shield_fill, Color(0xFF2E7D6B)),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 2, children: [
                Text(L.t(context, 'Gizlilik öncelikli', 'Privacy first'), style: T.sub.bold.on(ice.ink)),
                Text(L.t(context, 'Reklam ve izleme yok. Hesabını ve tüm verilerini istediğin an silebilirsin.', 'No ads, no tracking. Delete your account and all data anytime.'), style: T.note.on(ice.ink2)),
              ]),
            ),
          ]),
        ),
      ],
      right: [
        Frost(
          radius: 28,
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 12, children: [
            if (isApple)
              SocialSignInButton.apple(
                busy: _busy == SocialProvider.apple,
                onTap: _busy != null ? null : () => _signIn(SocialProvider.apple),
              ),
            SocialSignInButton.google(
              busy: _busy == SocialProvider.google,
              onTap: _busy != null ? null : () => _signIn(SocialProvider.google),
            ),
            if (s.cloud.available) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(spacing: 10, children: [
                  Expanded(child: Container(height: .5, color: ice.line)),
                  Text(L.t(context, 'veya', 'or'), style: T.note.on(ice.ink2)),
                  Expanded(child: Container(height: .5, color: ice.line)),
                ]),
              ),
              GlassButton(
                L.t(context, 'E-posta kodu ile devam et', 'Continue with an email code'),
                icon: CupertinoIcons.mail_solid,
                onTap: _busy != null
                    ? null
                    : () async {
                        await push(context, const SignInPage());
                        if (mounted && s.cloud.signedIn) widget.onContinue();
                      },
              ),
            ],
          ]),
        ),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(L.t(context, 'Devam ederek kabul edersin: ', 'By continuing you accept: '), style: T.note.on(ice.ink2)),
            LinkButton(L.t(context, 'Gizlilik ve koşullar', 'Privacy & terms'), onTap: () => push(context, const LegalIndex())),
          ],
        ),
      ],
      footer: Column(mainAxisSize: MainAxisSize.min, children: [
        GlassButton(L.t(context, 'Şimdilik atla (Deneme)', 'Skip for now (Preview)'), onTap: _busy != null ? null : widget.onContinue),
        LinkButton(L.t(context, 'Geri', 'Back'), onTap: _busy != null ? null : widget.onBack),
      ]),
    );
  }
}

/// Platform-styled Apple and Google sign-in buttons reusable in Onboarding and Account SignInPage.
class SocialSignInButton extends StatelessWidget {
  const SocialSignInButton._({required this.provider, required this.onTap, this.busy = false});
  const SocialSignInButton.apple({required VoidCallback? onTap, bool busy = false}) : this._(provider: SocialProvider.apple, onTap: onTap, busy: busy);
  const SocialSignInButton.google({required VoidCallback? onTap, bool busy = false}) : this._(provider: SocialProvider.google, onTap: onTap, busy: busy);

  final SocialProvider provider;
  final VoidCallback? onTap;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final ice = Ice.of(context), apple = provider == SocialProvider.apple;
    final bg = apple
        ? (ice.dark ? const Color(0xFFFFFFFF) : const Color(0xFF0B1524))
        : (ice.dark ? const Color(0xFF1C2A3E) : const Color(0xFFFFFFFF));
    final fg = apple
        ? (ice.dark ? const Color(0xFF0B1524) : const Color(0xFFFFFFFF))
        : ice.ink;
    final border = apple ? null : Border.all(color: ice.dark ? ice.edge : const Color(0x260B1524), width: 1);
    final label = apple
        ? L.t(context, 'Apple ile Giriş Yap', 'Sign in with Apple')
        : L.t(context, 'Google ile Giriş Yap', 'Sign in with Google');

    return Tap(
      onTap: busy ? null : onTap,
      radius: 26,
      child: Container(
        constraints: const BoxConstraints(minHeight: 54),
        width: double.infinity,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(26),
          border: border,
          boxShadow: const [BoxShadow(color: Color(0x1A0B1524), blurRadius: 14, offset: Offset(0, 5))],
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, spacing: 10, children: [
          ExcludeSemantics(
            child: apple
                ? CustomPaint(size: const Size(18, 21), painter: _AppleMarkPainter(fg))
                : const CustomPaint(size: Size(20, 20), painter: _GoogleMarkPainter()),
          ),
          Flexible(child: Text(busy ? L.t(context, 'Bağlanıyor…', 'Connecting…') : label, textAlign: TextAlign.center, style: T.headline.on(fg))),
        ]),
      ),
    );
  }
}

/// Crisp vector Apple silhouette mark (standard Apple HIG proportions).
class _AppleMarkPainter extends CustomPainter {
  const _AppleMarkPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 18, sy = size.height / 22;
    canvas.save();
    canvas.scale(sx, sy);
    final paint = Paint()..color = color;
    // Leaf
    final leaf = Path()
      ..moveTo(12.2, 0.3)
      ..cubicTo(10.8, 0.5, 9.2, 1.4, 8.5, 2.8)
      ..cubicTo(7.9, 3.9, 7.6, 5.1, 7.8, 5.5)
      ..cubicTo(9.3, 5.6, 10.9, 4.7, 11.7, 3.4)
      ..cubicTo(12.4, 2.2, 12.6, 1.0, 12.2, 0.3)
      ..close();
    canvas.drawPath(leaf, paint);
    // Body
    final body = Path()
      ..moveTo(14.7, 11.5)
      ..cubicTo(14.7, 9.2, 16.5, 8.0, 16.6, 7.9)
      ..cubicTo(15.5, 6.3, 13.8, 6.1, 13.2, 6.0)
      ..cubicTo(11.8, 5.9, 10.4, 6.9, 9.7, 6.9)
      ..cubicTo(8.9, 6.9, 7.8, 6.0, 6.6, 6.0)
      ..cubicTo(5.0, 6.0, 3.5, 7.0, 2.7, 8.5)
      ..cubicTo(1.0, 11.4, 2.3, 15.8, 3.9, 18.2)
      ..cubicTo(4.7, 19.4, 5.7, 20.7, 7.0, 20.6)
      ..cubicTo(8.2, 20.6, 8.7, 19.8, 10.2, 19.8)
      ..cubicTo(11.6, 19.8, 12.1, 20.6, 13.4, 20.6)
      ..cubicTo(14.7, 20.6, 15.6, 19.4, 16.4, 18.2)
      ..cubicTo(17.3, 16.9, 17.7, 15.6, 17.7, 15.5)
      ..cubicTo(17.7, 15.4, 14.7, 14.3, 14.7, 11.5)
      ..close();
    canvas.drawPath(body, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_AppleMarkPainter o) => o.color != color;
}

/// Official 4-color Google "G" mark drawn as clean vector arcs + crossbar.
class _GoogleMarkPainter extends CustomPainter {
  const _GoogleMarkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final stroke = size.width * 0.2;
    final r = size.width / 2 - stroke / 2;
    final rect = Rect.fromCircle(center: c, radius: r);
    Paint arc(Color color) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;

    // Red top-left to top-right
    canvas.drawArc(rect, -pi * 0.82, pi * 0.58, false, arc(const Color(0xFFEA4335)));
    // Yellow left
    canvas.drawArc(rect, pi * 0.78, pi * 0.40, false, arc(const Color(0xFFFBBC05)));
    // Green bottom
    canvas.drawArc(rect, pi * 0.16, pi * 0.62, false, arc(const Color(0xFF34A853)));
    // Blue right + horizontal bar
    canvas.drawArc(rect, -pi * 0.04, pi * 0.22, false, arc(const Color(0xFF4285F4)));
    canvas.drawLine(
      Offset(c.dx, c.dy),
      Offset(c.dx + r + stroke * 0.45, c.dy),
      Paint()
        ..color = const Color(0xFF4285F4)
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.butt,
    );
  }

  @override
  bool shouldRepaint(_GoogleMarkPainter o) => false;
}
