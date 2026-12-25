import 'dart:convert';
import 'dart:io' show gzip;
import 'dart:math';
import 'dart:typed_data';

import 'db.dart';

typedef CloudList = ({String name, DateTime createdAt, List<int> words});

/// The copy was written by a later version of the app than this one.
class NewerCopy implements Exception {}

/// The progress as the account keeps it: one compressed text for each user, so a sync costs one read and at most one write.
/// Name, note, photos and the answers themselves stay on the phone.
class CloudCopy {
  const CloudCopy({this.cards = const {}, this.favourites = const {}, this.days = const {}, this.lists = const [], this.listsAt = 0, this.settings = const {}});

  final Map<int, CardRow> cards;
  final Set<int> favourites;
  final Map<int, DayRow> days;
  final List<CloudList> lists;

  /// When the lists last changed, in milliseconds. They have no history of their own, so the newer set wins.
  final int listsAt;
  final Map<String, String> settings;

  static const _plan = ['exam', 'exam_date', 'goal'];
  static const _counters = ['rounds', 'finished_rounds', 'matches_done'];
  static const _sets = ['unlocked_achievements', 'later'];
  static const settingKeys = [..._plan, ..._counters, ..._sets, 'perfect'];

  factory CloudCopy.of(Db db) {
    final kv = db.settings(), lists = db.lists();
    return CloudCopy(
      cards: db.cards(),
      favourites: db.favourites(),
      days: db.days(),
      lists: [for (final l in lists) (name: l.name, createdAt: l.createdAt, words: l.wordIds)],
      listsAt: int.tryParse(kv[Db.listsAt] ?? '') ?? (lists.isEmpty ? 0 : 1),
      settings: {for (final k in settingKeys) k: ?kv[k]},
    );
  }

  /// Puts [local] on top of what the account has. [favourites] holds the hearts changed since the last sync.
  /// On the [first] sync of an account on this phone, what is missing here comes from the account.
  CloudCopy merge(CloudCopy local, {required Map<int, bool> favourites, bool first = false, bool? joinLists}) {
    final both = (joinLists ?? first) && listsAt > 0 && local.listsAt > 0;
    return CloudCopy(
      cards: {
        ...cards,
        for (final c in local.cards.values)
          if (!(cards[c.wordId]?.updatedAt.isAfter(c.updatedAt) ?? false)) c.wordId: c
      },
      favourites: {
        for (final id in this.favourites) if (favourites[id] ?? true) id,
        for (final e in favourites.entries) if (e.value) e.key,
      },
      days: {
        ...days,
        for (final MapEntry(key: day, value: d) in local.days.entries)
          day: switch (days[day]) {
            null => d,
            final o => DayRow(max(o.words, d.words), max(o.xp, d.xp), o.complete || d.complete),
          }
      },
      lists: both ? _joined(lists, local.lists) : (local.listsAt >= listsAt ? local.lists : lists),
      listsAt: both ? max(listsAt, local.listsAt) + 1 : max(listsAt, local.listsAt),
      settings: _settings(local.settings, first),
    );
  }

  static List<CloudList> _joined(List<CloudList> a, List<CloudList> b) {
    final out = {for (final l in a) l.name: l};
    for (final l in b) {
      final o = out[l.name];
      out[l.name] = o == null ? l : (name: l.name, createdAt: o.createdAt, words: ({...o.words, ...l.words}.toList()..sort()));
    }
    return out.values.toList();
  }

  Map<String, String> _settings(Map<String, String> local, bool first) {
    int count(Map<String, String> m, String k) => int.tryParse(m[k] ?? '') ?? 0;
    final plan = first && !_plan.any(local.containsKey) ? settings : local;
    return {
      for (final k in _plan) k: ?plan[k],
      for (final k in _counters)
        if (max(count(settings, k), count(local, k)) case final n when n > 0) k: '$n',
      for (final k in _sets)
        if ({...jsonDecode(settings[k] ?? '[]') as List, ...jsonDecode(local[k] ?? '[]') as List} case final all when all.isNotEmpty) k: jsonEncode(all.toList()),
      if (settings['perfect'] == '1' || local['perfect'] == '1') 'perfect': '1',
    };
  }

  /// Writes what differs from the phone. Anything the user did while the sync was running stays.
  void applyTo(Db db, {required bool first}) => db.transaction(() {
        final now = CloudCopy.of(db), next = merge(now, favourites: db.dirtyFavourites(), first: first, joinLists: false);
        for (final c in next.cards.values) {
          if (!identical(c, now.cards[c.wordId])) db.putCard(c);
        }
        for (final id in next.favourites.difference(now.favourites)) {
          db.setFavourite(id, true, dirty: false);
        }
        for (final id in now.favourites.difference(next.favourites)) {
          db.setFavourite(id, false, dirty: false);
        }
        next.days.forEach((day, d) {
          if (now.days[day] != d) db.putDay(day, d);
        });
        if (next.listsAt != now.listsAt) db.replaceLists(next.lists, next.listsAt);
        for (final k in settingKeys) {
          if (next.settings[k] case final v? when v != now.settings[k]) db.set(k, v);
        }
      });

  // ---------- Text ----------
  static const version = 1;

  Uint8List write() => Uint8List.fromList(gzip.encode(utf8.encode(jsonEncode({
        'v': version,
        'cards': [
          for (final id in cards.keys.toList()..sort())
            if (cards[id] case final c?) [id, _ms(c.due), c.stability, c.difficulty, c.state, c.reps, c.lapses, _ms(c.lastReview), _ms(c.updatedAt)]
        ],
        'favs': favourites.toList()..sort(),
        'days': [
          for (final day in days.keys.toList()..sort())
            if (days[day] case final d?) [day, d.words, d.xp, d.complete ? 1 : 0]
        ],
        'lists': [for (final l in lists) [l.name, _ms(l.createdAt), l.words]],
        'lists_at': listsAt,
        'settings': {for (final k in settingKeys) k: ?settings[k]},
      }))));

  /// Throws when [bytes] is not what [write] made, so a damaged copy never replaces good progress.
  factory CloudCopy.read(Uint8List bytes) {
    final m = jsonDecode(utf8.decode(gzip.decode(bytes))) as Map<String, dynamic>;
    if ((m['v'] as int) > version) throw NewerCopy();
    return CloudCopy(
      cards: {
        for (final c in (m['cards'] as List).cast<List<dynamic>>())
          c[0] as int: CardRow(
              wordId: c[0] as int, due: _utc(c[1]), stability: (c[2] as num).toDouble(), difficulty: (c[3] as num).toDouble(), state: c[4] as int,
              reps: c[5] as int, lapses: c[6] as int, lastReview: _utc(c[7]), updatedAt: _utc(c[8]))
      },
      favourites: (m['favs'] as List).cast<int>().toSet(),
      days: {for (final d in (m['days'] as List).cast<List<dynamic>>()) d[0] as int: DayRow(d[1] as int, d[2] as int, d[3] == 1)},
      lists: [for (final l in (m['lists'] as List).cast<List<dynamic>>()) (name: l[0] as String, createdAt: _utc(l[1]), words: (l[2] as List).cast<int>().toList())],
      listsAt: m['lists_at'] as int,
      settings: (m['settings'] as Map).cast<String, String>().map(MapEntry.new),
    );
  }

  static int _ms(DateTime t) => t.millisecondsSinceEpoch;
  static DateTime _utc(Object? ms) => DateTime.fromMillisecondsSinceEpoch(ms as int, isUtc: true);
}
