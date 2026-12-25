import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons, CupertinoSwitch, CupertinoTextField;
import 'package:material_ui/material_ui.dart' show showLicensePage;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../logic/achievements.dart';
import '../logic/rules.dart';
import '../logic/store.dart';
import '../services/services.dart';
import '../ui/backdrop.dart';
import '../ui/falling_words.dart';
import '../ui/l10n.dart';
import '../ui/mascot.dart';
import '../ui/parts.dart';
import '../ui/theme.dart';
import 'account.dart';
import 'achievements.dart';
import 'app_icon.dart';
import 'exam.dart';
import 'intro.dart';
import 'legal.dart';
import 'open.dart';
import 'wallpaper.dart';
import 'widget_studio.dart';
import 'words.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context), ice = Ice.of(context), en = L.en(context);
    final unlocked = s.unlockedAchievementCount, totalAch = s.achievements.length;

    return Panes(left: [
      Semantics(header: true, child: Text(L.t(context, 'Profil', 'Profile'), style: T.large.on(ice.ink))),
      const _Hero(),
      // Stats & 12-week Calendar Card
      Frost(
        padding: const EdgeInsets.fromLTRB(12, 18, 12, 18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 18, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: Metric(thousands(s.cards.length), L.t(context, 'kelime', 'words'))),
            Expanded(child: Metric('${s.longestStreak}', L.t(context, 'en uzun seri', 'best streak'))),
            Expanded(child: Metric('${s.studyDays}', L.t(context, 'çalışma günü', 'study days'))),
          ]),
          const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: _Calendar()),
        ]),
      ),
    ], right: [
      // Achievements Showcase Card (interactive, opens full AchievementsPage)
      Frost(
        radius: 26,
        child: Tap(
          onTap: () => push(context, const AchievementsPage()),
          shrink: false,
          radius: 26,
          child: Stack(children: [
            const Positioned.fill(child: FamilyDoodleField(seed: 55, count: 6, opacity: 0.45)),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 14, children: [
                Row(spacing: 10, children: [
                  const MascotFloat(asset: MascotFloat.trophy, size: 46, bob: 3, interactive: false),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 2, children: [
                      Text(L.t(context, 'Başarımlar', 'Achievements'), style: T.headline.on(ice.ink)),
                      Text(
                        L.t(context, '$unlocked / $totalAch rozet açıldı', '$unlocked / $totalAch badges unlocked'),
                        style: T.note.on(ice.ink2),
                      ),
                    ]),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(color: ice.soft, borderRadius: BorderRadius.circular(14)),
                    child: Text(L.t(context, 'Tümü', 'View all'), style: T.note.bold.on(ice.tint)),
                  ),
                ]),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final a in s.achievements.take(4)) Expanded(child: _MiniAchievementPill(a, en: en)),
                  ],
                ),
              ]),
            ),
          ]),
        ),
      ),
      // Menu rows
      Frost(
        child: Column(children: [
          ListRow(leading: const IconTile(CupertinoIcons.calendar, Color(0xFFE5484D)), title: L.t(context, 'Sınavım', 'My Exam'), value: s.exam.title, onTap: () => openExam(context)),
          ListRow(leading: const IconTile(CupertinoIcons.book_fill, Color(0xFF2E7D6B)), title: L.t(context, 'Kelimelerim', 'My Words'), onTap: () => openWords(context, WordFilter.all)),
          ListRow(leading: const IconTile(CupertinoIcons.folder_fill, Color(0xFF2E7D6B)), title: L.t(context, 'Listelerim', 'My Lists'), value: s.customLists.isEmpty ? null : '${s.customLists.length}', onTap: () => openLists(context)),
          ListRow(leading: const IconTile(CupertinoIcons.bell_fill, Ice.danger), title: L.t(context, 'Hatırlatma', 'Reminder'), value: s.reminder == null ? L.t(context, 'Kapalı', 'Off') : clock(s.reminder!), onTap: () => _reminder(context, s)),
          if (s.shop.available) ListRow(leading: const IconTile(CupertinoIcons.star_fill, Ice.button), title: 'Premium', value: s.shop.premium ? L.t(context, 'Açık', 'Active') : null, onTap: () => openPaywall(context)),
          ListRow(
            leading: const IconTile(CupertinoIcons.person_crop_circle_fill, Color(0xFF4A5BC0)),
            title: s.cloud.available ? L.t(context, 'Hesap', 'Account') : L.t(context, 'Verilerim', 'My Data'),
            value: !s.cloud.available
                ? null
                : s.cloud.signedIn
                    ? L.t(context, 'Yedekleniyor', 'Synced')
                    : L.t(context, 'Giriş yapılmadı', 'Not signed in'),
            onTap: () => push(context, const AccountPage()),
          ),
          ListRow(leading: const IconTile(CupertinoIcons.gear_solid, Color(0xFF5B6B80)), title: L.t(context, 'Ayarlar', 'Settings'), value: s.lang.label, last: true, onTap: () => push(context, const SettingsPage())),
        ]),
      ),
    ]);
  }

  Future<void> _reminder(BuildContext context, Store s) async {
    const times = [8 * 60, 12 * 60 + 30, 18 * 60, 20 * 60, 21 * 60 + 30];
    final pick = await sheet<int>(
      context,
      title: L.read(context, 'Hatırlatma', 'Reminder'),
      child: (c) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 14, children: [
        Text(L.t(c, 'Günde en çok bir bildirim. Hedefini tamamladığın gün gelmez.', 'At most one reminder a day. Skipped once your daily goal is done.'), style: T.sub.on(Ice.of(c).ink2)),
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: ColoredBox(
            color: Ice.of(c).fill,
            child: Column(children: [
              ListRow(title: L.t(c, 'Kapalı', 'Off'), titleBold: s.reminder == null, selected: s.reminder == null, chevron: false, minHeight: 52, onTap: () => Navigator.of(c).pop(-1)),
              for (final t in times) ListRow(title: clock(t), titleBold: s.reminder == t, selected: s.reminder == t, chevron: false, minHeight: 52, last: t == times.last, onTap: () => Navigator.of(c).pop(t)),
            ]),
          ),
        ),
      ]),
    );
    if (pick == null) return;
    final ok = await s.setReminder(pick < 0 ? null : pick);
    if (!ok && context.mounted) {
      await note(context, L.read(context, 'Bildirim izni kapalı. Telefonun ayarlarından bu uygulama için bildirimleri açabilirsin.', 'Notifications are disabled. You can enable them in system settings.'));
    }
  }
}

/// The words the user knows drop into the top of the card; below them who the user is.
class _Hero extends StatelessWidget {
  const _Hero();

  static List<WordBadge> _badges(Store s) => [
        for (final (i, w) in s.knownWords.take(30).indexed)
          // Today's words always stand out; of the others every third, so the pile stays lively.
          (text: w.lemma, colour: i.isEven && dayOf(s.cards[w.id]!.lastReview) == s.today || i % 3 == 0 ? BadgeColour.values[w.id % BadgeColour.values.length] : null),
      ];

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context), ice = Ice.of(context), l = levelFor(s.totalXp), words = _badges(s);
    void edit() => push(context, const EditProfilePage());
    return Frost(
      radius: 30,
      child: Stack(children: [
        Positioned(
          left: -120,
          top: -170,
          width: 460,
          height: 400,
          child: IgnorePointer(
            child: DecoratedBox(decoration: BoxDecoration(gradient: RadialGradient(radius: .5, colors: [BadgeColour.purple.fill.withValues(alpha: ice.dark ? .42 : .16), BadgeColour.purple.fill.withValues(alpha: 0)]))),
          ),
        ),
        Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (words.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(32, 74, 32, 22),
              child: Text(L.t(context, 'Bildiğin kelimeler buraya dökülecek.', 'The words you know will drop in here.'), textAlign: TextAlign.center, style: T.body.on(ice.ink2)),
            )
          else
            FallingWords(
              words: words,
              height: 268,
              label: L.t(context, 'Bildiğin ${s.knownWords.length} kelimeden bazıları', 'Some of the ${s.knownWords.length} words you know'),
              hint: L.t(context, 'Tut, fırlat, telefonu salla', 'Grab, throw, shake the phone'),
            ),
          Tap(
            onTap: edit,
            shrink: false,
            radius: 24,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 14, children: [
                Row(spacing: 16, children: [
                  PortraitAvatar(index: s.avatar, photoBytes: s.photoBytes),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 2, children: [
                      Text(s.name ?? L.t(context, 'Adını ekle', 'Add your name'), style: T.number.on(s.name == null ? ice.tint : ice.ink).copyWith(fontWeight: FontWeight.w600)),
                      Text('${L.t(context, 'Seviye', 'Level')} ${l.level} · ${L.rankTitle(context, l.level)}', style: T.body.on(ice.ink2)),
                    ]),
                  ),
                ]),
                Text(
                  s.bio ?? L.t(context, 'Fotoğraf ve hedef notu eklemek için dokun.', 'Tap to add a photo and your goal.'),
                  style: s.bio == null ? T.sub.on(ice.ink2) : T.title.on(ice.ink).copyWith(fontWeight: FontWeight.w500),
                ),
              ]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 10, children: [
              Wrap(spacing: 6, runSpacing: 6, children: [
                _MiniPill(icon: CupertinoIcons.flame_fill, iconColor: const Color(0xFFF07A13), text: L.t(context, '${s.currentStreak} gün', '${s.currentStreak} days')),
                _MiniPill(icon: CupertinoIcons.book_fill, iconColor: Ice.button, text: s.exam.title),
              ]),
              Wrap(alignment: WrapAlignment.spaceBetween, spacing: 8, runSpacing: 2, children: [
                Text('${thousands(s.totalXp)} XP', style: T.note.bold.on(ice.ink)),
                Text(L.t(context, 'Sonraki için ${thousands(l.cost - l.into)} XP kaldı', '${thousands(l.cost - l.into)} XP to next level'), style: T.note.on(ice.ink2)),
              ]),
              ExcludeSemantics(child: ProgressBar(value: l.into / l.cost, label: '')),
            ]),
          ),
        ]),
        Positioned(top: 10, right: 10, child: RoundGlass(icon: CupertinoIcons.pencil, label: L.t(context, 'Profili düzenle', 'Edit profile'), onTap: edit)),
      ]),
    );
  }
}

/// The picture as a tall rounded card, like the portrait on a portfolio.
class PortraitAvatar extends StatelessWidget {
  const PortraitAvatar({super.key, required this.index, this.photoBytes});
  final int index;
  final Uint8List? photoBytes;

  static const _size = Size(64, 82);

  @override
  Widget build(BuildContext context) {
    final icon = index < avatars.length ? avatars[index] : null, photo = photoBytes;
    return ExcludeSemantics(
      child: Container(
        width: _size.width,
        height: _size.height,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: icon == null ? Ice.of(context).fill : null,
          gradient: icon == null ? null : LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [icon.$3, icon.$4]),
          borderRadius: BorderRadius.circular(20),
        ),
        child: photo != null
            ? Image.memory(photo, fit: BoxFit.cover, gaplessPlayback: true)
            : icon != null
                ? Icon(icon.$1, size: 32, color: const Color(0xFFFFFFFF))
                : Center(child: ProfileAvatar(index: index, size: 52)),
      ),
    );
  }
}

class _MiniPill extends StatelessWidget {
  const _MiniPill({required this.icon, required this.iconColor, required this.text});
  final IconData icon;
  final Color iconColor;
  final String text;

  @override
  Widget build(BuildContext context) {
    final ice = Ice.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: ice.dark ? const Color(0xFF1C2A3E) : const Color(0xFFF3F8FE),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ice.edge, width: 0.8),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, spacing: 4, children: [
        Icon(icon, size: 13, color: iconColor),
        Text(text, style: T.note.bold.on(ice.ink)),
      ]),
    );
  }
}

class _MiniAchievementPill extends StatelessWidget {
  const _MiniAchievementPill(this.a, {required this.en});
  final AchievementState a;
  final bool en;

  @override
  Widget build(BuildContext context) {
    final ice = Ice.of(context), d = a.def;
    return Column(spacing: 6, children: [
      Container(
        width: 52,
        height: 52,
        decoration: a.earned
            ? BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [d.accentSoft, d.accent]),
                boxShadow: [BoxShadow(color: d.accent.withValues(alpha: 0.28), blurRadius: 10, offset: const Offset(0, 4))],
              )
            : BoxDecoration(shape: BoxShape.circle, color: ice.fill),
        child: Icon(d.icon, size: 22, color: a.earned ? const Color(0xFFFFFFFF) : ice.ink3),
      ),
      Text(d.title(en), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: T.note.on(a.earned ? ice.ink : ice.ink2)),
    ]);
  }
}

// ---------- Name, photo & character avatars ----------

/// Classic icon avatars (indices 0..7 preserved for existing profiles/tests).
const avatars = <(IconData, (String, String), Color, Color)>[
  (CupertinoIcons.snow, ('Kar', 'Snow'), Color(0xFF5E9BE6), Color(0xFF2A66BE)),
  (CupertinoIcons.flame_fill, ('Alev', 'Flame'), Color(0xFFF08A3C), Color(0xFFC2410C)),
  (CupertinoIcons.star_fill, ('Yıldız', 'Star'), Color(0xFFD9A52E), Color(0xFF9A6412)),
  (CupertinoIcons.tree, ('Ağaç', 'Tree'), Color(0xFF4FA88F), Color(0xFF1F6B58)),
  (CupertinoIcons.moon_stars_fill, ('Ay', 'Moon'), Color(0xFF7583D9), Color(0xFF3B47A3)),
  (CupertinoIcons.heart_fill, ('Kalp', 'Heart'), Color(0xFFE77A95), Color(0xFFB4304F)),
  (CupertinoIcons.rocket_fill, ('Roket', 'Rocket'), Color(0xFF9B7BD8), Color(0xFF5F3FA6)),
  (CupertinoIcons.paw, ('Pati', 'Paw'), Color(0xFF8A99AC), Color(0xFF46566B)),
];

const _characterNames = [('Bulut', 'Cloud'), ('Fasulye', 'Bean'), ('Çiçek', 'Flower'), ('Üçgen', 'Triangle')];

/// Renders custom uploaded photo, Family-style character (index 8..11), or classic icon avatar (index 0..7).
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, required this.index, required this.size, this.photoBytes});
  final int index;
  final double size;
  final Uint8List? photoBytes;

  @override
  Widget build(BuildContext context) {
    if (photoBytes != null) {
      return ClipOval(
        child: Image.memory(photoBytes!, width: size, height: size, fit: BoxFit.cover),
      );
    }
    if (index >= avatars.length && index < avatars.length + _characterNames.length) {
      return ExcludeSemantics(
        child: SizedBox(
          width: size,
          height: size,
          child: CustomPaint(painter: CharacterAvatarPainter(index - avatars.length)),
        ),
      );
    }
    return Avatar(index, size);
  }
}

class Avatar extends StatelessWidget {
  const Avatar(this.index, this.size, {super.key});
  final int index;
  final double size;
  @override
  Widget build(BuildContext context) {
    final (icon, _, a, b) = avatars[index % avatars.length];
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [a, b])),
        child: Icon(icon, size: size * .5, color: const Color(0xFFFFFFFF)),
      ),
    );
  }
}

/// Full profile editor: live preview, photo or character, name, and study bio.
class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});
  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late final _name = TextEditingController(text: Scope.read(context).name);
  late final _bio = TextEditingController(text: Scope.read(context).bio);
  late int _avatar = Scope.read(context).avatar;
  late Uint8List? _photo = Scope.read(context).photoBytes;
  bool _clearPhoto = false;

  @override
  void dispose() {
    _name.dispose();
    _bio.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    try {
      final bytes = await Scope.read(context).files.pickImage();
      if (bytes != null && mounted) {
        setState(() {
          _photo = bytes;
          _clearPhoto = false;
        });
      }
    } on AppError catch (e) {
      if (mounted) await note(context, L.error(context, e));
    }
  }

  void _save() {
    Scope.read(context).setProfileDetails(
      nameText: _name.text,
      bioText: _bio.text,
      avatarIndex: _avatar,
      photo: _photo,
      clearPhoto: _clearPhoto,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final ice = Ice.of(context);
    return SubPage(
      title: L.t(context, 'Profili düzenle', 'Edit Profile'),
      footer: PrimaryButton(L.t(context, 'Kaydet', 'Save'), onTap: _save),
      children: [
        Frost(
          radius: 28,
          padding: const EdgeInsets.all(18),
          child: Row(spacing: 16, children: [
            PortraitAvatar(index: _avatar, photoBytes: _photo),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 2, children: [
                Text(_name.text.trim().isEmpty ? L.t(context, 'Senin Adın', 'Your Name') : _name.text.trim(), style: T.title.on(ice.ink)),
                Text(_bio.text.trim().isEmpty ? L.t(context, 'Kısa hedef notun burada görünür', 'Your study motto appears here') : _bio.text.trim(), style: T.sub.on(ice.ink2)),
              ]),
            ),
          ]),
        ),
        // Profile photo & avatar section
        Frost(
          padding: const EdgeInsets.all(18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 14, children: [
            Row(children: [
              Expanded(child: Text(L.t(context, 'Profil fotoğrafı ve karakter', 'Profile Photo & Avatar'), style: T.headline.on(ice.ink))),
              if (_photo != null)
                Tap(
                  onTap: () => setState(() {
                    _photo = null;
                    _clearPhoto = true;
                  }),
                  radius: 12,
                  child: Padding(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), child: Text(L.t(context, 'Kaldır', 'Remove'), style: T.note.bold.on(ice.no))),
                ),
            ]),
            GlassButton(
              L.t(context, 'Fotoğraf yükle', 'Upload profile photo'),
              icon: CupertinoIcons.camera_fill,
              onTap: _pickPhoto,
            ),
            Text(L.t(context, 'Sevimli karakterler', 'Playful buddies'), style: T.note.bold.on(ice.ink2)),
            Wrap(alignment: WrapAlignment.center, spacing: 12, runSpacing: 12, children: [
              for (var k = 0; k < _characterNames.length; k++)
                () {
                  final idx = avatars.length + k;
                  final selected = _photo == null && _avatar == idx;
                  return Tap(
                    onTap: () => setState(() {
                      _avatar = idx;
                      _photo = null;
                      _clearPhoto = true;
                    }),
                    label: L.t(context, _characterNames[k].$1, _characterNames[k].$2),
                    selected: selected,
                    radius: 34,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: selected ? Ice.button : const Color(0x00000000), width: 3)),
                      child: SizedBox(width: 56, height: 56, child: CustomPaint(painter: CharacterAvatarPainter(k))),
                    ),
                  );
                }(),
            ]),
            Text(L.t(context, 'Klasik simgeler', 'Classic icons'), style: T.note.bold.on(ice.ink2)),
            Wrap(alignment: WrapAlignment.center, spacing: 10, runSpacing: 10, children: [
              for (final (i, a) in avatars.indexed)
                Tap(
                  onTap: () => setState(() {
                    _avatar = i;
                    _photo = null;
                    _clearPhoto = true;
                  }),
                  label: L.t(context, a.$2.$1, a.$2.$2),
                  selected: _photo == null && _avatar == i,
                  radius: 30,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: _photo == null && _avatar == i ? Ice.button : const Color(0x00000000), width: 3)),
                    child: Avatar(i, 48),
                  ),
                ),
            ]),
          ]),
        ),
        // Name & Bio inputs
        Frost(
          padding: const EdgeInsets.all(18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 12, children: [
            Text(L.t(context, 'Bilgilerin', 'About You'), style: T.headline.on(ice.ink)),
            CupertinoTextField(
              controller: _name,
              placeholder: L.t(context, 'Adın', 'Your name'),
              style: T.body.on(ice.ink),
              placeholderStyle: T.body.on(ice.ink2),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
              decoration: BoxDecoration(color: ice.card, borderRadius: BorderRadius.circular(22), border: Border.all(color: ice.edge)),
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              inputFormatters: [LengthLimitingTextInputFormatter(24)],
              onChanged: (_) => setState(() {}),
            ),
            CupertinoTextField(
              controller: _bio,
              placeholder: L.t(context, 'Kısa hedef notu (örn. YDS 90+ hedefi)', 'Short study motto (e.g. Targeting IELTS 8.0)'),
              style: T.body.on(ice.ink),
              placeholderStyle: T.body.on(ice.ink2),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
              decoration: BoxDecoration(color: ice.card, borderRadius: BorderRadius.circular(22), border: Border.all(color: ice.edge)),
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              inputFormatters: [LengthLimitingTextInputFormatter(80)],
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _save(),
            ),
            Text(L.t(context, 'Profil bilgilerin ve fotoğrafların yalnız bu cihazda tutulur.', 'Your profile info and photos stay privately on this device.'), style: T.note.on(ice.ink2)),
          ]),
        ),
      ],
    );
  }
}

/// The last twelve weeks, one square a day, Monday on top.
class _Calendar extends StatelessWidget {
  const _Calendar();
  static const _weeks = 12;
  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context), ice = Ice.of(context), first = s.today - weekdayOf(s.today) - (_weeks - 1) * 7;
    final studied = s.days.entries.where((e) => e.key >= first && e.value.words > 0).length;
    Color colour(int day) {
      if (day > s.today) return const Color(0x00000000);
      final d = s.days[day];
      return d == null || d.words == 0 ? ice.fill : d.complete ? ice.tint : ice.mid;
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 10, children: [
      Text(L.t(context, 'Son $_weeks haftada $studied gün çalıştın', 'Studied $studied days in the last $_weeks weeks'), style: T.sub.bold.on(ice.ink)),
      ExcludeSemantics(
        child: Row(spacing: 4, children: [
          for (var w = 0; w < _weeks; w++)
            Expanded(
              child: Column(spacing: 4, children: [
                for (var d = 0; d < 7; d++)
                  AspectRatio(
                    aspectRatio: 1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: colour(first + w * 7 + d),
                        borderRadius: BorderRadius.circular(6),
                        border: first + w * 7 + d == s.today ? Border.all(color: ice.tint, width: 1.5) : null,
                      ),
                    ),
                  ),
              ]),
            ),
        ]),
      ),
      Text(L.t(context, 'En belirgin kareler, hedefini tamamladığın günler.', 'Brightest squares mark days you met your goal.'), style: T.note.on(ice.ink2)),
    ]);
  }
}

class SwitchRow extends StatelessWidget {
  const SwitchRow({super.key, required this.title, required this.value, required this.onChanged, this.subtitle, this.last = false});
  final String title;
  final String? subtitle;
  final bool value, last;
  final ValueChanged<bool> onChanged;
  @override
  Widget build(BuildContext context) => MergeSemantics(child: ListRow(title: title, subtitle: subtitle, last: last, trailing: CupertinoSwitch(value: value, activeTrackColor: Ice.button, onChanged: onChanged)));
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context), ice = Ice.of(context), en = L.en(context);
    final currentWallpaper = s.wallpaperBytes != null
        ? L.t(context, 'Özel Fotoğraf', 'Custom Photo')
        : wallpaperThemes[s.wallpaperIndex % wallpaperThemes.length].name(en);
    final currentIcon = appIconById(s.appIcon);
    return SubPage(title: L.t(context, 'Ayarlar', 'Settings'), children: [
      if (s.cloud.canSignIn) const AccountCard(),
      // Personalization: App Icon, Home Screen Widget, Wallpaper & 3D Spatial Depth
      Frost(
        child: Column(children: [
          ListRow(
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(currentIcon.asset, width: 32, height: 32, fit: BoxFit.cover),
            ),
            title: L.t(context, 'Uygulama İkonu', 'App Icon'),
            subtitle: L.t(context, '10 Stüdyo 3D ikon · Ana ekranda değiştir', '10 Studio 3D icons · Switch on Home Screen'),
            value: currentIcon.name(en),
            onTap: () => push(context, const AppIconPage()),
          ),
          ListRow(
            leading: const IconTile(CupertinoIcons.rectangle_grid_2x2_fill, Color(0xFFEA6B0A)),
            title: L.t(context, 'Ana Ekran Widget’ı', 'Home Screen Widget'),
            subtitle: L.t(context, 'İlerleme halkası · Seri · Günün kelimesi', 'Progress ring · Streak · Word of the day'),
            value: '${s.doneToday}/${s.target}',
            onTap: () => push(context, const WidgetStudioPage()),
          ),
          ListRow(
            leading: const IconTile(CupertinoIcons.photo_fill_on_rectangle_fill, Ice.button),
            title: L.t(context, 'Arka Plan & Tema', 'Wallpaper & Theme'),
            subtitle: L.t(
              context,
              '${wallpaperThemes.length} tema · ${s.wallpaperBlur <= 0.02 ? 'Orijinal' : 'Bokeh %${(s.wallpaperBlur * 100).round()}'} · ${s.spatialMotion ? '3D Açık' : '3D Kapalı'}',
              '${wallpaperThemes.length} themes · ${s.wallpaperBlur <= 0.02 ? 'Original' : 'Bokeh ${(s.wallpaperBlur * 100).round()}%'} · ${s.spatialMotion ? '3D On' : '3D Off'}',
            ),
            value: currentWallpaper,
            last: true,
            onTap: () => push(context, const WallpaperPage()),
          ),
        ]),
      ),
      // Language selector (Turkish / English)
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 10, children: [
        Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Text(L.t(context, 'Uygulama dili / Language', 'App Language / Dil'), style: T.headline.on(ice.ink))),
        Frost(
          padding: const EdgeInsets.all(5),
          child: Row(children: [
            for (final lang in AppLang.values)
              Expanded(
                child: Tap(
                  onTap: () {
                    buzz(s);
                    s.setLang(lang);
                  },
                  selected: s.lang == lang,
                  radius: 21,
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 46),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: s.lang == lang ? Ice.button : null, borderRadius: BorderRadius.circular(21)),
                    child: Text(lang.label, style: T.headline.on(s.lang == lang ? const Color(0xFFFFFFFF) : ice.ink)),
                  ),
                ),
              ),
          ]),
        ),
      ]),
      Frost(
        child: Column(children: [
          SwitchRow(title: L.t(context, 'Titreşim', 'Haptics'), value: s.haptics, onChanged: s.setHaptics),
          SwitchRow(
            title: L.t(context, 'Sade görünüm', 'Simple look'),
            subtitle: L.t(context, 'Bulanıklığı ve geçiş efektlerini kapatır. Eski telefonlarda daha akıcıdır.', 'Turns off live blur and motion effects for maximum smoothness.'),
            value: s.simple,
            onChanged: s.setSimple,
            last: !s.cloud.hasLeague && !s.cloud.hasAi,
          ),
          if (s.cloud.hasLeague)
            SwitchRow(
              title: L.t(context, 'Lige katıl', 'Join League'),
              subtitle: L.t(context, 'Kapalıyken adın hiçbir sıralamada görünmez.', 'When off, your nickname stays hidden from leaderboards.'),
              value: s.inLeague,
              onChanged: s.setInLeague,
              last: !s.cloud.hasAi,
            ),
          if (s.cloud.hasAi)
            SwitchRow(
              title: L.t(context, 'Yapay zekâ açıklaması', 'AI Explanations'),
              subtitle: L.t(context, 'İstediğin kelimede kısa sınav ipucu üretir. Günlük sınır uygulanır.', 'Generates concise exam tips on demand with a daily limit.'),
              value: s.aiConsent,
              onChanged: s.setAiConsent,
              last: true,
            ),
        ]),
      ),
      const GoalPicker(),
      Frost(
        child: Column(children: [
          ListRow(
            title: L.t(context, 'Uygulama turunu tekrar göster', 'Replay app tutorial'),
            leading: const IconTile(CupertinoIcons.compass_fill, Color(0xFF2E7D6B)),
            onTap: () {
              s.resetTour();
              Navigator.of(context).popUntil((r) => r.isFirst);
            },
          ),
          ListRow(title: L.t(context, 'Açılış tanıtımını gör', 'View welcome hero'), onTap: () => push(context, const IntroPreviewPage())),
          ListRow(title: L.t(context, 'Gizlilik ve yasal bilgiler', 'Privacy & legal'), onTap: () => push(context, const LegalIndex())),
          ListRow(title: L.t(context, 'Açık kaynak lisansları', 'Open-source licenses'), last: true, onTap: () => showLicensePage(context: context, applicationName: 'Hafızamda')),
        ]),
      ),
    ]);
  }
}
