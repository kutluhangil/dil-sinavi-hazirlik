import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons, CupertinoTextField;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../logic/rules.dart';
import '../services/services.dart';
import '../ui/l10n.dart';
import '../ui/parts.dart';
import '../ui/theme.dart';
import 'account.dart';
import 'exam.dart';
import 'open.dart';
import 'words.dart';

const _tiers = [
  ('Bronz Lig', [Color(0xFFF6DCC4), Color(0xFFC98A56), Color(0xFF8A5326)]),
  ('Gümüş Lig', [Color(0xFFFFFFFF), Color(0xFFC3CEDA), Color(0xFF7F8FA1)]),
  ('Altın Lig', [Color(0xFFFFF3CF), Color(0xFFEDBE55), Color(0xFFB97F14)]),
  ('Elmas Lig', [Color(0xFFE9FBFF), Color(0xFF7CCDF0), Color(0xFF2B7FC4)]),
];

class LeagueScreen extends StatefulWidget {
  const LeagueScreen({super.key});
  @override
  State<LeagueScreen> createState() => _LeagueScreenState();
}

class _LeagueScreenState extends State<LeagueScreen> {
  List<LeagueRow>? _rows;
  List<FriendRow>? _friends;
  String? _myCode;
  String? _error;
  String? _user;
  int _mode = 0; // 0: Lig, 1: Arkadaşlar

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final s = Scope.of(context);
    if (s.cloud.signedIn && _user != s.cloud.userId) {
      _user = s.cloud.userId;
      _load();
    }
  }

  Future<void> _load() async {
    final s = Scope.read(context);
    setState(() => _error = null);
    try {
      await s.syncNow();
      final results = await (
        s.inLeague ? s.cloud.league() : Future.value(const <LeagueRow>[]),
        s.cloud.friends(),
        s.cloud.friendCode(),
      ).wait;
      if (!mounted) return;
      setState(() {
        _rows = results.$1;
        _friends = results.$2;
        _myCode = results.$3;
      });
    } on AppError catch (e) {
      if (mounted) setState(() => _error = L.error(context, e));
    }
  }

  Future<void> _rollCode() async {
    try {
      final code = await Scope.read(context).cloud.friendCode(roll: true);
      if (mounted) setState(() => _myCode = code);
    } on AppError catch (e) {
      if (mounted) await note(context, L.error(context, e));
    }
  }

  Future<void> _addFriend() async {
    final code = await sheet<String>(
      context,
      title: 'Arkadaş ekle',
      child: (_) => const _FriendCodeForm(),
    );
    if (code == null || !mounted) return;
    try {
      final nick = await Scope.read(context).cloud.addFriend(code);
      await _load();
      if (mounted) await note(context, '$nick arkadaş listene eklendi.');
    } on AppError catch (e) {
      if (mounted) await note(context, L.error(context, e));
    }
  }

  Future<void> _removeFriend(FriendRow f) async {
    try {
      await Scope.read(context).cloud.removeFriend(f.code);
      await _load();
    } on AppError catch (e) {
      if (mounted) await note(context, L.error(context, e));
    }
  }

  static String _fmtCode(String c) => c.length == 8 ? '${c.substring(0, 4)}-${c.substring(4)}' : c;

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context), ice = Ice.of(context), rows = _rows ?? const [], me = rows.where((r) => r.isMe).firstOrNull;
    final friends = _friends ?? const <FriendRow>[];
    final (name, colors) = _tiers[me?.tier ?? 0];
    final left = 7 - weekdayOf(s.today);
    final active = s.cloud.signedIn && s.inLeague;

    Widget message(String title, String text, {String? action, VoidCallback? onTap}) => Frost(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 8, children: [
            Text(title, style: T.headline.on(ice.ink)),
            Text(text, style: T.body.on(ice.ink2)),
            if (action != null) Padding(padding: const EdgeInsets.only(top: 10), child: PrimaryButton(action, onTap: onTap)),
          ]),
        );

    final switcher = Frost(
      padding: const EdgeInsets.all(5),
      child: Row(children: [
        for (final (i, label) in const [(0, 'Lig'), (1, 'Arkadaşlar')])
          Expanded(
            child: Tap(
              onTap: () => setState(() => _mode = i),
              selected: _mode == i,
              radius: 21,
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                alignment: Alignment.center,
                decoration: BoxDecoration(color: _mode == i ? Ice.button : null, borderRadius: BorderRadius.circular(21)),
                child: Text(label, style: T.sub.bold.on(_mode == i ? const Color(0xFFFFFFFF) : ice.ink)),
              ),
            ),
          ),
      ]),
    );

    final head = Row(spacing: 16, children: [
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 2, children: [
          Semantics(header: true, child: Text(_mode == 1 ? 'Arkadaşlar' : me == null ? 'Lig' : name, style: T.large.on(ice.ink))),
          Text(
              _mode == 1
                  ? 'Haftalık XP sıralaması. Davet koduyla ekle.'
                  : me == null
                      ? 'Her pazartesi yeniden başlar.'
                      : 'İlk 3 yükselir. ${left == 1 ? 'Son gün.' : '$left gün kaldı.'}',
              style: T.sub.on(ice.ink2)),
        ]),
      ),
      ExcludeSemantics(child: CustomPaint(size: const Size(64, 72), painter: _Medal(colors))),
    ]);

    return Panes(left: [
      head,
      if (s.cloud.signedIn) switcher,
      if (_mode == 1 && s.cloud.signedIn)
        Frost(
          child: Column(children: [
            ListRow(
              leading: const IconTile(CupertinoIcons.ticket_fill, Ice.button),
              title: 'Davet kodun',
              subtitle: 'Kopyalamak için dokun',
              value: _myCode == null ? '…' : _fmtCode(_myCode!),
              chevron: false,
              onTap: _myCode == null
                  ? null
                  : () async {
                      await Clipboard.setData(ClipboardData(text: _myCode!));
                      if (context.mounted) await note(context, 'Davet kodun kopyalandı: ${_fmtCode(_myCode!)}');
                    },
            ),
            ListRow(leading: const IconTile(CupertinoIcons.person_badge_plus_fill, Color(0xFF2E7D6B)), title: 'Kodla arkadaş ekle', onTap: _addFriend),
            ListRow(leading: const IconTile(CupertinoIcons.arrow_2_circlepath, Color(0xFF5B6B80)), title: 'Kodu yenile', chevron: false, last: true, onTap: _rollCode),
          ]),
        ),
      if (_mode == 0 && isWide(context) && me != null)
        Frost(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
          child: MergeSemantics(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Sıran', style: T.sub.bold.on(ice.tint)),
              Text('${me.place}.', style: T.large.on(ice.ink).copyWith(fontSize: 72, height: 1.1, letterSpacing: -2.8)),
              Text(me.place <= 3 ? 'Yükselme bölgesindesin.' : 'İlk üçe ${thousands(rows[2].xp - me.xp + 1)} XP kaldı.', style: T.body.on(ice.ink2)),
            ]),
          ),
        ),
    ], right: [
      if (!s.cloud.signedIn)
        message('30 kişilik ligde yarış', 'Puanların sunucuda sayıldığı için giriş gerekir. Adın görünmez, sana rastgele bir takma ad verilir.', action: 'Giriş Yap', onTap: () => push(context, const SignInPage()))
      else if (_error != null)
        message('Sıralama yüklenemedi', _error!, action: 'Tekrar Dene', onTap: _load)
      else if (_mode == 1) ...[
        if (_friends == null)
          Text('Arkadaşlar yükleniyor…', textAlign: TextAlign.center, style: T.body.on(ice.ink2))
        else if (friends.length <= 1)
          message('Henüz arkadaşın yok', 'Arkadaşının 8 haneli davet kodunu gir veya kendi kodunu paylaş.', action: 'Arkadaş Ekle', onTap: _addFriend)
        else
          Frost(
            child: Column(children: [
              for (final (i, r) in friends.indexed)
                Container(
                  constraints: const BoxConstraints(minHeight: 60),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                  decoration: BoxDecoration(color: r.isMe ? ice.soft : null, border: i == friends.length - 1 ? null : Border(bottom: BorderSide(color: ice.line, width: .5))),
                  child: Row(spacing: 14, children: [
                    Expanded(
                      child: MergeSemantics(
                        child: Row(spacing: 14, children: [
                          SizedBox(width: 26, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text('${r.place}', style: T.headline.on(r.place <= 3 ? ice.tint : ice.ink2)))),
                          ExcludeSemantics(
                            child: Container(
                              width: 38,
                              height: 38,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(color: r.isMe ? Ice.button : ice.fill, shape: BoxShape.circle),
                              child: Text(r.nickname.characters.first, textScaler: TextScaler.noScaling, style: T.headline.on(r.isMe ? const Color(0xFFFFFFFF) : ice.ink)),
                            ),
                          ),
                          Expanded(
                            child: Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, children: [
                              Text(r.nickname, semanticsLabel: r.isMe ? '${r.nickname}, sen' : null, style: (r.isMe ? T.headline : T.body).on(ice.ink)),
                              Text('${thousands(r.xp)} XP', style: T.sub.on(ice.ink2)),
                            ]),
                          ),
                        ]),
                      ),
                    ),
                    if (!r.isMe)
                      Tap(
                        onTap: () => _removeFriend(r),
                        label: '${r.nickname} arkadaşlıktan çıkar',
                        radius: 22,
                        child: SizedBox.square(dimension: 48, child: Icon(CupertinoIcons.xmark_circle, size: 20, color: ice.ink2)),
                      ),
                  ]),
                ),
            ]),
          ),
      ] else if (!s.inLeague)
        message('Ligde değilsin', 'İstediğin zaman yeniden katılabilirsin. Çalışman bundan etkilenmez.', action: 'Lige Katıl', onTap: () {
          _user = null;
          s.setInLeague(true);
        })
      else if (_rows == null)
        Text('Sıralama yükleniyor…', textAlign: TextAlign.center, style: T.body.on(ice.ink2))
      else if (rows.isEmpty)
        message('Bu hafta henüz puanın yok', 'Bir tur çalış, sıralamadaki yerini al.', action: 'Başla', onTap: () => openRound(context))
      else
        Frost(
          child: Column(children: [
            for (final (i, r) in rows.indexed)
              MergeSemantics(
                child: Container(
                  constraints: const BoxConstraints(minHeight: 60),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                  decoration: BoxDecoration(color: r.isMe ? ice.soft : null, border: i == rows.length - 1 ? null : Border(bottom: BorderSide(color: ice.line, width: .5))),
                  child: Row(spacing: 14, children: [
                    SizedBox(width: 26, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text('${r.place}', style: T.headline.on(r.place <= 3 ? ice.tint : ice.ink2)))),
                    ExcludeSemantics(
                      child: Container(
                        width: 38,
                        height: 38,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: r.isMe ? Ice.button : ice.fill, shape: BoxShape.circle),
                        child: Text(r.nickname.characters.first, textScaler: TextScaler.noScaling, style: T.headline.on(r.isMe ? const Color(0xFFFFFFFF) : ice.ink)),
                      ),
                    ),
                    Expanded(
                      child: Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, children: [
                        Text(r.nickname, semanticsLabel: r.isMe ? '${r.nickname}, sen' : null, style: (r.isMe ? T.headline : T.body).on(ice.ink)),
                        Text('${thousands(r.xp)} XP', style: T.sub.on(ice.ink2)),
                      ]),
                    ),
                  ]),
                ),
              ),
          ]),
        ),
      if (_mode == 0 && active && rows.length >= 10) Text('Son 5 kişi bir alt lige geçer.', textAlign: TextAlign.center, style: T.note.on(ice.ink2)),
    ]);
  }
}

class _FriendCodeForm extends StatefulWidget {
  const _FriendCodeForm();
  @override
  State<_FriendCodeForm> createState() => _FriendCodeFormState();
}

class _FriendCodeFormState extends State<_FriendCodeForm> {
  final _c = TextEditingController();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _submit() {
    final clean = _c.text.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toUpperCase();
    if (clean.length != 8) return;
    Navigator.of(context).pop(clean);
  }

  @override
  Widget build(BuildContext context) {
    final ice = Ice.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 14, children: [
      Text('Arkadaşının 8 haneli davet kodunu yaz.', style: T.sub.on(ice.ink2)),
      CupertinoTextField(
        controller: _c,
        placeholder: 'ABCD-EFGH',
        autofocus: true,
        textAlign: TextAlign.center,
        style: T.number.on(ice.ink).copyWith(letterSpacing: 4),
        placeholderStyle: T.body.on(ice.ink2),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(color: ice.card, borderRadius: BorderRadius.circular(26), border: Border.all(color: ice.edge)),
        textCapitalization: TextCapitalization.characters,
        autocorrect: false,
        inputFormatters: [LengthLimitingTextInputFormatter(9)],
        onSubmitted: (_) => _submit(),
      ),
      PrimaryButton('Ekle', onTap: _submit),
    ]);
  }
}

class _Medal extends CustomPainter {
  _Medal(this.colors);
  final List<Color> colors;
  @override
  void paint(Canvas canvas, Size size) {
    Path p(List<double> v) => Path()..addPolygon([for (var i = 0; i < v.length; i += 2) Offset(v[i], v[i + 1])], true);
    canvas.drawPath(p([32, 1, 59, 16.5, 59, 47.5, 32, 71, 5, 47.5, 5, 16.5]),
        Paint()..shader = LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors).createShader(const Rect.fromLTWH(5, 1, 54, 70)));
    void light(List<double> v, double o) => canvas.drawPath(p(v), Paint()..color = Color.fromRGBO(255, 255, 255, o));
    light([32, 8, 53, 20, 53, 44, 32, 63, 11, 44, 11, 20], .28);
    light([32, 8, 53, 20, 32, 34], .35);
    light([11, 20, 32, 34, 32, 63, 11, 44], .16);
  }

  @override
  bool shouldRepaint(_Medal o) => o.colors != colors;
}
