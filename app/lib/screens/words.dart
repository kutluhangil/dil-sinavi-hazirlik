import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons, CupertinoSearchTextField;
import 'package:flutter/widgets.dart';

import '../data/words.dart';
import '../logic/rules.dart';
import '../logic/store.dart';
import '../services/services.dart';
import '../ui/l10n.dart';
import '../ui/parts.dart';
import '../ui/theme.dart';
import 'account.dart';
import 'exam.dart';
import 'lists.dart';
import 'open.dart';
import 'round.dart';

class WordsPage extends StatefulWidget {
  const WordsPage({super.key, required this.filter});
  final WordFilter filter;
  @override
  State<WordsPage> createState() => _WordsPageState();
}

class _WordsPageState extends State<WordsPage> {
  late WordFilter _filter = widget.filter;
  String _query = '';

  List<Word> _find(Store s) {
    final weak = _filter == WordFilter.weak ? s.weak : const <int, int>{}, q = _fold(_query.trim());
    bool fits(int id) => switch (_filter) {
          WordFilter.all => true,
          WordFilter.weak => weak.containsKey(id),
          WordFilter.favourites => s.favourites.contains(id),
          WordFilter.past => s.book.pastUse(s.book.words[id]!) != null,
          WordFilter.fresh => !s.cards.containsKey(id),
          WordFilter.lasting => s.cards[id]?.lasting ?? false,
          WordFilter.growing => s.cards[id]?.lasting == false,
        };
    final list = [
      for (final id in _filter == WordFilter.weak || _filter == WordFilter.favourites ? s.book.words.keys : s.order)
        if (fits(id) && (q.isEmpty || _fold(s.book.words[id]!.lemma).contains(q) || _fold(s.book.words[id]!.tr).contains(q))) s.book.words[id]!
    ];
    if (_filter == WordFilter.weak) {
      list.sort((a, b) => weak[b.id]!.compareTo(weak[a.id]!));
    } else if (_filter == WordFilter.past) {
      int used(Word w) => s.book.pastUse(w)!.count;
      list.sort((a, b) => used(b).compareTo(used(a)));
    } else if (_filter != WordFilter.fresh) {
      list.sort((a, b) => a.lemma.compareTo(b.lemma));
    }
    return list;
  }

  static String _fold(String s) => s.replaceAll('İ', 'i').replaceAll('I', 'ı').toLowerCase().replaceAll('ı', 'i');

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context), ice = Ice.of(context), safe = MediaQuery.paddingOf(context), words = _find(s);
    final locked = _filter == WordFilter.weak && !s.unlimited;
    return ColoredBox(
      color: ice.bg,
      child: Stack(children: [
        const Positioned.fill(child: IceBackground()),
        Sides(child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(children: [
              Expanded(
                child: CustomScrollView(slivers: [
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(20, safe.top + 10, 20, 14),
                    sliver: SliverToBoxAdapter(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 14, children: [
                        Align(alignment: Alignment.centerLeft, child: RoundGlass(icon: CupertinoIcons.chevron_back, label: L.t(context, 'Geri', 'Back'), onTap: () => Navigator.of(context).maybePop())),
                        Semantics(header: true, child: Text(L.t(context, 'Kelimelerim', 'My Words'), style: T.large.on(ice.ink))),
                        CupertinoSearchTextField(
                          placeholder: L.t(context, 'İngilizce veya Türkçe ara', 'Search English or Turkish'),
                          style: T.body.on(ice.ink),
                          placeholderStyle: T.body.on(ice.ink2),
                          itemColor: ice.ink2,
                          backgroundColor: ice.fill,
                          borderRadius: BorderRadius.circular(22),
                          padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
                          autocorrect: false,
                          onChanged: (q) => setState(() => _query = q),
                        ),
                        SizedBox(
                          height: MediaQuery.textScalerOf(context).scale(15) + 29,
                          child: ListView(scrollDirection: Axis.horizontal, clipBehavior: Clip.none, children: [
                            for (final f in WordFilter.values)
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: Tap(
                                  onTap: () => setState(() => _filter = f),
                                  selected: f == _filter,
                                  radius: 22,
                                  child: Container(
                                    alignment: Alignment.center,
                                    padding: const EdgeInsets.symmetric(horizontal: 16),
                                    decoration: BoxDecoration(color: f == _filter ? Ice.button : ice.fill, borderRadius: BorderRadius.circular(22)),
                                    child: Text(L.filterLabel(context, f), style: T.sub.bold.on(f == _filter ? const Color(0xFFFFFFFF) : ice.ink)),
                                  ),
                                ),
                              ),
                          ]),
                        ),
                        Text(words.isEmpty ? _empty() : L.t(context, '${thousands(words.length)} kelime', '${thousands(words.length)} words'), style: T.sub.on(ice.ink2)),
                      ]),
                    ),
                  ),
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(20, 0, 20, safe.bottom + 24),
                    sliver: DecoratedSliver(
                      decoration: BoxDecoration(color: Frost.surface(context), borderRadius: BorderRadius.circular(26), border: words.isEmpty ? null : Border.all(color: ice.edge, width: .75)),
                      sliver: SliverList.builder(
                        itemCount: words.length,
                        itemBuilder: (c, i) => ListRow(
                          title: words[i].lemma,
                          english: true,
                          titleBold: true,
                          subtitle: words[i].tr,
                          last: i == words.length - 1,
                          trailing: s.favourites.contains(words[i].id) ? Icon(CupertinoIcons.star_fill, size: 17, color: const Color(0xFFB7791F), semanticLabel: L.t(context, 'favori', 'favourite')) : null,
                          onTap: () => openWord(c, words[i].id),
                        ),
                      ),
                    ),
                  ),
                ]),
              ),
              if (_filter == WordFilter.weak && words.isNotEmpty && _query.isEmpty)
                Padding(
                  padding: EdgeInsets.fromLTRB(20, 0, 20, safe.bottom + 16),
                  child: PrimaryButton(locked ? L.t(context, 'Premium ile Çalış', 'Study with Premium') : L.t(context, 'Bunları Çalış', 'Study These'), onTap: () => locked ? openPaywall(context) : openRound(context, only: [for (final w in words.take(20)) w.id])),
                ),
            ]),
          ),
        )),
      ]),
    );
  }

  String _empty() => _query.isNotEmpty
      ? L.t(context, 'Sonuç yok. Yazımı veya filtreyi değiştir.', 'No results. Change the spelling or the filter.')
      : switch (_filter) {
          WordFilter.weak => L.t(context, 'Şu an seni zorlayan kelime yok. Bir kelimeyi üç kez bilemezsen buraya gelir.', 'No word is hard for you right now. A word you miss three times comes here.'),
          WordFilter.favourites => L.t(context, 'Favorin yok. Kartı yukarı kaydırarak ekleyebilirsin.', 'No favourites. Swipe a card up to add one.'),
          WordFilter.lasting => L.t(context, 'Henüz kalıcı kelime yok. Üç haftadan uzun hatırladığın kelimeler buraya gelir.', 'No mastered words yet. Words you remember for over three weeks come here.'),
          WordFilter.growing => L.t(context, 'Pekişen kelime yok. Bir tur çalışınca burası dolar.', 'No words in progress. Study one round to fill this list.'),
          _ => L.t(context, 'Burada kelime yok.', 'No words here.'),
        };
}

class WordPage extends StatefulWidget {
  const WordPage(this.id, {super.key});
  final int id;
  @override
  State<WordPage> createState() => _WordPageState();
}

class _WordPageState extends State<WordPage> {
  bool _aiBusy = false;

  Future<void> _explain(BuildContext context, Store s, Word w) async {
    if (!s.cloud.signedIn) {
      await push(context, const SignInPage());
      if (!context.mounted || !s.cloud.signedIn) return;
    }
    if (!s.aiConsent) {
      final ok = await sheet<bool>(
        context,
        title: L.t(context, 'Yapay zekâ açıklaması', 'AI explanation'),
        child: (c) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 10, children: [
          Text(
              L.read(
                context,
                'Sunucuya yalnızca seçtiğin kelimenin numarası gönderilir; serbest metin veya kişisel veri iletilmez. '
                    'Maliyet ve içerik güvenliği için günlük kullanım sınırı uygulanır. İstediğin zaman Ayarlar\'dan kapatabilirsin.',
                'Only the number of the word you chose is sent to the server; no free text or personal data. '
                    'A daily limit keeps the cost and the content safe. You can turn this off in Settings anytime.',
              ),
              style: T.body.on(Ice.of(c).ink2)),
          const SizedBox(height: 6),
          PrimaryButton(L.read(context, 'Onayla ve Açıkla', 'Allow and Explain'), onTap: () => Navigator.of(c).pop(true)),
          LinkButton(L.read(context, 'Vazgeç', 'Cancel'), onTap: () => Navigator.of(c).pop(false)),
        ]),
      );
      if (!(ok ?? false) || !context.mounted) return;
      s.setAiConsent(true);
    }
    setState(() => _aiBusy = true);
    String? error;
    try {
      await s.explainWord(w.id);
    } on AppError catch (e) {
      if (context.mounted) error = L.error(context, e);
    }
    if (!mounted) return;
    setState(() => _aiBusy = false);
    if (error != null && context.mounted) await note(context, error);
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.id, s = Scope.of(context), w = s.book.words[id]!, card = s.cards[id], fav = s.favourites.contains(id), ice = Ice.of(context);
    final days = card == null ? null : dayOf(card.due) - s.today;
    final listCount = s.customLists.where((l) => l.wordIds.contains(id)).length;
    final aiNote = s.cachedAiNote(id);
    return SubPage(title: w.lemma, children: [
      Row(spacing: 16, children: [
        SayButton(() => s.speech.say(w.lemma)),
        Expanded(child: Text('${w.pos}\n${w.ipa}', style: T.body.on(ice.ink2))),
        RoundGlass(icon: fav ? CupertinoIcons.star_fill : CupertinoIcons.star, label: fav ? L.t(context, 'Favorilerden çıkar', 'Remove from favourites') : L.t(context, 'Favorilere ekle', 'Add to favourites'), onTap: () => s.toggleFavourite(id)),
      ]),
      Frost(padding: const EdgeInsets.all(20), child: WordBack(w, showLemma: false)),
      if (s.book.pastUse(w) case final p?)
        Frost(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 8, children: [
            CardTitle(CupertinoIcons.checkmark_seal_fill, L.t(context, 'Çıkmış kelime', 'Past exam word')),
            if (p.answers.isNotEmpty) Text(L.t(context, 'Doğru cevap olduğu kelime soruları: YDS ${p.answers.join(', ')}', 'Right answer in the vocabulary questions of YDS ${p.answers.join(', ')}'), style: T.sub.on(ice.ink)),
            if (p.count > 0) Text(L.t(context, 'Geçtiği sınav: ${p.count} / $pastExams (YDS ve YDT, 2018–2026)', 'Exams it appeared in: ${p.count} / $pastExams (YDS and YDT, 2018–2026)'), style: T.sub.on(ice.ink)),
          ]),
        ),
      if (aiNote != null)
        Frost(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 8, children: [
            CardTitle(CupertinoIcons.sparkles, L.t(context, 'Sınav ipucu', 'Exam tip')),
            Text(aiNote, style: T.sub.on(ice.ink)),
          ]),
        ),
      Frost(
        child: Column(children: [
          ListRow(title: L.t(context, 'Örneği dinle', 'Hear the example'), leading: const IconTile(CupertinoIcons.speaker_2_fill, Ice.button), chevron: false, onTap: () => s.speech.say(w.en)),
          ListRow(
            title: L.t(context, 'Listeye ekle', 'Add to a list'),
            leading: const IconTile(CupertinoIcons.folder_fill, Color(0xFF2E7D6B)),
            value: listCount == 0 ? null : L.t(context, '$listCount liste', '$listCount lists'),
            onTap: () => pickListsSheet(context, id),
          ),
          ListRow(
            last: !s.cloud.available,
            title: L.t(context, 'Sonraki tekrar', 'Next review'),
            leading: const IconTile(CupertinoIcons.arrow_2_circlepath, Color(0xFFC96A00)),
            value: days == null ? L.t(context, 'Yeni kelime', 'New word') : days <= 0 ? L.t(context, 'Bugün', 'Today') : days == 1 ? L.t(context, 'Yarın', 'Tomorrow') : L.t(context, '$days gün sonra', 'In $days days'),
          ),
          if (s.cloud.hasAi)
            ListRow(
              title: L.t(context, 'Yapay zekâ açıklaması', 'AI explanation'),
              subtitle: _aiBusy ? L.t(context, 'Hazırlanıyor…', 'Preparing…') : aiNote != null ? L.t(context, 'Yukarıda gösteriliyor', 'Shown above') : L.t(context, 'Bağlam ve yakın anlam farkı', 'Context and close meanings'),
              leading: const IconTile(CupertinoIcons.sparkles, Color(0xFF6B4FC6)),
              onTap: _aiBusy || aiNote != null ? null : () => _explain(context, s, w),
            ),
          if (s.cloud.available) ListRow(title: L.t(context, 'Hata bildir', 'Report a mistake'), leading: const IconTile(CupertinoIcons.flag_fill, Color(0xFF5B6B80)), last: true, onTap: () => _report(context, s, w)),
        ]),
      ),
    ]);
  }

  Future<void> _report(BuildContext context, Store s, Word w) async {
    final reasons = {
      'meaning': L.read(context, 'Anlam yanlış', 'Wrong meaning'),
      'sentence': L.read(context, 'Örnek cümle hatalı', 'Mistake in the example'),
      'pronunciation': L.read(context, 'Telaffuz yanlış', 'Wrong pronunciation'),
      'other': L.read(context, 'Başka bir sorun', 'Something else'),
    };
    final reason = await sheet<String>(
      context,
      title: L.read(context, 'Sorun ne?', 'What is wrong?'),
      child: (c) => ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: ColoredBox(
          color: Ice.of(c).fill,
          child: Column(children: [for (final e in reasons.entries) ListRow(title: e.value, last: e.key == 'other', chevron: false, onTap: () => Navigator.of(c).pop(e.key))]),
        ),
      ),
    );
    if (reason == null || !context.mounted) return;
    String? message;
    try {
      if (s.cloud.userId == null) throw const AppError('Hata bildirmek için giriş yap. Böylece aynı bildirimi iki kez almayız.', 'Sign in to report a mistake, so we do not get the same report twice.');
      await s.cloud.reportWord(w.id, reason);
      if (context.mounted) message = L.read(context, 'Teşekkürler. İnceleyip düzelteceğiz.', 'Thank you. We will check and correct it.');
    } on AppError catch (e) {
      if (context.mounted) message = L.error(context, e);
    }
    if (context.mounted && message != null) await note(context, message);
  }
}

/// A short message with a single button.
Future<void> note(BuildContext context, String message, {String? title}) => sheet<void>(
      context,
      title: title ?? L.read(context, 'Bilgi', 'Note'),
      child: (c) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 18, children: [Text(message, style: T.body.on(Ice.of(c).ink2)), PrimaryButton(L.read(context, 'Tamam', 'OK'), onTap: () => Navigator.of(c).pop())]),
    );
