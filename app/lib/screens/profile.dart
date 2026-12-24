import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons, CupertinoSwitch, CupertinoTextField;
import 'package:material_ui/material_ui.dart' show showLicensePage;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../logic/achievements.dart';
import '../logic/rules.dart';
import '../logic/store.dart';
import '../services/services.dart';
import '../ui/backdrop.dart';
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

/// Curated cover banners: 2 Family-style illustrated panoramic artworks + 4 animated gradient covers.
class CoverPreset {
  const CoverPreset({required this.titleTr, required this.titleEn, this.asset, required this.colors, this.doodleSeed = 11});
  final String titleTr, titleEn;
  final String? asset;
  final List<Color> colors;
  final int doodleSeed;
}

const coverPresets = <CoverPreset>[
  CoverPreset(
    titleTr: 'Bulut Bahçesi',
    titleEn: 'Cloud Garden',
    asset: 'assets/art/cover_sky.jpg',
    colors: [Color(0xFFE7F2FF), Color(0xFFD6E9FF)],
  ),
  CoverPreset(
    titleTr: 'Gece Çalışması',
    titleEn: 'Night Study',
    asset: 'assets/art/cover_twilight.jpg',
    colors: [Color(0xFF1B2848), Color(0xFF3E4E88)],
  ),
  CoverPreset(
    titleTr: 'Buzul Mavisi',
    titleEn: 'Glacier Sky',
    colors: [Color(0xFF3B82F6), Color(0xFF8EC5FC)],
    doodleSeed: 19,
  ),
  CoverPreset(
    titleTr: 'Nane Esintisi',
    titleEn: 'Mint Breeze',
    colors: [Color(0xFF2E9E7D), Color(0xFF8FE3C2)],
    doodleSeed: 31,
  ),
  CoverPreset(
    titleTr: 'Gün Batımı',
    titleEn: 'Warm Sunset',
    colors: [Color(0xFFF97316), Color(0xFFFDBA74)],
    doodleSeed: 47,
  ),
  CoverPreset(
    titleTr: 'Lavanta Bulut',
    titleEn: 'Lavender Mist',
    colors: [Color(0xFF6D5BD0), Color(0xFFC4B5FD)],
    doodleSeed: 61,
  ),
];

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context), ice = Ice.of(context), l = levelFor(s.totalXp), en = L.en(context);
    final unlocked = s.unlockedAchievementCount, totalAch = s.achievements.length;

    return Panes(left: [
      Semantics(header: true, child: Text(L.t(context, 'Profil', 'Profile'), style: T.large.on(ice.ink))),
      // Full redesigned Hero Profile Card with Cover Banner + Overlapping Photo/Avatar + Bio + Level
      Frost(
        radius: 30,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Stack(clipBehavior: Clip.none, children: [
            // Cover banner
            SizedBox(
              height: 158,
              width: double.infinity,
              child: _CoverBanner(coverIndex: s.coverIndex, customBytes: s.coverBytes),
            ),
            // Soft bottom scrim for contrast
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 46,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [const Color(0x00000000), const Color(0x300B1524)],
                    ),
                  ),
                ),
              ),
            ),
            // Floating Edit pill on top-right of cover
            Positioned(
              top: 8,
              right: 8,
              child: Tap(
                onTap: () => push(context, const EditProfilePage()),
                label: L.t(context, 'Profili düzenle', 'Edit profile'),
                radius: 22,
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 36, minWidth: 36),
                    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xD90B1524),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0x40FFFFFF), width: 0.75),
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, spacing: 6, children: [
                      const Icon(CupertinoIcons.camera_fill, size: 14, color: Color(0xFFFFFFFF)),
                      Text(L.t(context, 'Düzenle', 'Edit'), style: T.note.bold.on(const Color(0xFFFFFFFF))),
                    ]),
                  ),
                ),
              ),
            ),
            // Overlapping Circular Profile Photo / Avatar
            Positioned(
              left: 20,
              bottom: -42,
              child: Tap(
                onTap: () => push(context, const EditProfilePage()),
                label: L.t(context, 'Profili düzenle', 'Edit profile'),
                radius: 48,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: ice.dark ? const Color(0xFF152236) : const Color(0xFFFFFFFF),
                    boxShadow: const [BoxShadow(color: Color(0x280B1524), blurRadius: 14, offset: Offset(0, 6))],
                  ),
                  child: ProfileAvatar(index: s.avatar, size: 80, photoBytes: s.photoBytes),
                ),
              ),
            ),
            // Level + Exam pills aligned right of the overlapping avatar
            Positioned(
              right: 16,
              bottom: -34,
              child: Wrap(spacing: 6, children: [
                _MiniPill(
                  icon: CupertinoIcons.flame_fill,
                  iconColor: const Color(0xFFF07A13),
                  text: '${s.currentStreak}',
                ),
                _MiniPill(
                  icon: CupertinoIcons.book_fill,
                  iconColor: Ice.button,
                  text: s.exam.title,
                ),
              ]),
            ),
          ]),
          // Profile identity & XP progress
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 52, 20, 18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 6, children: [
              Tap(
                onTap: () => push(context, const EditProfilePage()),
                shrink: false,
                radius: 12,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 3, children: [
                  Wrap(spacing: 8, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
                    Text(
                      s.name ?? L.t(context, 'Adını ekle', 'Add your name'),
                      style: T.title.on(s.name == null ? ice.tint : ice.ink),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                      decoration: BoxDecoration(color: ice.soft, borderRadius: BorderRadius.circular(12)),
                      child: Text(
                        '${L.t(context, 'Seviye', 'Lvl')} ${l.level} · ${L.rankTitle(context, l.level)}',
                        style: T.note.bold.on(ice.tint),
                      ),
                    ),
                  ]),
                  Text(
                    s.bio ?? L.t(context, 'Fotoğraf, kapak görseli ve hedef notu eklemek için dokun.', 'Tap to add a photo, cover banner, and study motto.'),
                    style: T.sub.on(ice.ink2),
                  ),
                ]),
              ),
              const SizedBox(height: 6),
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 8,
                  runSpacing: 2,
                  children: [
                    Text('${thousands(s.totalXp)} XP', style: T.note.bold.on(ice.ink)),
                    Text(
                      L.t(context, 'Sonraki için ${thousands(l.cost - l.into)} XP kaldı', '${thousands(l.cost - l.into)} XP to next level'),
                      style: T.note.on(ice.ink2),
                    ),
                  ],
                ),
              ),
              ExcludeSemantics(child: ProgressBar(value: l.into / l.cost, label: '')),
            ]),
          ),
        ]),
      ),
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

class _CoverBanner extends StatelessWidget {
  const _CoverBanner({required this.coverIndex, this.customBytes});
  final int coverIndex;
  final Uint8List? customBytes;

  @override
  Widget build(BuildContext context) {
    if (customBytes != null) {
      return Image.memory(customBytes!, fit: BoxFit.cover, width: double.infinity, height: double.infinity);
    }
    final preset = coverPresets[coverIndex % coverPresets.length];
    if (preset.asset != null) {
      return Stack(fit: StackFit.expand, children: [
        Image.asset(preset.asset!, fit: BoxFit.cover, gaplessPlayback: true),
        const FamilyDoodleField(seed: 13, count: 6, opacity: 0.45, bright: true),
      ]);
    }
    return Stack(fit: StackFit.expand, children: [
      DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: preset.colors),
        ),
      ),
      FamilyDoodleField(seed: preset.doodleSeed, count: 12, opacity: 0.85, bright: true),
    ]);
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

// ---------- Name, photo, cover & character avatars ----------

/// Classic icon avatars (indices 0..7 preserved for existing profiles/tests).
const avatars = <(IconData, String, Color, Color)>[
  (CupertinoIcons.snow, 'Kar', Color(0xFF5E9BE6), Color(0xFF2A66BE)),
  (CupertinoIcons.flame_fill, 'Alev', Color(0xFFF08A3C), Color(0xFFC2410C)),
  (CupertinoIcons.star_fill, 'Yıldız', Color(0xFFD9A52E), Color(0xFF9A6412)),
  (CupertinoIcons.tree, 'Ağaç', Color(0xFF4FA88F), Color(0xFF1F6B58)),
  (CupertinoIcons.moon_stars_fill, 'Ay', Color(0xFF7583D9), Color(0xFF3B47A3)),
  (CupertinoIcons.heart_fill, 'Kalp', Color(0xFFE77A95), Color(0xFFB4304F)),
  (CupertinoIcons.rocket_fill, 'Roket', Color(0xFF9B7BD8), Color(0xFF5F3FA6)),
  (CupertinoIcons.paw, 'Pati', Color(0xFF8A99AC), Color(0xFF46566B)),
];

const _characterNames = ['Bulut', 'Fasulye', 'Çiçek', 'Üçgen'];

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

/// Full profile editor: live preview of cover + photo/character avatar, name, and study bio.
class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});
  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late final _name = TextEditingController(text: Scope.read(context).name);
  late final _bio = TextEditingController(text: Scope.read(context).bio);
  late int _avatar = Scope.read(context).avatar;
  late int _cover = Scope.read(context).coverIndex;
  late Uint8List? _photo = Scope.read(context).photoBytes;
  late Uint8List? _coverBytes = Scope.read(context).coverBytes;
  bool _clearPhoto = false, _clearCover = false;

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
      if (mounted) await note(context, e.message);
    }
  }

  Future<void> _pickCover() async {
    try {
      final bytes = await Scope.read(context).files.pickImage();
      if (bytes != null && mounted) {
        setState(() {
          _coverBytes = bytes;
          _clearCover = false;
        });
      }
    } on AppError catch (e) {
      if (mounted) await note(context, e.message);
    }
  }

  void _save() {
    Scope.read(context).setProfileDetails(
      nameText: _name.text,
      bioText: _bio.text,
      avatarIndex: _avatar,
      cover: _cover,
      photo: _photo,
      clearPhoto: _clearPhoto,
      coverImage: _coverBytes,
      clearCover: _clearCover,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final ice = Ice.of(context), en = L.en(context);
    return SubPage(
      title: L.t(context, 'Profili düzenle', 'Edit Profile'),
      footer: PrimaryButton(L.t(context, 'Kaydet', 'Save'), onTap: _save),
      children: [
        // Live cover + avatar preview card
        Frost(
          radius: 28,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Stack(clipBehavior: Clip.none, children: [
              SizedBox(
                height: 136,
                width: double.infinity,
                child: _CoverBanner(coverIndex: _cover, customBytes: _coverBytes),
              ),
              Positioned(
                left: 18,
                bottom: -36,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: ice.dark ? const Color(0xFF152236) : const Color(0xFFFFFFFF),
                  ),
                  child: ProfileAvatar(index: _avatar, size: 70, photoBytes: _photo),
                ),
              ),
            ]),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 44, 18, 16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 2, children: [
                Text(_name.text.trim().isEmpty ? L.t(context, 'Senin Adın', 'Your Name') : _name.text.trim(), style: T.headline.on(ice.ink)),
                Text(_bio.text.trim().isEmpty ? L.t(context, 'Kısa hedef notun burada görünür', 'Your study motto appears here') : _bio.text.trim(), style: T.note.on(ice.ink2)),
              ]),
            ),
          ]),
        ),
        // Cover picker section
        Frost(
          padding: const EdgeInsets.all(18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 12, children: [
            Row(children: [
              Expanded(child: Text(L.t(context, 'Kapak görseli', 'Cover Banner'), style: T.headline.on(ice.ink))),
              if (_coverBytes != null)
                Tap(
                  onTap: () => setState(() {
                    _coverBytes = null;
                    _clearCover = true;
                  }),
                  radius: 12,
                  child: Padding(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), child: Text(L.t(context, 'Kaldır', 'Remove'), style: T.note.bold.on(ice.no))),
                ),
            ]),
            GlassButton(
              L.t(context, 'Galeriden kapak fotoğrafı seç', 'Choose cover photo'),
              icon: CupertinoIcons.photo_on_rectangle,
              onTap: _pickCover,
            ),
            SizedBox(
              height: 76,
              child: ListView(scrollDirection: Axis.horizontal, children: [
                for (final (i, p) in coverPresets.indexed)
                  Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: Tap(
                      onTap: () => setState(() {
                        _cover = i;
                        _coverBytes = null;
                        _clearCover = true;
                      }),
                      label: en ? p.titleEn : p.titleTr,
                      selected: _coverBytes == null && _cover == i,
                      radius: 16,
                      child: Container(
                        width: 118,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: _coverBytes == null && _cover == i ? Ice.button : ice.edge,
                            width: _coverBytes == null && _cover == i ? 2.5 : 1,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Stack(fit: StackFit.expand, children: [
                            if (p.asset != null)
                              Image.asset(p.asset!, fit: BoxFit.cover)
                            else
                              DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(colors: p.colors))),
                            Align(
                              alignment: Alignment.bottomLeft,
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.fromLTRB(8, 4, 8, 5),
                                color: const Color(0x7A0B1524),
                                child: Text(en ? p.titleEn : p.titleTr, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFFFFFFFF))),
                              ),
                            ),
                          ]),
                        ),
                      ),
                    ),
                  ),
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
                    label: _characterNames[k],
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
                  label: a.$2,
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
              '10 tema · ${s.wallpaperBlur <= 0.02 ? 'Orijinal' : 'Bokeh %${(s.wallpaperBlur * 100).round()}'} · ${s.spatialMotion ? '3D Açık' : '3D Kapalı'}',
              '10 themes · ${s.wallpaperBlur <= 0.02 ? 'Original' : 'Bokeh ${(s.wallpaperBlur * 100).round()}%'} · ${s.spatialMotion ? '3D On' : '3D Off'}',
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
            last: !s.cloud.available,
          ),
          if (s.cloud.available)
            SwitchRow(
              title: L.t(context, 'Lige katıl', 'Join League'),
              subtitle: L.t(context, 'Kapalıyken adın hiçbir sıralamada görünmez.', 'When off, your nickname stays hidden from leaderboards.'),
              value: s.inLeague,
              onChanged: s.setInLeague,
            ),
          if (s.cloud.available)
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
          ListRow(title: L.t(context, 'Açık kaynak lisansları', 'Open-source licenses'), last: true, onTap: () => showLicensePage(context: context, applicationName: 'Dil Sınavı Hazırlık')),
        ]),
      ),
    ]);
  }
}
