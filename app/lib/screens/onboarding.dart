import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../ui/l10n.dart';
import '../ui/motion.dart';
import '../ui/parts.dart';
import '../ui/theme.dart';
import 'account.dart';
import 'exam.dart';
import 'intro.dart';
import 'legal.dart';
import 'login.dart';
import 'open.dart';

/// Four steps: Sana-style animated welcome hero, social login (with temporary skip), exam, then goal.
class Onboarding extends StatefulWidget {
  const Onboarding({super.key});
  @override
  State<Onboarding> createState() => _OnboardingState();
}

class _OnboardingState extends State<Onboarding> {
  int _step = 0;

  void _start({bool test = false}) {
    final nav = Navigator.of(context), s = Scope.read(context);
    // Land on Home with the interactive pop-up tutorial instead of jumping straight into cards.
    s.finishOnboarding(markTourDone: test);
    if (test) {
      WidgetsBinding.instance.addPostFrameCallback((_) => openPlacement(nav.context));
    }
  }

  /// The stores reject sign-in buttons that cannot work yet, so a release without a server goes past them.
  bool get _asksLogin => !kReleaseMode || Scope.read(context).cloud.available;

  @override
  Widget build(BuildContext context) {
    final ice = Ice.of(context);
    Widget h(String t) => Semantics(header: true, child: Text(t, style: T.large.on(ice.ink)));
    final page = switch (_step) {
      0 => Panes(
          key: const ValueKey(0),
          nav: false,
          centered: true,
          left: [
            Row(spacing: 10, children: [
              const AppMark(34),
              Expanded(child: Text(L.t(context, 'Dil Sınavı Hazırlık', 'Exam Vocab Prep'), style: T.headline.on(ice.ink2))),
            ]),
            h(L.t(context, 'Kelimeleri gerçekten öğren.', 'Actually learn your words.')),
            Text(
              L.t(context, 'YDS, YÖKDİL, TOEFL ve IELTS için günde birkaç dakikalık akıllı tekrar.', 'Smart spaced repetition in minutes a day for YDS, YÖKDİL, TOEFL & IELTS.'),
              style: T.body.on(ice.ink2),
            ),
            if (isWide(context)) const IntroFeatures(),
          ],
          right: [
            IntroHero(bleed: isWide(context) ? 0 : 20),
            if (!isWide(context)) const IntroFeatures(),
          ],
          footer: Column(mainAxisSize: MainAxisSize.min, children: [
            PrimaryButton(L.t(context, 'Başla', 'Get Started'), onTap: () => setState(() => _step = _asksLogin ? 1 : 2)),
            LinkButton(L.t(context, 'Yedekten geri yükle', 'Restore from backup'), onTap: () => restoreBackup(context)),
          ]),
        ),
      1 => LoginStep(
          onContinue: () => setState(() => _step = 2),
          onBack: () => setState(() => _step = 0),
        ),
      2 => Panes(
          key: const ValueKey(2),
          nav: false,
          left: [
            const Align(alignment: Alignment.centerLeft, child: AppMark(64)),
            h(L.t(context, 'Hangi sınava hazırlanıyorsun?', 'Which exam are you studying for?')),
            Text(L.t(context, 'Kelimelerini ve günlük hedefini buna göre seçeriz.', 'We tailor your word deck and daily goal to match.'), style: T.body.on(ice.ink2)),
          ],
          right: [const ExamList()],
          footer: Column(mainAxisSize: MainAxisSize.min, children: [
            PrimaryButton(L.t(context, 'Devam Et', 'Continue'), onTap: () => setState(() => _step = 3)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, spacing: 12, children: [
                LinkButton(L.t(context, 'Geri', 'Back'), alignment: Alignment.centerLeft, onTap: () => setState(() => _step = _asksLogin ? 1 : 0)),
                Flexible(
                  child: LinkButton(L.t(context, 'Gizlilik ve koşullar', 'Privacy & terms'), alignment: Alignment.centerRight, onTap: () => push(context, const LegalIndex())),
                ),
              ]),
            ),
          ]),
        ),
      _ => Panes(
          key: const ValueKey(3),
          nav: false,
          left: [
            h(L.t(context, 'Ne kadar vaktin var?', 'How much time do you have?')),
            Text(L.t(context, 'Sınav gününü ve günlük hedefini seç. İkisini de sonradan değiştirebilirsin.', 'Pick your exam date and daily goal. You can change both anytime.'), style: T.body.on(ice.ink2)),
          ],
          right: [const DateRow(), const GoalPicker(), const PlanNote(), PlacementRow(onTap: () => _start(test: true))],
          footer: Column(mainAxisSize: MainAxisSize.min, children: [
            PrimaryButton(L.t(context, 'Uygulamayı Keşfet', 'Explore App'), onTap: _start),
            LinkButton(L.t(context, 'Geri', 'Back'), onTap: () => setState(() => _step = 2)),
          ]),
        ),
    };
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _step > 0) setState(() => _step = _step == 2 && !_asksLogin ? 0 : _step - 1);
      },
      child: ColoredBox(
        color: ice.bg,
        child: Stack(children: [
          const Positioned.fill(child: ClassicIceBackground()),
          // The links at the bottom stay readable on every wallpaper.
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, stops: const [.55, .9], colors: [ice.bg.withValues(alpha: 0), ice.bg.withValues(alpha: .86)]),
              ),
            ),
          ),
          Positioned.fill(child: SlideSwitch(index: _step, child: page)),
        ]),
      ),
    );
  }
}

/// The iceberg: the word you see, and the meaning under the water.
class AppMark extends StatelessWidget {
  const AppMark(this.size, {super.key});
  final double size;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(child: CustomPaint(size: Size.square(size), painter: const AppMarkPainter()));
}

class AppMarkPainter extends CustomPainter {
  const AppMarkPainter({this.square = false, this.symbolOnly = false});

  /// Full-bleed square for store icons; the system rounds it.
  final bool square, symbolOnly;

  static Path _p(List<double> v) => Path()..addPolygon([for (var i = 0; i < v.length; i += 2) Offset(v[i], v[i + 1])], true);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 64);
    const box = Rect.fromLTWH(0, 0, 64, 64);
    if (!symbolOnly) {
      final bg = Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFF7FBFF), Color(0xFFA9CDF2)]).createShader(box);
      square ? canvas.drawRect(box, bg) : canvas.drawRRect(RRect.fromRectAndRadius(box, const Radius.circular(15)), bg);
    }
    canvas.drawPath(_p([33, 11, 45, 27, 20, 27]), Paint()..color = const Color(0xFFFFFFFF));
    canvas.drawPath(_p([33, 11, 45, 27, 34, 27]), Paint()..color = const Color(0xFFD3E6FA));
    canvas.drawPath(_p([14, 31, 50, 31, 42, 48, 31, 55, 20, 46]),
        Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF3F8CF2), Color(0xFF0E4FB8)]).createShader(const Rect.fromLTRB(14, 31, 50, 55)));
    canvas.drawPath(_p([34, 31, 50, 31, 42, 48, 31, 55]), Paint()..color = const Color(0x33FFFFFF));
  }

  @override
  bool shouldRepaint(AppMarkPainter o) => false;
}
