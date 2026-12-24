import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../logic/rules.dart';

class Word {
  const Word(this.id, this.lemma, this.pos, this.ipa, this.tr, this.en, this.enTr, this.synonyms, this.antonyms);

  factory Word.fromList(List<dynamic> l) => Word(l[0] as int, l[1] as String, l[2] as String, l[3] as String, l[4] as String,
      l[5] as String, l[6] as String, (l[7] as List).cast<String>(), (l[8] as List).cast<String>());

  final int id;
  final String lemma, pos, ipa, tr, en, enTr;
  final List<String> synonyms, antonyms;

  List<dynamic> toList() => [id, lemma, pos, ipa, tr, en, enTr, synonyms, antonyms];
}

/// Where a word turned up in real exams: in how many of the [pastExams], and the YDS sessions
/// ("2021/1") where it was the right answer of a vocabulary question. See content/README.md.
typedef PastUse = ({int count, List<String> answers});

/// YDS and YDT papers from 2018 to 2026 that were counted.
const pastExams = 28;

enum Exam {
  yds('yds', 'YDS', 'Genel akademik ve bağlaçlar', ['cikmis', 'yds', 'akademik']),
  yokdilSaglik('yokdil_saglik', 'YÖKDİL Sağlık', 'Tıp, hemşirelik', ['saglik', 'akademik', 'cikmis']),
  yokdilFen('yokdil_fen', 'YÖKDİL Fen', 'Fen, mühendislik', ['fen', 'akademik', 'cikmis']),
  yokdilSosyal('yokdil_sosyal', 'YÖKDİL Sosyal', 'Sosyal bilimler', ['sosyal', 'akademik', 'cikmis']),
  etep('etep', 'e-TEP', 'ÖSYM, dört beceri', ['cikmis', 'yds', 'akademik']),
  toefl('toefl', 'TOEFL iBT', '2026 formatı', ['uluslararasi', 'akademik']),
  pte('pte', 'PTE Academic', 'Akademik İngilizce', ['uluslararasi', 'akademik']),
  ielts('ielts', 'IELTS Academic', 'Yurt dışı başvuru', ['uluslararasi', 'akademik']);

  const Exam(this.id, this.title, this.subtitle, this.decks);
  final String id, title, subtitle;
  final List<String> decks;

  static Exam byId(String? id) => values.firstWhere((e) => e.id == id, orElse: () => yds);
}

const premiumDecks = {'fen': 'Fen bilimleri', 'sosyal': 'Sosyal bilimler'};

/// All words this phone holds: the bundled free decks plus downloaded premium decks.
class WordBook {
  WordBook(this.words, this.decks, [this._past = const {}]);

  final Map<int, Word> words;
  final Map<String, List<int>> decks;
  final Map<String, PastUse> _past;

  /// By spelling, so words of downloaded decks have it too.
  PastUse? pastUse(Word w) => _past[w.lemma];

  static WordBook parse(String json) {
    final m = jsonDecode(json) as Map<String, dynamic>;
    return WordBook(
      {for (final l in m['words'] as List) (l as List)[0] as int: Word.fromList(l)},
      {for (final e in (m['decks'] as Map<String, dynamic>).entries) e.key: (e.value as List).cast<int>()},
      {for (final MapEntry(:key, value: List<dynamic> v) in (m['past'] as Map<String, dynamic>).entries) key: (count: v[0] as int, answers: v.sublist(1).cast<String>())},
    );
  }

  static Future<WordBook> load() async => compute(parse, await rootBundle.loadString('assets/words.json', cache: false));

  /// Study order for an exam: field words and general words take turns.
  /// Exams with public papers start with the words that turned up in them; the rest follows.
  List<int> orderFor(Exam exam) {
    final mixed = interleave([for (final d in exam.decks) decks[d] ?? const []]);
    if (exam.decks.first != 'cikmis') return mixed;
    final real = {...?decks['cikmis']};
    return [...mixed.where(real.contains), ...mixed.where((id) => !real.contains(id))];
  }

  void addDeck(String deck, List<Word> list) {
    decks[deck] = [for (final w in list) w.id];
    for (final w in list) {
      words[w.id] = w;
    }
  }

  void removeDeck(String deck) => decks.remove(deck);
}
