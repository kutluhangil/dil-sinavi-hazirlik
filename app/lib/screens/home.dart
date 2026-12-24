import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';

import '../data/words.dart';
import '../logic/rules.dart';
import '../logic/store.dart';
import '../ui/l10n.dart';
import '../ui/mascot.dart';
import '../ui/parts.dart';
import '../ui/theme.dart';
import 'achievements.dart';
import 'open.dart';
import 'stats.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context), ice = Ice.of(context), done = s.doneToday, target = s.target, streak = s.currentStreak, wide = isWide(context);
    final height = MediaQuery.sizeOf(context).height;
    // Held sideways the ring gives way, so the button below it stays on the screen.
    final ring = (height - 328).clamp(82.0, wide ? 264.0 : height < 720 ? 162.0 : 208.0);
    final weak = s.weak.length, left = s.daysLeft, plan = s.plan;

    final head = Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(L.dayDate(context, s.now()), style: T.sub.bold.on(ice.ink2)),
          Semantics(header: true, child: Text(L.t(context, 'Bugün', 'Today'), style: T.large.on(ice.ink))),
        ]),
      ),
      Semantics(
        label: L.t(context, '$streak günlük seri', '$streak-day streak'),
        excludeSemantics: true,
        child: Glass(
          radius: BorderRadius.circular(22),
          padding: const EdgeInsets.fromLTRB(12, 10, 16, 10),
          child: Row(spacing: 5, children: [const Icon(CupertinoIcons.flame_fill, size: 20, color: Color(0xFFF07A13)), Text('$streak', style: T.headline.on(ice.ink))]),
        ),
      ),
    ]);

    return Panes(
      left: [
        head,
        Frost(
          radius: 22,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          child: _Week(today: s.today, progress: (d) {
            final row = s.days[d];
            if (row == null) return 0;
            return row.complete ? 1 : (row.words / (d == s.today ? target : s.goal)).clamp(0, .95).toDouble();
          }),
        ),
        Center(
          child: Semantics(
            label: L.t(context, 'Bugün $target kelimeden $done tanesi tamam', '$done of $target words done today'),
            excludeSemantics: true,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ice.dark ? const Color(0x990D1828) : const Color(0xC8FFFFFF),
                border: Border.all(color: ice.edge, width: .75),
                boxShadow: [BoxShadow(color: ice.shadow, blurRadius: 18, offset: const Offset(0, 8))],
              ),
              padding: const EdgeInsets.all(6),
              child: Ring(
                value: done / target,
                size: ring,
                stroke: ring * .11,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text('$done', style: T.large.on(ice.ink).copyWith(fontSize: ring * .3, height: 1.05, letterSpacing: -ring * .012)),
                    SizedBox(width: ring * .56, child: FittedBox(fit: BoxFit.scaleDown, child: Text(L.t(context, '$target kelimeden', 'of $target words'), style: T.sub.on(ice.ink2)))),
                  ]),
                ),
              ),
            ),
          ),
        ),
        PrimaryButton(
          s.doneForToday
              ? L.t(context, 'Bir Tur Daha', 'Another Round')
              : done == 0
                  ? L.t(context, 'Başla', 'Start')
                  : L.t(context, 'Devam Et', 'Continue'),
          onTap: () => openRound(context),
        ),
      ],
      right: [
        MascotTipCard(
          asset: s.doneForToday ? MascotFloat.trophy : MascotFloat.guide,
          title: s.doneForToday
              ? L.t(context, 'Harika gidiyorsun!', 'Crushing it today!')
              : L.t(context, '${s.unlockedAchievementCount} / ${s.achievements.length} Başarım', '${s.unlockedAchievementCount} / ${s.achievements.length} Achievements'),
          subtitle: s.doneForToday
              ? L.t(context, 'Günlük hedef tamam. Rozetlerine göz at!', 'Daily goal complete. Check out your badges!')
              : L.t(context, 'Çalıştıkça yeni rozetler ve animasyonlar açılır.', 'Keep studying to unlock new animated badges.'),
          onTap: () => push(context, const AchievementsPage()),
        ),
        Frost(
          child: Column(children: [
            ListRow(
              leading: const IconTile(CupertinoIcons.calendar, Color(0xFFE5484D)),
              title: s.exam.title,
              subtitle: s.examDate == null ? L.t(context, 'Sınav tarihini ekle', 'Add exam date') : L.longDate(context, s.examDate!),
              value: left == null ? null : left > 0 ? L.t(context, '$left gün', '$left d') : left == 0 ? L.t(context, 'Bugün', 'Today') : L.t(context, 'Geçti', 'Past'),
              chevron: left == null,
              onTap: () => openExam(context),
            ),
            if (plan.missed > 0 && left != null && left > 0)
              ListRow(
                leading: const IconTile(CupertinoIcons.info, Color(0xFF5B6B80)),
                title: plan.reviewOnly ? L.t(context, 'Son iki hafta tekrar zamanı', 'Final 2 weeks: review focus') : L.t(context, 'Temel kelimeler önce', 'Core words first'),
                subtitle: plan.reviewOnly
                    ? L.t(context, 'Yeni kelime yerine öğrendiklerini pekiştiriyoruz.', 'Focusing on strengthening words you already met.')
                    : L.t(context, 'Bu hedefle sınava kadar yaklaşık ${roughly(s.unseen - plan.missed)} yeni kelime.', 'About ${roughly(s.unseen - plan.missed)} new words before exam day.'),
                onTap: plan.reviewOnly ? null : () => openExam(context),
              ),
            if (s.missingDeck case final deck?)
              ListRow(
                leading: const IconTile(CupertinoIcons.star_fill, Ice.button),
                title: '${premiumDecks[deck]} seti',
                subtitle: L.t(context, 'Şimdilik ortak akademik kelimelerle çalışıyorsun.', 'Studying shared academic vocabulary for now.'),
                onTap: s.shop.available ? () => openPaywall(context) : null,
              ),
            ListRow(
              leading: const IconTile(CupertinoIcons.arrow_2_circlepath, Color(0xFFC96A00)),
              title: L.t(context, 'Zayıf kelimeler', 'Weak words'),
              subtitle: weak == 0 ? L.t(context, 'Şu an seni zorlayan kelime yok', 'No tricky words right now') : L.t(context, '$weak kelime seni zorluyor', '$weak words need extra practice'),
              onTap: () => openWords(context, WordFilter.weak),
            ),
            ListRow(
              leading: const IconTile(CupertinoIcons.square_pencil_fill, Color(0xFF4A5BC0)),
              title: L.t(context, 'Sınav soruları', 'Exam practice'),
              subtitle: s.practiceReady < Store.practiceSize
                  ? L.t(context, '${Store.practiceSize} kelime çalışınca açılır (${s.practiceReady} / ${Store.practiceSize})', 'Unlocks after ${Store.practiceSize} words (${s.practiceReady} / ${Store.practiceSize})')
                  : L.t(context, 'Boşluk doldurma ve yakın anlam, ${Store.practiceSize} soru', 'Gap-fill & synonyms, ${Store.practiceSize} questions'),
              onTap: s.practiceReady < Store.practiceSize ? null : () => openPractice(context),
            ),
            ListRow(
              leading: const IconTile(CupertinoIcons.rectangle_grid_2x2_fill, Color(0xFF2E7D6B)),
              title: L.t(context, 'Eşleştirme oyunu', 'Matching game'),
              subtitle: L.t(context, 'İngilizce ve Türkçe anlamları hızlıca eşleştir', 'Pair English words with meanings fast'),
              onTap: () => openMatch(context),
            ),
            ListRow(
              leading: const IconTile(CupertinoIcons.textformat, Ice.button),
              title: s.dailyWord.lemma,
              english: true,
              subtitle: '${L.t(context, 'Günün kelimesi', 'Word of the day')}: ${s.dailyWord.tr}',
              trailing: Icon(CupertinoIcons.speaker_2_fill, size: 21, color: ice.tint),
              onTap: () => s.speech.say(s.dailyWord.lemma),
              last: true,
            ),
          ]),
        ),
        if (wide) const StudyCard(),
      ],
    );
  }
}

class _Week extends StatelessWidget {
  const _Week({required this.today, required this.progress});
  final int today;
  final double Function(int day) progress;
  @override
  Widget build(BuildContext context) {
    final ice = Ice.of(context), monday = today - weekdayOf(today);
    final shorts = L.shortDays(context), initials = L.dayInitials(context);
    return Row(children: [
      for (var i = 0; i < 7; i++)
        Expanded(
          child: Semantics(
            label: '${shorts[i]}, ${progress(monday + i) >= 1 ? L.t(context, 'tamam', 'done') : monday + i > today ? L.t(context, 'gelecek', 'upcoming') : L.t(context, 'eksik', 'incomplete')}',
            excludeSemantics: true,
            child: Column(spacing: 6, children: [
              Text(initials[i], textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.4), style: T.note.bold.on(monday + i == today ? ice.tint : ice.ink2)),
              Ring(value: progress(monday + i), size: 32, stroke: 5),
            ]),
          ),
        ),
    ]);
  }
}
