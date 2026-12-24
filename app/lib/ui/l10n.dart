import 'package:flutter/widgets.dart';

import '../data/words.dart';
import '../logic/questions.dart';
import '../screens/open.dart';
import '../services/services.dart';
import 'parts.dart';

enum AppLang {
  tr('tr', 'Türkçe'),
  en('en', 'English');

  const AppLang(this.code, this.label);
  final String code, label;

  static AppLang byCode(String? code) => code == 'en' ? en : tr;
}

/// Lightweight reactive localization helper backed by `Scope.of(context).lang`.
abstract final class L {
  static bool en(BuildContext c) => Scope.of(c).lang == AppLang.en;
  static bool enRead(BuildContext c) => Scope.read(c).lang == AppLang.en;

  static String t(BuildContext c, String trText, String enText) => en(c) ? enText : trText;
  static String read(BuildContext c, String trText, String enText) => enRead(c) ? enText : trText;

  static String error(BuildContext c, AppError e) => read(c, e.message, e.english ?? e.message);

  static String prompt(BuildContext c, Question q) => switch (q.ask) {
        Ask.meaning => t(c, '${q.word.lemma} ne demek?', 'What does ${q.word.lemma} mean?'),
        Ask.synonym => t(c, '${q.word.lemma} ile yakın anlamlı olan hangisi?', 'Which one is close in meaning to ${q.word.lemma}?'),
        Ask.gap => t(c, 'Boşluğa hangisi gelir?', 'Which one fills the gap?'),
      };

  static const _monthsTr = ['Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran', 'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık'];
  static const _monthsEn = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  static const _daysTr = ['Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar'];
  static const _daysEn = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
  static const shortDaysTr = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
  static const shortDaysEn = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const dayInitialsTr = ['P', 'S', 'Ç', 'P', 'C', 'C', 'P'];
  static const dayInitialsEn = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  static List<String> shortDays(BuildContext c) => en(c) ? shortDaysEn : shortDaysTr;
  static List<String> dayInitials(BuildContext c) => en(c) ? dayInitialsEn : dayInitialsTr;

  static String longDate(BuildContext c, DateTime d) => en(c) ? '${_monthsEn[d.month - 1]} ${d.day}, ${d.year}' : '${d.day} ${_monthsTr[d.month - 1]} ${d.year}';

  static String dayDate(BuildContext c, DateTime d) => en(c) ? '${_daysEn[d.weekday - 1]}, ${_monthsEn[d.month - 1]} ${d.day}' : '${d.day} ${_monthsTr[d.month - 1]} ${_daysTr[d.weekday - 1]}';

  static String examSubtitle(BuildContext c, Exam e) => en(c)
      ? switch (e) {
          Exam.yds => 'General academic & connectors',
          Exam.yokdilSaglik => 'Medicine & health sciences',
          Exam.yokdilFen => 'Science & engineering',
          Exam.yokdilSosyal => 'Social sciences',
          Exam.etep => 'OSYM four-skills exam',
          Exam.toefl => '2026 iBT format',
          Exam.pte => 'Academic English',
          Exam.ielts => 'Study abroad & academic',
        }
      : e.subtitle;

  static String filterLabel(BuildContext c, WordFilter f) => en(c)
      ? switch (f) {
          WordFilter.all => 'All',
          WordFilter.past => 'Past exams',
          WordFilter.weak => 'Weak',
          WordFilter.favourites => 'Favourites',
          WordFilter.growing => 'Learning',
          WordFilter.lasting => 'Mastered',
          WordFilter.fresh => 'New',
        }
      : f.label;

  static String rankTitle(BuildContext c, int level) {
    final idx = (level <= 1)
        ? 0
        : (level <= 3)
            ? 1
            : (level <= 6)
                ? 2
                : (level <= 10)
                    ? 3
                    : 4;
    const trRanks = ['Çırak', 'Kâşif', 'Bilgin', 'Akademisyen', 'Üstat'];
    const enRanks = ['Apprentice', 'Explorer', 'Scholar', 'Academic', 'Master'];
    return en(c) ? enRanks[idx] : trRanks[idx];
  }
}
