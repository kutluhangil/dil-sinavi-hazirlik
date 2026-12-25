import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons, CupertinoTextField;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../data/backup.dart';
import '../services/services.dart';
import '../ui/l10n.dart';
import '../ui/parts.dart';
import '../ui/theme.dart';
import 'exam.dart';
import 'login.dart';
import 'open.dart';
import 'words.dart';

/// E-mail and a one-time code. There is no password to steal or forget.
class SignInPage extends StatefulWidget {
  const SignInPage({super.key});
  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final _email = TextEditingController(), _code = TextEditingController();
  bool _sent = false, _busy = false;
  String? _error;
  DateTime _next = DateTime(2000);

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() job) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await job();
    } on AppError catch (e) {
      if (mounted) _error = L.error(context, e);
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _send() async {
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$').hasMatch(_email.text.trim())) return setState(() => _error = L.read(context, 'E-posta adresini kontrol et.', 'Check the e-mail address.'));
    final wait = _next.difference(DateTime.now()).inSeconds;
    if (wait > 0) return setState(() => _error = L.read(context, 'Yeni kod için $wait saniye bekle.', 'Wait $wait seconds for a new code.'));
    await _run(() async {
      await Scope.read(context).cloud.sendCode(_email.text);
      _sent = true;
      _next = DateTime.now().add(const Duration(seconds: 60));
    });
  }

  Future<void> _verify() => _run(() async {
        final s = Scope.read(context), nav = Navigator.of(context);
        await s.cloud.verify(_email.text, _code.text);
        await s.syncNow();
        if (mounted) nav.pop();
      });

  Widget _field(TextEditingController c, String hint, {bool code = false}) {
    final ice = Ice.of(context);
    return CupertinoTextField(
      controller: c,
      placeholder: hint,
      autofocus: code,
      style: (code ? T.number : T.body).on(ice.ink).copyWith(letterSpacing: code ? 8 : null),
      placeholderStyle: T.body.on(ice.ink2),
      textAlign: code ? TextAlign.center : TextAlign.start,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(color: Frost.surface(context), borderRadius: BorderRadius.circular(26), border: Border.all(color: _error == null ? ice.edge : ice.no)),
      keyboardType: code ? TextInputType.number : TextInputType.emailAddress,
      textInputAction: TextInputAction.done,
      autocorrect: false,
      enableSuggestions: false,
      autofillHints: [code ? AutofillHints.oneTimeCode : AutofillHints.email],
      inputFormatters: [if (code) FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(code ? 8 : 200)],
      onSubmitted: (_) => code ? _verify() : _send(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ice = Ice.of(context), cloud = Scope.of(context).cloud;
    return SubPage(
        title: _sent ? L.t(context, 'Kodu yaz', 'Enter the code') : L.t(context, 'Giriş yap', 'Sign in'),
        footer: cloud.hasEmailCode ? PrimaryButton(_sent ? L.t(context, 'Onayla', 'Confirm') : L.t(context, 'Kod Gönder', 'Send Code'), busy: _busy, onTap: _sent ? _verify : _send) : null,
        children: [
          Text(
              _sent
                  ? L.t(context, '${_email.text.trim()} adresine bir kod gönderdik. Birkaç dakika sürebilir, istenmeyen klasörüne de bak.', 'We sent a code to ${_email.text.trim()}. It can take a few minutes; check the spam folder too.')
                  : L.t(context, 'İlerlemen yedeklenir, başka cihazda kaldığın yerden sürer. İstersen giriş yapmadan da kullanabilirsin.', 'Your progress is backed up and goes on where you left off on another device. You can also use the app without signing in.'),
              style: T.body.on(ice.ink2)),
          if (!_sent) SocialSignIn(onDone: () => Navigator.of(context).pop()),
          if (cloud.hasEmailCode) ...[
            if (!_sent && cloud.providers.isNotEmpty) const OrLine(),
            _sent ? _field(_code, L.t(context, 'Kod', 'Code'), code: true) : _field(_email, L.t(context, 'E-posta adresin', 'Your e-mail address')),
            if (_error != null) Semantics(liveRegion: true, child: Text(_error!, style: T.sub.on(ice.no))),
          ],
          if (_sent)
            LinkButton(L.t(context, 'Yeni kod gönder', 'Send a new code'), onTap: _busy ? null : _send)
          else
            const LegalLinks(),
        ]);
  }
}

/// How the user is signed in, with the ways out: sign out and delete.
class AccountCard extends StatelessWidget {
  const AccountCard({super.key});
  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context), c = s.cloud;
    if (!c.signedIn) {
      return Frost(
        child: ListRow(
          leading: const IconTile(CupertinoIcons.person_crop_circle_fill, Color(0xFF4A5BC0)),
          title: L.t(context, 'Giriş yap', 'Sign in'),
          subtitle: L.t(context, 'İlerlemen yedeklenir, başka cihazda sürer.', 'Backs up your progress and carries it to other devices.'),
          last: true,
          onTap: () => push(context, const SignInPage()),
        ),
      );
    }
    return Frost(
      child: Column(children: [
        ListRow(
          leading: const IconTile(CupertinoIcons.person_crop_circle_fill, Color(0xFF4A5BC0)),
          title: switch (c.provider) {
            SocialProvider.apple => L.t(context, 'Apple ile giriş yapıldı', 'Using Sign in with Apple'),
            SocialProvider.google => L.t(context, 'Google ile giriş yapıldı', 'Signed in with Google'),
            null => L.t(context, 'E-posta ile giriş yapıldı', 'Signed in with e-mail'),
          },
          subtitle: c.email,
        ),
        ListRow(
          leading: const IconTile(CupertinoIcons.arrow_right_square, Color(0xFF5B6B80)),
          title: L.t(context, 'Çıkış yap', 'Sign out'),
          chevron: false,
          onTap: () => signOutFlow(context),
        ),
        const DeleteRow(),
      ]),
    );
  }
}

class DeleteRow extends StatelessWidget {
  const DeleteRow({super.key});
  @override
  Widget build(BuildContext context) => ListRow(
        leading: const IconTile(CupertinoIcons.trash_fill, Ice.danger),
        title: Scope.of(context).cloud.userId != null ? L.t(context, 'Hesabımı sil', 'Delete my account') : L.t(context, 'Verilerimi sil', 'Delete my data'),
        chevron: false,
        last: true,
        onTap: () => deleteFlow(context),
      );
}

/// Runs [job] behind a closed curtain, then says [done] or what went wrong. A job that returns false was called off.
Future<void> _behindCurtain(BuildContext context, Future<bool> Function() job, String done) async {
  final nav = Navigator.of(context, rootNavigator: true), wait = L.read(context, 'Bekle…', 'Please wait…');
  final curtain = PageRouteBuilder<void>(
    opaque: false,
    barrierColor: const Color(0x660B1524),
    pageBuilder: (c, _, _) => PopScope(
      canPop: false,
      child: Center(child: Glass(radius: BorderRadius.circular(26), color: Ice.of(c).sheet, padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20), child: Text(wait, style: T.headline.on(Ice.of(c).ink)))),
    ),
  );
  unawaited(nav.push(curtain));
  String? message;
  try {
    if (await job()) message = done;
  } on AppError catch (e) {
    if (context.mounted) message = L.error(context, e);
  } finally {
    if (curtain.isActive) nav.removeRoute(curtain);
  }
  if (message != null && context.mounted) await note(context, message);
}

Future<void> signOutFlow(BuildContext context) async {
  final s = Scope.read(context), done = L.read(context, 'Çıkış yapıldı.', 'You are signed out.');
  final sure = await sheet<bool>(
    context,
    title: L.read(context, 'Çıkış yapılsın mı?', 'Sign out?'),
    child: (c) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 6, children: [
      Text(
          L.read(context, 'İlerlemen önce hesabına yedeklenir, sonra bu telefondan kalkar. Yeniden giriş yapınca geri gelir.',
              'Your progress is first backed up to your account and then removed from this phone. It comes back when you sign in again.'),
          style: T.body.on(Ice.of(c).ink2)),
      const SizedBox(height: 8),
      PrimaryButton(L.read(context, 'Çıkış Yap', 'Sign Out'), onTap: () => Navigator.of(c).pop(true)),
      LinkButton(L.read(context, 'Vazgeç', 'Cancel'), onTap: () => Navigator.of(c).pop(false)),
    ]),
  );
  if (!(sure ?? false) || !context.mounted) return;
  await _behindCurtain(context, () async {
    await s.signOut();
    return true;
  }, done);
}

Future<void> deleteFlow(BuildContext context) async {
  final s = Scope.read(context), account = s.cloud.userId != null;
  final sure = await sheet<bool>(
    context,
    title: account ? L.read(context, 'Hesabın silinsin mi?', 'Delete your account?') : L.read(context, 'Verilerin silinsin mi?', 'Delete your data?'),
    child: (c) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 6, children: [
      Text(
          L.read(
            context,
            '${account ? 'Hesabın, e-posta adresin, ' : ''}tekrar geçmişin, serin, puanların, favorilerin ve fotoğrafların ${account ? 'sunucudan ve ' : ''}bu telefondan kalıcı olarak silinir. Geri alınamaz.'
                '${s.shop.available ? '\n\nEtkin bir aboneliğin varsa onu ayrıca mağazadan iptal etmelisin.' : ''}',
            '${account ? 'Your account, your email address, your' : 'Your'} review history, streak, points, favourites and photos are deleted ${account ? 'from the server and ' : ''}from this phone forever. This cannot be undone.'
                '${s.shop.available ? '\n\nIf you have an active subscription, cancel it in the store as well.' : ''}',
          ),
          style: T.body.on(Ice.of(c).ink2)),
      const SizedBox(height: 8),
      PrimaryButton(L.read(context, 'Vazgeç', 'Cancel'), onTap: () => Navigator.of(c).pop(false)),
      LinkButton(L.read(context, 'Kalıcı olarak sil', 'Delete forever'), danger: true, onTap: () => Navigator.of(c).pop(true)),
    ]),
  );
  if (!(sure ?? false) || !context.mounted) return;
  await _behindCurtain(context, s.deleteAccount, account ? L.read(context, 'Hesabın ve verilerin silindi.', 'Your account and data were deleted.') : L.read(context, 'Verilerin silindi.', 'Your data was deleted.'));
}

class AccountPage extends StatefulWidget {
  const AccountPage({super.key});
  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  String? _nickname;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadName());
  }

  Future<void> _loadName({bool roll = false}) async {
    final s = Scope.read(context);
    if (!s.cloud.signedIn || !s.cloud.hasLeague) return;
    try {
      final n = await s.cloud.nickname(roll: roll);
      if (mounted) setState(() => _nickname = n);
    } on AppError catch (e) {
      if (mounted && roll) await note(context, L.error(context, e));
    }
  }

  Future<void> _export() async {
    final s = Scope.read(context), box = context.findRenderObject() as RenderBox?;
    await s.files.share('dil-sinavi-yedek.json', s.exportJson(), box == null ? null : box.localToGlobal(Offset.zero) & const Size(1, 1));
  }

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context), ice = Ice.of(context), c = s.cloud;
    return SubPage(title: c.available ? L.t(context, 'Hesap', 'Account') : L.t(context, 'Verilerim', 'My data'), children: [
      if (!c.available)
        Text(L.t(context, 'İlerlemen yalnız bu telefonda tutulur, bize gelmez. Telefon değiştirmeden önce yedeğini al, yenisinde geri yükle.', 'Your progress stays on this phone and never reaches us. Before you change phones, make a backup and restore it on the new one.'), style: T.body.on(ice.ink2))
      else if (!c.signedIn)
        Text(L.t(context, 'İlerlemen yalnız bu telefonda. Giriş yaparsan yedeklenir, başka cihazda kaldığın yerden sürer.', 'Your progress is only on this phone. Sign in to back it up and go on where you left off on another device.'), style: T.body.on(ice.ink2)),
      if (c.canSignIn) const AccountCard(),
      if (c.signedIn)
        Frost(
          child: Column(children: [
            if (c.hasLeague) ListRow(title: L.t(context, 'Ligdeki adın', 'Your league name'), subtitle: L.t(context, 'Rastgele üretilir. Değiştirmek için dokun.', 'Made at random. Tap to change it.'), value: _nickname ?? '…', chevron: false, onTap: () => _loadName(roll: true)),
            ListRow(
                title: L.t(context, 'Yedekleme', 'Backup'),
                subtitle: s.syncError == null ? null : L.error(context, s.syncError!),
                value: s.syncing ? L.t(context, 'Sürüyor', 'Running') : s.syncError == null ? L.t(context, 'Güncel', 'Up to date') : L.t(context, 'Tekrar dene', 'Try again'),
                chevron: false,
                last: true,
                onTap: s.syncNow),
          ]),
        ),
      Frost(
        child: Column(children: [
          ListRow(leading: const IconTile(CupertinoIcons.square_arrow_up, Ice.button), title: c.available ? L.t(context, 'Verilerimi indir', 'Download my data') : L.t(context, 'Yedek al', 'Make a backup'), last: c.signedIn, onTap: _export),
          if (!c.signedIn) ...[
            ListRow(leading: const IconTile(CupertinoIcons.square_arrow_down, Color(0xFF2E7D6B)), title: L.t(context, 'Yedekten geri yükle', 'Restore from backup'), onTap: () => restoreBackup(context)),
            const DeleteRow(),
          ],
        ]),
      ),
    ]);
  }
}

/// Reads a backup the user picks, shows what is in it, and replaces this phone's progress if they agree.
Future<void> restoreBackup(BuildContext context) async {
  final s = Scope.read(context);
  final Backup b;
  try {
    final text = await s.files.open();
    if (text == null) return;
    b = Backup.read(text);
  } on AppError catch (e) {
    if (context.mounted) await note(context, L.error(context, e));
    return;
  } on FormatException {
    if (context.mounted) await note(context, L.read(context, 'Bu dosya geçerli bir Hafızamda yedeği değil. Telefonundaki ilerleme değişmedi.', 'This file is not a valid Hafızamda backup. The progress on your phone did not change.'));
    return;
  }
  if (!context.mounted) return;
  final here = s.cards.length;
  final sure = await sheet<bool>(
    context,
    title: L.read(context, 'Yedek yüklensin mi?', 'Load this backup?'),
    child: (c) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 6, children: [
      Text(
          L.read(
            context,
            'Yedekte ${thousands(b.cards.length)} kelime ve ${thousands(b.xp)} XP var.${here == 0 ? '' : ' Bu telefondaki ${thousands(here)} kelimelik ilerlemenin yerine geçer. Geri alınamaz.'}',
            'The backup has ${thousands(b.cards.length)} words and ${thousands(b.xp)} XP.${here == 0 ? '' : ' It replaces the progress of ${thousands(here)} words on this phone. This cannot be undone.'}',
          ),
          style: T.body.on(Ice.of(c).ink2)),
      const SizedBox(height: 8),
      PrimaryButton(L.read(context, 'Yedeği Yükle', 'Load Backup'), onTap: () => Navigator.of(c).pop(true)),
      LinkButton(L.read(context, 'Vazgeç', 'Cancel'), onTap: () => Navigator.of(c).pop(false)),
    ]),
  );
  if (!(sure ?? false)) return;
  s.restore(b);
  if (context.mounted) await note(context, L.read(context, 'Yedeğin yüklendi.', 'Your backup was loaded.'));
}
