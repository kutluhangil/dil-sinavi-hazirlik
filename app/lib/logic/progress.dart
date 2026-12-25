import 'dart:math';

typedef DayAnswer = ({int word, int day, bool right});

/// What the summary draws: how many words were known at the end of each day, and how many answers were right.
class Progress {
  /// [answers] in the order they were given. [known] are the words known now, each with the day of its latest
  /// review; those studied on another phone have no answers here and count from that day.
  Progress(List<DayAnswer> answers, {required Map<int, int> known, required this.today}) {
    final right = <int>{}, answered = <int>{};
    for (final a in answers) {
      answered.add(a.word);
      if (a.right ? right.add(a.word) : right.remove(a.word)) _add(a.day, a.right ? 1 : -1);
      final d = _answers[a.day] ?? (right: 0, all: 0);
      _answers[a.day] = (right: d.right + (a.right ? 1 : 0), all: d.all + 1);
    }
    for (final MapEntry(key: word, value: day) in known.entries) {
      if (!answered.contains(word)) _add(day, 1);
    }
  }

  final int today;
  final Map<int, int> _change = {};
  final Map<int, ({int right, int all})> _answers = {};

  void _add(int day, int n) => _change[day] = (_change[day] ?? 0) + n;

  /// The first day with a change, or null before the first card.
  int? get firstDay => _change.isEmpty ? null : _change.keys.reduce(min);

  /// Words known at the end of each of the last [days] days; the last one is today.
  List<int> last(int days) {
    final from = today - days + 1;
    var n = 0;
    for (final MapEntry(key: day, value: change) in _change.entries) {
      if (day < from) n += change;
    }
    return [for (var d = from; d <= today; d++) n += _change[d] ?? 0];
  }

  /// Words gained in the last [days] days; below zero when more were forgotten than learned.
  int gained(int days) {
    var n = 0;
    for (final MapEntry(key: day, value: change) in _change.entries) {
      if (day > today - days) n += change;
    }
    return n;
  }

  /// The share of right answers in the [days] days that end [ago] days before today, or null without answers.
  double? accuracy(int days, {int ago = 0}) {
    var right = 0, all = 0;
    for (var d = today - ago - days + 1; d <= today - ago; d++) {
      final a = _answers[d];
      if (a == null) continue;
      right += a.right;
      all += a.all;
    }
    return all == 0 ? null : right / all;
  }
}
