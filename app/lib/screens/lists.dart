import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons, CupertinoTextField;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../data/db.dart';
import '../ui/l10n.dart';
import '../ui/parts.dart';
import '../ui/theme.dart';
import 'exam.dart';
import 'open.dart';

/// User-created word lists, stored on device and included in local backups.
class ListsPage extends StatelessWidget {
  const ListsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context), ice = Ice.of(context), lists = s.customLists;
    return SubPage(
      title: L.t(context, 'Listelerim', 'My Lists'),
      footer: PrimaryButton(L.t(context, 'Yeni Liste', 'New List'), onTap: () => createListSheet(context)),
      children: [
        if (lists.isEmpty)
          Frost(
            padding: const EdgeInsets.all(20),
            child: Text(L.t(context, 'Kendi kelime listelerini oluştur. Herhangi bir kelimenin sayfasından listene ekleyip kartla veya eşleştirme oyunuyla çalışabilirsin.', 'Create your own word lists. Add words from any word page and study them with cards or the matching game.'), style: T.body.on(ice.ink2)),
          )
        else
          Frost(
            child: Column(children: [
              for (final l in lists)
                ListRow(
                  leading: const IconTile(CupertinoIcons.folder_fill, Ice.button),
                  title: l.name,
                  subtitle: l.wordIds.isEmpty ? L.t(context, 'Boş liste', 'Empty list') : L.t(context, '${thousands(l.wordIds.length)} kelime', '${thousands(l.wordIds.length)} words'),
                  last: l == lists.last,
                  onTap: () => push(context, ListDetailPage(l.id)),
                ),
            ]),
          ),
      ],
    );
  }
}

class ListDetailPage extends StatelessWidget {
  const ListDetailPage(this.listId, {super.key});
  final int listId;

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context), ice = Ice.of(context);
    final list = s.customLists.where((l) => l.id == listId).firstOrNull;
    if (list == null) {
      return SubPage(title: L.t(context, 'Liste', 'List'), children: [Text(L.t(context, 'Liste bulunamadı.', 'List not found.'), style: T.body.on(ice.ink2))]);
    }
    final words = [for (final id in list.wordIds) if (s.book.words.containsKey(id)) s.book.words[id]!];
    return SubPage(
      title: list.name,
      footer: words.isEmpty
          ? null
          : Column(mainAxisSize: MainAxisSize.min, children: [
              PrimaryButton(L.t(context, 'Kartlarla Çalış', 'Study with Cards'), onTap: () => openRound(context, only: [for (final w in words) w.id])),
              if (words.length >= 2) LinkButton(L.t(context, 'Eşleştirme oyunu', 'Matching game'), onTap: () => openMatch(context, only: [for (final w in words) w.id], title: list.name)),
            ]),
      children: [
        Frost(
          child: Column(children: [
            ListRow(title: L.t(context, 'Adını değiştir', 'Rename'), leading: const IconTile(CupertinoIcons.pencil, Color(0xFF4A5BC0)), onTap: () => _rename(context, list)),
            ListRow(title: 'Listeyi sil', leading: const IconTile(CupertinoIcons.trash_fill, Ice.danger), last: true, onTap: () => _delete(context, list)),
          ]),
        ),
        if (words.isEmpty)
          Frost(
            padding: const EdgeInsets.all(20),
            child: Text(L.t(context, 'Bu listede henüz kelime yok. Kelimelerim bölümünden bir kelime açıp Listeye ekle\'ye dokun.', 'No words here yet. Open a word in My words and tap Add to list.'), style: T.body.on(ice.ink2)),
          )
        else
          Frost(
            child: Column(children: [
              for (final w in words)
                ListRow(
                  title: w.lemma,
                  english: true,
                  titleBold: true,
                  subtitle: w.tr,
                  last: w == words.last,
                  trailing: Tap(
                    onTap: () => s.toggleListWord(list.id, w.id, on: false),
                    label: L.t(context, '${w.lemma} kelimesini listeden çıkar', 'Remove ${w.lemma} from the list'),
                    radius: 18,
                    child: SizedBox.square(dimension: 44, child: Icon(CupertinoIcons.minus_circle, size: 20, color: ice.ink2)),
                  ),
                  onTap: () => openWord(context, w.id),
                ),
            ]),
          ),
      ],
    );
  }

  Future<void> _rename(BuildContext context, WordListRow list) async {
    final name = await _nameSheet(context, title: L.read(context, 'Liste adını değiştir', 'Rename list'), initial: list.name, cta: L.read(context, 'Kaydet', 'Save'));
    if (name != null && context.mounted) Scope.read(context).renameList(list.id, name);
  }

  Future<void> _delete(BuildContext context, WordListRow list) async {
    final ok = await sheet<bool>(
      context,
      title: L.read(context, 'Liste silinsin mi?', 'Delete this list?'),
      child: (c) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 6, children: [
        Text(L.read(context, '${list.name} silinir. Kelime ilerlemen ve tekrarların etkilenmez.', '${list.name} will be deleted. Your word progress and reviews stay as they are.'), style: T.body.on(Ice.of(c).ink2)),
        const SizedBox(height: 8),
        PrimaryButton(L.read(context, 'Vazgeç', 'Cancel'), onTap: () => Navigator.of(c).pop(false)),
        LinkButton('Listeyi sil', danger: true, onTap: () => Navigator.of(c).pop(true)),
      ]),
    );
    if ((ok ?? false) && context.mounted) {
      Scope.read(context).deleteList(list.id);
      Navigator.of(context).pop();
    }
  }
}

Future<int?> createListSheet(BuildContext context) async {
  final name = await _nameSheet(context, title: L.read(context, 'Yeni liste', 'New list'), initial: '', cta: L.read(context, 'Oluştur', 'Create'));
  if (name == null || !context.mounted) return null;
  return Scope.read(context).createList(name);
}

Future<String?> _nameSheet(BuildContext context, {required String title, required String initial, required String cta}) => sheet<String>(
      context,
      title: title,
      child: (c) => _NameForm(initial: initial, cta: cta),
    );

class _NameForm extends StatefulWidget {
  const _NameForm({required this.initial, required this.cta});
  final String initial, cta;
  @override
  State<_NameForm> createState() => _NameFormState();
}

class _NameFormState extends State<_NameForm> {
  late final _c = TextEditingController(text: widget.initial);
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _c.text.trim();
    if (text.isEmpty) return;
    Navigator.of(context).pop(text);
  }

  @override
  Widget build(BuildContext context) {
    final ice = Ice.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 14, children: [
      CupertinoTextField(
        controller: _c,
        placeholder: L.t(context, 'Örn. Sınav haftası', 'E.g. Exam week'),
        autofocus: true,
        style: T.body.on(ice.ink),
        placeholderStyle: T.body.on(ice.ink2),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(color: Frost.surface(context), borderRadius: BorderRadius.circular(26), border: Border.all(color: ice.edge)),
        textCapitalization: TextCapitalization.sentences,
        textInputAction: TextInputAction.done,
        inputFormatters: [LengthLimitingTextInputFormatter(40)],
        onSubmitted: (_) => _submit(),
      ),
      PrimaryButton(widget.cta, onTap: _submit),
    ]);
  }
}

/// Sheet for adding/removing [wordId] across the user's custom lists.
Future<void> pickListsSheet(BuildContext context, int wordId) => sheet<void>(
      context,
      title: 'Listeler',
      child: (c) {
        final s = Scope.of(c), ice = Ice.of(c), lists = s.customLists;
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 14, children: [
          if (lists.isEmpty)
            Text(L.t(context, 'Henüz listen yok. Aşağıdan yeni bir liste oluşturabilirsin.', 'No lists yet. Create one below.'), style: T.sub.on(ice.ink2))
          else
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: ColoredBox(
                color: ice.fill,
                child: Column(children: [
                  for (final l in lists)
                    ListRow(
                      title: l.name,
                      subtitle: L.t(context, '${l.wordIds.length} kelime', '${l.wordIds.length} words'),
                      selected: l.wordIds.contains(wordId),
                      chevron: false,
                      last: l == lists.last,
                      trailing: Icon(l.wordIds.contains(wordId) ? CupertinoIcons.checkmark_circle_fill : CupertinoIcons.circle, size: 24, color: l.wordIds.contains(wordId) ? ice.tint : ice.ink3),
                      onTap: () => s.toggleListWord(l.id, wordId),
                    ),
                ]),
              ),
            ),
          PrimaryButton(L.t(context, 'Yeni Liste Oluştur', 'Create New List'), onTap: () async {
            final id = await createListSheet(c);
            if (id != null && c.mounted) Scope.read(c).toggleListWord(id, wordId, on: true);
          }),
        ]);
      },
    );
