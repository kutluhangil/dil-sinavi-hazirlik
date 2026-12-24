import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';

/// Definition of a single trackable achievement badge.
class AchievementDef {
  const AchievementDef({
    required this.id,
    required this.mark,
    required this.titleTr,
    required this.titleEn,
    required this.descTr,
    required this.descEn,
    required this.icon,
    required this.accent,
    required this.accentSoft,
    required this.target,
    required this.xpTag,
  });

  final String id, mark, titleTr, titleEn, descTr, descEn, xpTag;
  final IconData icon;
  final Color accent, accentSoft;
  final int target;

  String title(bool en) => en ? titleEn : titleTr;
  String desc(bool en) => en ? descEn : descTr;
}

/// Live evaluated state of an achievement against the user's progress.
class AchievementState {
  const AchievementState({required this.def, required this.progress, required this.earned});
  final AchievementDef def;
  final int progress;
  final bool earned;

  double get ratio => def.target <= 0 ? (earned ? 1 : 0) : (progress / def.target).clamp(0, 1).toDouble();
}

const achievementCatalog = <AchievementDef>[
  AchievementDef(
    id: 'first_word',
    mark: '1',
    titleTr: 'İlk Adım',
    titleEn: 'First Step',
    descTr: 'İlk kelimeni çalıştın.',
    descEn: 'Reviewed your very first word.',
    icon: CupertinoIcons.sparkles,
    accent: Color(0xFF1E6EF4),
    accentSoft: Color(0xFFDCEBFF),
    target: 1,
    xpTag: '+25 XP',
  ),
  AchievementDef(
    id: 'ten_words',
    mark: '10',
    titleTr: 'Isınma Turu',
    titleEn: 'Warm-Up',
    descTr: '10 farklı kelime çalıştın.',
    descEn: 'Studied 10 unique words.',
    icon: CupertinoIcons.book_fill,
    accent: Color(0xFF2E7D6B),
    accentSoft: Color(0xFFD6F4EB),
    target: 10,
    xpTag: '+50 XP',
  ),
  AchievementDef(
    id: 'hundred_words',
    mark: '100',
    titleTr: 'Kelime Avcısı',
    titleEn: 'Word Hunter',
    descTr: '100 farklı kelimeye ulaştın.',
    descEn: 'Reached 100 unique words.',
    icon: CupertinoIcons.bolt_fill,
    accent: Color(0xFF6B4FC6),
    accentSoft: Color(0xFFE9E2FF),
    target: 100,
    xpTag: '+150 XP',
  ),
  AchievementDef(
    id: 'daily_goal',
    mark: '✓',
    titleTr: 'Günlük Zafer',
    titleEn: 'Daily Victory',
    descTr: 'İlk günlük hedefini tamamladın.',
    descEn: 'Completed your first daily goal.',
    icon: CupertinoIcons.checkmark_seal_fill,
    accent: Color(0xFF1A8E5F),
    accentSoft: Color(0xFFD4F5E5),
    target: 1,
    xpTag: '+75 XP',
  ),
  AchievementDef(
    id: 'streak_3',
    mark: '3g',
    titleTr: 'Ritim Tuttu',
    titleEn: 'Finding Rhythm',
    descTr: '3 gün üst üste hedefini tutturdun.',
    descEn: 'Hit your daily goal 3 days in a row.',
    icon: CupertinoIcons.flame_fill,
    accent: Color(0xFFF07A13),
    accentSoft: Color(0xFFFFE6CE),
    target: 3,
    xpTag: '+100 XP',
  ),
  AchievementDef(
    id: 'streak_7',
    mark: '7g',
    titleTr: 'Haftalık Alev',
    titleEn: 'Weekly Flame',
    descTr: '7 günlük kesintisiz seri yaptın.',
    descEn: 'Built a 7-day study streak.',
    icon: CupertinoIcons.sun_max_fill,
    accent: Color(0xFFE5484D),
    accentSoft: Color(0xFFFFDCE0),
    target: 7,
    xpTag: '+250 XP',
  ),
  AchievementDef(
    id: 'combo_10',
    mark: '×10',
    titleTr: 'Seri Bilgin',
    titleEn: 'Combo Master',
    descTr: 'Üst üste 10 kelimeyi doğru bildin.',
    descEn: 'Answered 10 words right in a row.',
    icon: CupertinoIcons.star_fill,
    accent: Color(0xFFD99A1E),
    accentSoft: Color(0xFFFFF0C4),
    target: 10,
    xpTag: '+100 XP',
  ),
  AchievementDef(
    id: 'first_match',
    mark: '2×2',
    titleTr: 'Hızlı Eşleştirici',
    titleEn: 'Quick Matcher',
    descTr: 'Bir eşleştirme oyununu bitirdin.',
    descEn: 'Finished a word matching game.',
    icon: CupertinoIcons.rectangle_grid_2x2_fill,
    accent: Color(0xFF28879E),
    accentSoft: Color(0xFFD4F1F8),
    target: 1,
    xpTag: '+60 XP',
  ),
  AchievementDef(
    id: 'first_list',
    mark: '★',
    titleTr: 'Koleksiyoncu',
    titleEn: 'Collector',
    descTr: 'İlk kişisel kelime listeni oluşturdun.',
    descEn: 'Created your first custom word list.',
    icon: CupertinoIcons.folder_fill,
    accent: Color(0xFF4A5BC0),
    accentSoft: Color(0xFFDDE3FF),
    target: 1,
    xpTag: '+50 XP',
  ),
  AchievementDef(
    id: 'perfect_quiz',
    mark: '10/10',
    titleTr: 'Tam Puan',
    titleEn: 'Perfect Score',
    descTr: 'Sınav provasında 10 sorunun 10\'unu bildin.',
    descEn: 'Scored 10/10 in a practice quiz.',
    icon: CupertinoIcons.rosette,
    accent: Color(0xFFC2410C),
    accentSoft: Color(0xFFFFE1D6),
    target: 1,
    xpTag: '+200 XP',
  ),
  AchievementDef(
    id: 'lasting_25',
    mark: '25',
    titleTr: 'Kalıcı Hafıza',
    titleEn: 'Long-Term Memory',
    descTr: '25 kelimeyi kalıcı hafızaya aldın.',
    descEn: 'Moved 25 words into long-term memory.',
    icon: CupertinoIcons.lightbulb_fill,
    accent: Color(0xFF8B5CF6),
    accentSoft: Color(0xFFEDE4FF),
    target: 25,
    xpTag: '+200 XP',
  ),
  AchievementDef(
    id: 'profile_pro',
    mark: '✦',
    titleTr: 'Kendi Tarzın',
    titleEn: 'Make It Yours',
    descTr: 'Profilini adın, fotoğrafın veya hedef notunla özelleştirdin.',
    descEn: 'Customized your profile with your name, photo, or goal note.',
    icon: CupertinoIcons.person_crop_circle_badge_checkmark,
    accent: Color(0xFFDF5286),
    accentSoft: Color(0xFFFFDCE9),
    target: 1,
    xpTag: '+40 XP',
  ),
];
