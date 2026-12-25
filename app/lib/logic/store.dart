import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:fsrs/fsrs.dart' as fsrs;
import 'package:uuid/uuid.dart';

import '../data/backup.dart';
import '../data/db.dart';
import '../data/words.dart';
import '../services/services.dart';
import '../ui/l10n.dart';
import 'achievements.dart';
import 'progress.dart';
import 'questions.dart';
import 'rules.dart';

typedef ReviewResult = ({int xp, int combo});
typedef Badge = ({String mark, String label, bool earned});

/// A level test: four questions from each fifth of the words not met yet.
typedef Placement = ({List<Question> questions, List<List<int>> bands});

/// Light or dark by choice, or as the phone is set.
enum Look {
  auto,
  light,
  dark;

  static Look byName(String? name) => values.asNameMap()[name] ?? auto;
}

/// The app's single source of truth: settings, words, progress.
class Store extends ChangeNotifier {
  Store({required this.db, required this.book, required this.cloud, required this.shop, required this.reminders, required this.speech, required this.files, this.homeWidget, this.appIconSwitcher, DateTime Function()? clock})
      : now = clock ?? DateTime.now {
    _loadPremiumDecks(_readSettings());
    _load();
    shop.addListener(_shopChanged);
    cloud.addListener(_cloudChanged);
  }

  Map<String, String> _readSettings() {
    final s = db.settings();
    onboarded = s['onboarded'] == '1';
    exam = Exam.byId(s['exam']);
    examDate = s['exam_date'] == null ? null : DateTime.tryParse(s['exam_date']!);
    goal = int.tryParse(s['goal'] ?? '') ?? 30;
    reminder = int.tryParse(s['reminder'] ?? '');
    haptics = s['haptics'] != '0';
    inLeague = s['in_league'] != '0';
    aiConsent = s['ai_consent'] == '1';
    rounds = int.tryParse(s['rounds'] ?? '') ?? 0;
    finishedRounds = int.tryParse(s['finished_rounds'] ?? '') ?? 0;
    name = s['name'];
    bio = s['bio'];
    avatar = int.tryParse(s['avatar'] ?? '') ?? 0;
    wallpaperIndex = int.tryParse(s['wallpaper'] ?? '') ?? 1;
    wallpaperBlur = (double.tryParse(s['wallpaper_blur'] ?? '') ?? 0.0).clamp(0.0, 1.0);
    spatialMotion = s['spatial_motion'] != '0';
    look = Look.byName(s['look']);
    appIcon = s['app_icon'] ?? 'v1';
    wallpaperBytes = _decodeB64(s['wallpaper_b64']);
    photoBytes = _decodeB64(s['photo_b64']);
    lang = AppLang.byCode(s['lang']);
    tourDone = s['tour_done'] == '1';
    swipeGuideDone = s['swipe_guide'] == '1';
    _bloomed = int.tryParse(s['bloomed'] ?? '');
    matchesCompleted = int.tryParse(s['matches_done'] ?? '') ?? 0;
    unlockedIds = {for (final id in jsonDecode(s['unlocked_achievements'] ?? '[]') as List) id as String};
    perfect = s['perfect'] == '1';
    simpleDecided = s['simple'] != null;
    simple = simpleDecided && s['simple'] != '0';
    later = {for (final id in jsonDecode(s['later'] ?? '[]') as List) id as int};
    return s;
  }

  static Uint8List? _decodeB64(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      return base64Decode(raw);
    } catch (_) {
      return null;
    }
  }

  final Db db;
  final WordBook book;
  final Cloud cloud;
  final Shop shop;
  final Reminders reminders;
  final Speech speech;
  final Files files;
  final HomeWidget? homeWidget;
  final AppIconSwitcher? appIconSwitcher;
  final DateTime Function() now;

  late bool onboarded, haptics, inLeague, aiConsent;
  late Exam exam;
  DateTime? examDate;
  late int goal, rounds, finishedRounds;
  int? _bloomed;

  /// Shown on the profile only; never leaves the phone except in the user's own backup.
  String? name;
  String? bio;
  late int avatar;
  late int wallpaperIndex;
  late double wallpaperBlur;
  late bool spatialMotion;
  late Look look;
  late String appIcon;
  Uint8List? wallpaperBytes;
  Uint8List? photoBytes;
  late AppLang lang;
  late bool tourDone;

  /// Whether the card screen has shown which way to swipe.
  late bool swipeGuideDone;
  late int matchesCompleted;
  late Set<String> unlockedIds;
  final List<AchievementDef> _achievementQueue = [];
  AchievementDef? get activeAchievement => _achievementQueue.isEmpty ? null : _achievementQueue.first;

  /// All ten practice questions right at least once.
  late bool perfect;

  /// No blur, no transitions: for phones that cannot draw them smoothly, or by choice.
  late bool simple, simpleDecided;

  /// Words the level test found known: they come after all others.
  late Set<int> later;

  /// Minutes after midnight, or null when off.
  int? reminder;

  late Map<int, CardRow> cards;
  late Set<int> favourites;
  late Map<int, DayRow> days;
  late List<WordListRow> customLists;
  final Map<int, String> _aiNotes = {};
  AppError? syncError;
  bool syncing = false;

  // Learning steps are empty on purpose: an unknown word comes back tomorrow, not in ten minutes.
  static final _scheduler = fsrs.Scheduler(learningSteps: const [], relearningSteps: const [], enableFuzzing: false);
  static const _uuid = Uuid();
  final _random = Random();
  late final _ask = QuestionMaker(() => book.words.values, _random);

  void _load() {
    cards = db.cards();
    favourites = db.favourites();
    days = db.days();
    customLists = db.lists();
  }

  @override
  void dispose() {
    shop.removeListener(_shopChanged);
    cloud.removeListener(_cloudChanged);
    super.dispose();
  }

  // ---------- Kept results ----------
  final Map<String, Object?> _kept = {};
  Object? _keptFor;

  /// Works [f] out once and keeps it until the data, the day or the decks change:
  /// screens ask for the same numbers many times while they are drawn.
  T _keep<T>(String name, T Function() f) {
    final now = (db.revision, today, book.decks.length, shop.premium, shop.available);
    if (now != _keptFor) {
      _kept.clear();
      _keptFor = now;
    }
    if (_kept.containsKey(name)) return _kept[name] as T;
    return _kept[name] = f();
  }

  // ---------- Settings ----------
  int get today => dayOf(now());
  int? get daysLeft => examDate == null ? null : dayOf(examDate!) - today;

  void setExam(Exam e) {
    _save(() => exam = e, 'exam', e.id);
    refreshWidget();
  }
  void setExamDate(DateTime? d) => _save(() => examDate = d, 'exam_date', d == null ? null : '${d.year}-${_two(d.month)}-${_two(d.day)}');
  void setGoal(int g) {
    _save(() => goal = g, 'goal', '$g');
    refreshWidget();
  }
  void setLang(AppLang l) {
    _save(() => lang = l, 'lang', l.code);
    planReminders(); // Pending ones still carry the old language.
    refreshWidget();
  }
  void setWallpaper(int index) {
    wallpaperBytes = null;
    db.set('wallpaper_b64', null);
    _save(() => wallpaperIndex = index, 'wallpaper', '$index');
  }

  void setCustomWallpaper(Uint8List bytes) {
    wallpaperBytes = bytes;
    db.set('wallpaper_b64', base64Encode(bytes));
    notifyListeners();
  }

  void setWallpaperBlur(double v) => _save(() => wallpaperBlur = v.clamp(0.0, 1.0), 'wallpaper_blur', v.clamp(0.0, 1.0).toStringAsFixed(2));
  void setLook(Look v) => _save(() => look = v, 'look', v.name);
  void setSpatialMotion(bool on) => _save(() => spatialMotion = on, 'spatial_motion', on ? '1' : '0');

  Future<bool> setAppIcon(String id) async {
    _save(() => appIcon = id, 'app_icon', id);
    final switched = await (appIconSwitcher?.setIcon(id) ?? Future<bool>.value(true));
    refreshWidget();
    return switched;
  }
  void finishTour() => _save(() => tourDone = true, 'tour_done', '1');
  void resetTour() {
    db.set('swipe_guide', null);
    swipeGuideDone = false;
    _save(() => tourDone = false, 'tour_done', '0');
  }

  void finishSwipeGuide() => _save(() => swipeGuideDone = true, 'swipe_guide', '1');
  void setHaptics(bool on) => _save(() => haptics = on, 'haptics', on ? '1' : '0');
  void setSimple(bool on) => _save(() {
        simple = on;
        simpleDecided = true;
      }, 'simple', on ? '1' : '0');

  /// Called when the phone turned out to be slow. Never overrules the user.
  void simplify() {
    if (!simpleDecided) setSimple(true);
  }

  void setInLeague(bool on) {
    _save(() => inLeague = on, 'in_league', on ? '1' : '0');
    syncNow();
  }

  void setAiConsent(bool on) {
    _save(() => aiConsent = on, 'ai_consent', on ? '1' : '0');
    syncNow();
  }

  /// How long the widget stays right without the app being opened.
  static const _widgetDays = 14;

  Future<void> refreshWidget() async {
    final w = homeWidget;
    if (w == null || order.isEmpty) return;
    final from = today;
    await w.update(
      days: [
        for (var day = from; day < from + _widgetDays; day++)
          (
            day: day,
            done: day == from ? doneToday : 0,
            goal: day == from ? target : goal,
            streak: streak(_completedDays, day),
            word: wordOfDay(day).lemma,
            meaning: wordOfDay(day).tr,
          ),
      ],
      exam: exam.title,
      lasting: treasury.lasting,
      iconId: appIcon,
      english: lang == AppLang.en,
    );
  }

  // ---------- Custom lists ----------
  int createList(String raw) {
    final clean = raw.trim();
    if (clean.isEmpty) throw const AppError('Liste adı boş olamaz.', 'The list needs a name.');
    final name = clean.length > 40 ? clean.substring(0, 40) : clean;
    final id = db.createList(name, now().toUtc());
    customLists = db.lists();
    _checkAchievements();
    notifyListeners();
    return id;
  }

  void renameList(int id, String raw) {
    final clean = raw.trim();
    if (clean.isEmpty) return;
    db.renameList(id, clean.length > 40 ? clean.substring(0, 40) : clean);
    customLists = db.lists();
    notifyListeners();
  }

  void deleteList(int id) {
    db.deleteList(id);
    customLists = db.lists();
    notifyListeners();
  }

  void toggleListWord(int listId, int wordId, {bool? on}) {
    final current = customLists.where((l) => l.id == listId).firstOrNull;
    if (current == null) return;
    final next = on ?? !current.wordIds.contains(wordId);
    db.setListWord(listId, wordId, next);
    customLists = db.lists();
    notifyListeners();
  }

  // ---------- Matching game ----------
  static const matchSize = 6;

  /// Picks up to [count] words with distinct meanings for a matching board. Changes no FSRS schedule.
  List<Word> matchWords({List<int>? only, int count = matchSize}) {
    final pool = only != null
        ? [for (final id in only) if (book.words.containsKey(id)) book.words[id]!]
        : cards.length >= count
            ? [for (final id in cards.keys) if (book.words.containsKey(id)) book.words[id]!]
            : [for (final id in order.take(60)) if (book.words.containsKey(id)) book.words[id]!];
    pool.shuffle(_random);
    final out = <Word>[], usedTr = <String>{};
    for (final w in pool) {
      if (usedTr.add(w.tr)) out.add(w);
      if (out.length == count) break;
    }
    return out;
  }

  // ---------- AI explanation ----------
  String? cachedAiNote(int wordId) => _aiNotes[wordId];

  Future<String> explainWord(int wordId) async {
    if (_aiNotes.containsKey(wordId)) return _aiNotes[wordId]!;
    if (!aiConsent) throw const AppError('Önce yapay zekâ açıklaması iznini onaylamalısın.');
    if (!cloud.signedIn) throw const AppError('Yapay zekâ açıklaması için giriş yapmalısın.');
    final text = await cloud.explainWord(wordId);
    _aiNotes[wordId] = text;
    notifyListeners();
    return text;
  }

  void setProfile(String text, int picture) {
    final t = text.trim();
    db.set('avatar', '$picture');
    avatar = picture;
    _save(() => name = t.isEmpty ? null : t, 'name', t.isEmpty ? null : t);
    _checkAchievements(notify: true);
  }

  void setProfileDetails({
    required String nameText,
    required String bioText,
    required int avatarIndex,
    Uint8List? photo,
    bool clearPhoto = false,
  }) {
    final cleanName = nameText.trim();
    final cleanBio = bioText.trim();
    name = cleanName.isEmpty ? null : cleanName;
    bio = cleanBio.isEmpty ? null : cleanBio;
    avatar = avatarIndex;
    db.set('name', name);
    db.set('bio', bio);
    db.set('avatar', '$avatar');
    if (clearPhoto) {
      photoBytes = null;
      db.set('photo_b64', null);
    } else if (photo != null) {
      photoBytes = photo;
      db.set('photo_b64', base64Encode(photo));
    }
    _checkAchievements();
    notifyListeners();
  }

  void recordMatchCompleted() {
    matchesCompleted++;
    db.set('matches_done', '$matchesCompleted');
    _checkAchievements();
    notifyListeners();
  }

  /// Whether the welcome page of this start is behind us. Not saved: the next start shows it again.
  bool get entered => onboarded && _entered;
  bool _entered = false;

  void enter() {
    _entered = true;
    notifyListeners();
  }

  void finishOnboarding({bool markTourDone = true, bool markGuideDone = true}) {
    onboarded = _entered = true;
    db.set('onboarded', '1');
    if (markTourDone) {
      tourDone = true;
      db.set('tour_done', '1');
    }
    if (markGuideDone) {
      swipeGuideDone = true;
      db.set('swipe_guide', '1');
    }
    notifyListeners();
  }

  Future<bool> setReminder(int? minutes) async {
    if (minutes != null && !await reminders.askPermission()) return false;
    _save(() => reminder = minutes, 'reminder', minutes?.toString());
    await planReminders();
    return true;
  }

  Future<void> planReminders() => reminders.schedule(reminder == null ? const [] : reminderTimes(now(), reminder!, skipToday: days[today]?.complete ?? false), english: lang == AppLang.en);

  void _save(VoidCallback change, String key, String? value) {
    change();
    db.set(key, value);
    notifyListeners();
  }

  static String _two(int n) => n.toString().padLeft(2, '0');

  // ---------- Study plan ----------
  /// No daily limit while there is no way to buy Premium.
  bool get unlimited => shop.premium || !shop.available;

  List<int> get order => _keep('order', () {
        final all = book.orderFor(exam);
        return List.unmodifiable(later.isEmpty ? all : [...all.where((id) => !later.contains(id)), ...all.where(later.contains)]);
      });

  String? get missingDeck => exam.decks.where((d) => premiumDecks.containsKey(d) && !book.decks.containsKey(d)).firstOrNull;
  int get unseen => order.where((id) => !cards.containsKey(id)).length;
  Plan get plan => planFor(unseen: unseen, daysLeft: daysLeft, goal: goal, unlimited: unlimited);

  int get doneToday => _keep('doneToday', () => db.wordsOn(today).length);

  /// Due cards first, oldest first; then new words within today's allowance.
  List<int> queue({int? limit}) => limit == null ? _keep('queue', () => List.unmodifiable(_queue())) : _queue(limit);

  List<int> _queue([int? limit]) {
    final day = today, seen = db.wordsOn(day);
    final room = limit ?? max(0, goal - seen.length);
    final due = [for (final c in cards.values) if (!seen.contains(c.wordId) && dayOf(c.due) <= day && book.words.containsKey(c.wordId)) c]
      ..sort((a, b) => a.due.compareTo(b.due));
    final out = [for (final c in due.take(room)) c.wordId];

    final met = db.newOn(day), p = plan;
    var allowance = p.newPerDay - met; // Due cards already took their part of [room].
    if (limit != null || (p.reviewOnly && out.isEmpty)) allowance = unlimited ? room : freeNewPerDay - met;
    final fresh = max(0, min(room - out.length, allowance));
    if (fresh > 0) out.addAll(order.where((id) => !cards.containsKey(id) && !seen.contains(id)).take(fresh));
    return out;
  }

  /// Today's target: the chosen goal, or less when there is not that much to study.
  int get target => max(1, min(goal, doneToday + queue().length));
  bool get doneForToday => days[today]?.complete ?? false;

  /// The flower on the first screen still has to celebrate today; it does so once.
  bool get bloomDue => doneForToday && _bloomed != today;
  void markBloomed() {
    _bloomed = today;
    db.set('bloomed', '$today');
    notifyListeners();
  }

  // ---------- Reviews ----------
  ({CardRow? before, EventRow event})? _last;

  ReviewResult review(int wordId, {required bool known, bool check = false}) {
    final at = now().toUtc(), day = dayOf(at), before = cards[wordId], prev = db.lastEvent();
    final fresh = prev != null && at.difference(prev.at) <= comboBreak;
    final combo = known ? (fresh ? prev.combo : 0) + 1 : 0;
    final xp = xpFor(known: known, combo: combo, seenToday: db.wordsOn(day).contains(wordId), xpToday: db.xpOn(day));

    final r = _scheduler.reviewCard(before?.toFsrs() ?? fsrs.Card(cardId: wordId, due: at), known ? fsrs.Rating.good : fsrs.Rating.again, reviewDateTime: at).card;
    final after = CardRow(wordId: wordId, due: r.due, stability: r.stability!, difficulty: r.difficulty!, state: r.state.value, reps: (before?.reps ?? 0) + 1,
        lapses: (before?.lapses ?? 0) + (known ? 0 : 1), lastReview: at, updatedAt: at);
    final event = EventRow(id: _uuid.v4(), wordId: wordId, rating: known ? 3 : 1, kind: check ? 'check' : 'swipe', at: at, day: day, xp: xp, combo: combo);
    db.transaction(() {
      db.putCard(after);
      db.addEvent(event);
      _saveDay(day);
    });
    cards[wordId] = after;
    _last = (before: before, event: event);
    return (xp: xp, combo: combo);
  }

  /// Takes back the latest review, unless it has already been uploaded.
  bool undo() {
    final last = _last;
    if (last == null) return false;
    _last = null;
    return db.transaction(() {
      if (!db.removeEvent(last.event.id)) return false;
      if (last.before == null) {
        db.deleteCard(last.event.wordId);
        cards.remove(last.event.wordId);
      } else {
        db.putCard(last.before!);
        cards[last.event.wordId] = last.before!;
      }
      _saveDay(last.event.day, undone: true);
      return true;
    });
  }

  /// A finished day stays finished, also when part of it was studied on another phone.
  void _saveDay(int day, {bool finished = false, bool undone = false}) {
    final words = db.wordsOn(day).length, xp = db.xpOn(day), old = undone ? null : days[day];
    final row = DayRow(max(words, old?.words ?? 0), max(xp, old?.xp ?? 0), words >= goal || finished || (old?.complete ?? false));
    db.putDay(day, row);
    days[day] = row;
  }

  /// Called when a round ends or is closed.
  void endRound({bool completed = false}) {
    final day = today;
    if (db.wordsOn(day).isNotEmpty) _saveDay(day, finished: queue().isEmpty);
    _last = null;
    rounds++;
    db.set('rounds', '$rounds');
    if (completed) {
      finishedRounds++;
      db.set('finished_rounds', '$finishedRounds');
    }
    _checkAchievements();
    notifyListeners();
    planReminders();
    refreshWidget();
    syncNow();
  }

  void toggleFavourite(int wordId, {bool? on}) {
    final value = on ?? !favourites.contains(wordId);
    value ? favourites.add(wordId) : favourites.remove(wordId);
    db.setFavourite(wordId, value);
    notifyListeners();
  }

  int get everyCheck => _keep('everyCheck', () => checkEvery(db.lastChecks(20)));

  /// The quick check inside a round. A new word is asked by its meaning; one met before also by a synonym.
  Question check(Word w) => (cards.containsKey(w.id) && _random.nextBool() ? _ask.synonym(w) : null) ?? _ask.meaning(w);

  // ---------- Practice ----------
  static const practiceSize = 10;

  /// Words met so far, out of the [practiceSize] that open the practice.
  int get practiceReady => min(practiceSize, cards.keys.where(book.words.containsKey).length);

  /// Exam-style questions on words already met: a gap, then a synonym, in turn. Changes no schedule.
  List<Question> practice() {
    final out = <Question>[];
    for (final id in cards.keys.where(book.words.containsKey).toList()..shuffle(_random)) {
      if (out.length == practiceSize) break;
      final w = book.words[id]!;
      out.add((out.length.isEven ? _ask.gap(w) ?? _ask.synonym(w) : _ask.synonym(w) ?? _ask.gap(w)) ?? _ask.meaning(w));
    }
    return out;
  }

  void practiceDone(int right) {
    if (right == practiceSize && !perfect) {
      _save(() => perfect = true, 'perfect', '1');
      _checkAchievements(notify: true);
    }
  }

  // ---------- Level test ----------
  List<int> get _untouched => [for (final id in book.orderFor(exam)) if (!cards.containsKey(id)) id];
  bool get canPlace => _untouched.length >= 100;

  Placement placement() {
    final all = _untouched, n = all.length;
    final bands = [for (var b = 0; b < 5; b++) all.sublist(n * b ~/ 5, n * (b + 1) ~/ 5)];
    return (questions: [for (final b in bands) for (final id in (b.toList()..shuffle(_random)).take(4)) _ask.meaning(book.words[id]!)], bands: bands);
  }

  /// A fifth where all four words were known moves to the end of the queue, and so does every single
  /// known word. Nothing is marked as learned. Returns how many words moved.
  int place(Placement p, List<bool> right) {
    final ids = <int>{};
    for (final (b, band) in p.bands.indexed) {
      final mine = [for (var i = b * 4; i < b * 4 + 4; i++) if (right[i]) p.questions[i].word.id];
      ids.addAll(mine.length == 4 ? band : mine);
    }
    _save(() => later = ids, 'later', jsonEncode(ids.toList()));
    return ids.length;
  }

  // ---------- Numbers for the screens ----------
  int get totalXp => days.values.fold(0, (n, d) => n + d.xp);
  int get currentStreak => _keep('streak', () => streak(_completedDays, today));
  Set<int> get _completedDays => {for (final e in days.entries) if (e.value.complete) e.key};

  /// The word of the day never needs a connection.
  Word get dailyWord => wordOfDay(today);

  Word wordOfDay(int day) {
    final list = order;
    return book.words[list[day % list.length]]!;
  }

  /// Weak word ids with how often they were missed.
  Map<int, int> get weak => _keep('weak', _weak);

  Map<int, int> _weak() {
    final out = {for (final e in db.misses(now().subtract(const Duration(days: 30))).entries) if (book.words.containsKey(e.key)) e.key: e.value};
    final hard = [for (final c in cards.values) if (c.difficulty >= 8 && c.lapses >= 3 && !c.lasting && book.words.containsKey(c.wordId)) c]
      ..sort((a, b) => a.wordId.compareTo(b.wordId));
    for (final c in hard) {
      out.putIfAbsent(c.wordId, () => c.lapses);
    }
    return out;
  }

  /// Words whose latest answer was right, the newest first. Progress that came from another phone
  /// has no answers here; there a memory of two days or more counts as known.
  List<Word> get knownWords => _keep('knownWords', () {
        final right = db.lastAnswers();
        final known = [for (final c in cards.values) if (book.words.containsKey(c.wordId) && (right[c.wordId] ?? c.stability >= 2)) c]
          ..sort((a, b) => b.lastReview.compareTo(a.lastReview));
        return List.unmodifiable([for (final c in known) book.words[c.wordId]!]);
      });

  /// How the number of known words grew, day by day. It ends at the length of [knownWords].
  Progress get progress => _keep('progress', () {
        final known = {for (final w in knownWords) w.id};
        return Progress(
          [for (final a in db.answers()) if (book.words.containsKey(a.word)) a],
          known: {for (final id in known) id: dayOf(cards[id]!.lastReview)},
          today: today,
        );
      });

  /// How far the user is in the words of [e]. Words that exams share count for each of them.
  ({int known, int lasting, int total}) examProgress(Exam e) => _keep('exam_${e.id}', () {
        final ids = book.orderFor(e), known = {for (final w in knownWords) w.id};
        return (known: ids.where(known.contains).length, lasting: ids.where((id) => cards[id]?.lasting ?? false).length, total: ids.length);
      });

  ({int lasting, int growing, int fresh}) get treasury => _keep('treasury', _treasury);

  ({int lasting, int growing, int fresh}) _treasury() {
    var lasting = 0, growing = 0, fresh = 0;
    for (final id in order) {
      final c = cards[id];
      c == null
          ? fresh++
          : c.lasting
              ? lasting++
              : growing++;
    }
    return (lasting: lasting, growing: growing, fresh: fresh);
  }

  ({int tomorrow, int threeDays, int week}) get upcoming => _keep('upcoming', _upcoming);

  ({int tomorrow, int threeDays, int week}) _upcoming() {
    final t = today;
    int within(int n) => cards.values.where((c) => dayOf(c.due) <= t + n && book.words.containsKey(c.wordId)).length;
    return (tomorrow: within(1), threeDays: within(3), week: within(7));
  }

  int get bestCombo => _keep('bestCombo', db.bestCombo);
  int get studyDays => days.values.where((d) => d.words > 0).length;

  /// Evaluates all 12 achievements with live progress and unlock status.
  List<AchievementState> get achievements {
    final s = longestStreak, met = cards.length, combo = bestCombo;
    final lastingCount = cards.values.where((c) => c.lasting).length;
    final hasCompletedDay = days.values.any((d) => d.complete) ? 1 : 0;
    final customized = (name != null || bio != null || photoBytes != null) ? 1 : 0;
    final progressById = <String, int>{
      'first_word': met,
      'ten_words': met,
      'hundred_words': met,
      'daily_goal': hasCompletedDay,
      'streak_3': s,
      'streak_7': s,
      'combo_10': combo,
      'first_match': matchesCompleted,
      'first_list': customLists.length,
      'perfect_quiz': perfect ? 1 : 0,
      'lasting_25': lastingCount,
      'profile_pro': customized,
    };
    return [
      for (final def in achievementCatalog)
        () {
          final p = progressById[def.id] ?? 0;
          final earned = p >= def.target || unlockedIds.contains(def.id);
          return AchievementState(def: def, progress: p.clamp(0, def.target), earned: earned);
        }(),
    ];
  }

  int get unlockedAchievementCount => achievements.where((a) => a.earned).length;

  void _checkAchievements({bool notify = false}) {
    AchievementDef? latest;
    for (final a in achievements) {
      if (a.earned && unlockedIds.add(a.def.id)) {
        latest = a.def;
      }
    }
    if (latest != null) {
      _achievementQueue.add(latest);
      db.set('unlocked_achievements', jsonEncode(unlockedIds.toList()));
      if (notify) notifyListeners();
    }
  }

  void dismissAchievement() {
    if (_achievementQueue.isEmpty) return;
    _achievementQueue.removeAt(0);
    notifyListeners();
  }

  void clearAchievementQueue() {
    _achievementQueue.clear();
  }

  void previewAchievement(AchievementDef def) {
    _achievementQueue
      ..removeWhere((d) => d.id == def.id)
      ..insert(0, def);
    notifyListeners();
  }

  List<Badge> get badges {
    final s = longestStreak, met = cards.length, combo = bestCombo, t = treasury, all = t.lasting + t.growing + t.fresh;
    return [
      (mark: '7', label: '7 gün', earned: s >= 7),
      (mark: '30', label: '30 gün', earned: s >= 30),
      (mark: '100', label: '100 gün', earned: s >= 100),
      (mark: '100', label: '100 kelime', earned: met >= 100),
      (mark: '500', label: '500 kelime', earned: met >= 500),
      (mark: '1B', label: '1.000 kelime', earned: met >= 1000),
      (mark: '×10', label: '10 kombo', earned: combo >= 10),
      (mark: '×25', label: '25 kombo', earned: combo >= 25),
      (mark: '10/10', label: 'Tam puan', earned: perfect),
      (mark: '7/7', label: 'Tam hafta', earned: _fullWeek),
      (mark: '100', label: '100 kalıcı', earned: cards.values.where((c) => c.lasting).length >= 100),
      (mark: '%90', label: 'Set uzmanı', earned: all > 0 && t.lasting >= all * .9),
    ];
  }

  /// Every day from Monday to Sunday, without the forgiven one.
  bool get _fullWeek {
    final perWeek = <int, int>{};
    for (final e in days.entries) {
      if (e.value.complete) perWeek.update(weekOf(e.key), (n) => n + 1, ifAbsent: () => 1);
    }
    return perWeek.values.any((n) => n == 7);
  }

  int get longestStreak => _keep('longestStreak', _longestStreak);

  int _longestStreak() {
    final done = {for (final e in days.entries) if (e.value.complete) e.key};
    return done.fold(0, (best, d) => done.contains(d + 1) ? best : max(best, streak(done, d)));
  }

  // ---------- Premium decks ----------
  void _loadPremiumDecks(Map<String, String> s) {
    for (final d in premiumDecks.keys) {
      final json = s['deck_$d'];
      if (json != null && unlimited) book.addDeck(d, [for (final l in jsonDecode(json) as List) Word.fromList(l as List)]);
    }
  }

  void _shopChanged() {
    if (unlimited) {
      _loadPremiumDecks(db.settings());
      if (shop.premium) downloadMissingDeck();
    } else {
      premiumDecks.keys.forEach(book.removeDeck);
    }
    notifyListeners();
  }

  Future<void> downloadMissingDeck() async {
    final deck = missingDeck;
    if (deck == null || cloud.userId == null) return;
    try {
      final words = await cloud.downloadDeck(deck);
      if (words.isEmpty) return;
      db.set('deck_$deck', jsonEncode([for (final w in words) w.toList()]));
      book.addDeck(deck, words);
      notifyListeners();
    } on AppError catch (e) {
      syncError = e;
      notifyListeners();
    }
  }

  // ---------- Account ----------
  void _cloudChanged() {
    notifyListeners();
    if (cloud.signedIn) syncNow();
  }

  Future<bool> syncNow() async {
    if (!cloud.signedIn || syncing) return false;
    syncing = true;
    try {
      await cloud.sync(db, now: now());
      _readSettings();
      _load();
      refreshWidget();
      syncError = null;
      return true;
    } on AppError catch (e) {
      syncError = e;
      return false;
    } finally {
      syncing = false;
      notifyListeners();
    }
  }

  Future<void> _syncDone() async {
    while (syncing) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
  }

  /// Progress is safe on the server before it leaves this phone.
  Future<void> signOut() async {
    await _syncDone();
    if (!await syncNow()) throw const AppError('İlerlemen henüz yedeklenmedi. İnternete bağlanıp tekrar dene.', 'Your progress is not backed up yet. Connect to the internet and try again.');
    await cloud.signOut();
    _erase();
  }

  /// False when the user changed their mind on the way.
  Future<bool> deleteAccount() async {
    if (cloud.userId != null) {
      await _syncDone();
      syncing = true; // Coming back from the sheet must not start a sync that writes the backup again.
      try {
        if (!await cloud.deleteAccount()) return false;
      } finally {
        syncing = false;
      }
    }
    _erase();
    return true;
  }

  void _erase() {
    db.eraseProgress();
    for (final k in ['account', 'rounds', 'finished_rounds', 'name', 'bio', 'avatar', 'photo_b64', 'wallpaper_b64', 'matches_done', 'unlocked_achievements', 'later', 'perfect', 'ai_consent']) {
      db.set(k, null);
    }
    _achievementQueue.clear();
    _aiNotes.clear();
    _readSettings();
    _last = null;
    _load();
    planReminders();
    refreshWidget();
    notifyListeners();
  }

  // ---------- Backup file ----------
  String exportJson() => Backup.write(db);

  /// Puts [b] in place of everything on this phone.
  void restore(Backup b) {
    db.restore(
        settings: {for (final k in Backup.settingKeys) k: b.settings[k], 'onboarded': '1', 'tour_done': '1'},
        cards: b.cards,
        events: b.events,
        favourites: b.favourites,
        days: b.days,
        lists: b.lists);
    _readSettings();
    _entered = true;
    _last = null;
    _load();
    planReminders();
    refreshWidget();
    notifyListeners();
  }
}

/// A reminder a day for a week, then one a week for a month, then silence:
/// someone who left is not chased. Opening the app plans it all again.
List<DateTime> reminderTimes(DateTime now, int minutes, {required bool skipToday}) {
  final out = <DateTime>[];
  for (final offset in [0, 1, 2, 3, 4, 5, 6, 7, 14, 21, 28]) {
    if (offset == 0 && skipToday) continue;
    final t = DateTime(now.year, now.month, now.day + offset, minutes ~/ 60, minutes % 60);
    if (t.isAfter(now)) out.add(t);
  }
  return out;
}
