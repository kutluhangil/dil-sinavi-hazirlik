<div align="center">

<img src="docs/media/hero.svg" alt="Hafızamda — offline-first Flutter academic English vocabulary trainer for YDS, YÖKDİL, e-TEP, TOEFL, PTE and IELTS with FSRS spaced repetition, adaptive quick checks, matching game and foldable two-pane layout" width="100%">

<p>
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-3.50.4%20%2B%20Dart%203.14-1e6ef4?style=for-the-badge&labelColor=0a111c">
  <img alt="Words" src="https://img.shields.io/badge/words-3%2C900%20%C2%B7%203%2C000%2B%20from%20real%20exams-5cb8ff?style=for-the-badge&labelColor=0a111c">
  <img alt="Tests" src="https://img.shields.io/badge/tests-144%20Flutter%20%2B%20RLS-94c0f5?style=for-the-badge&labelColor=0a111c">
  <img alt="Privacy" src="https://img.shields.io/badge/mode-offline%20first-1e6ef4?style=for-the-badge&labelColor=0a111c">
</p>

<p><a href="https://dil-sinavi.kutluhangil.dev"><b>dil-sinavi.kutluhangil.dev</b></a></p>

<p><em>"I swiped right on 200 words last week — why do I blank on them in the exam?"<br>
An offline-first academic English trainer for YDS, YÖKDİL, e-TEP, TOEFL iBT, PTE Academic and IELTS that pairs FSRS spaced repetition with adaptive quick checks.</em></p>

<img src="docs/ekran/telefon.png" alt="Today, flashcard front, flashcard back, gap-fill quiz and Profile screens" width="100%">

</div>

<img src="docs/media/divider.svg" width="100%" alt="">

## What it is

Most flashcard apps trust every "I know this" tap without checking, and lock review queues behind accounts or ads. **Hafızamda** is a single-codebase Flutter app for iOS, Android, and foldables built around short daily rounds that start on the first tap — with no sign-in required, no ads, and no tracking.

Every card carries its Turkish meaning, part of speech, British IPA, spoken pronunciation, an original example sentence with Turkish translation, and synonyms/antonyms. Cards are scheduled locally on device with the [FSRS](https://github.com/open-spaced-repetition) algorithm targeting 90% recall, while an adaptive quick check periodically verifies "I know" swipes and sends missed words back into tomorrow's queue.

> Reviews are never paywalled and progress never leaves the phone unless the user explicitly exports a JSON backup or enables the optional cloud sync build.

<img src="docs/media/divider.svg" width="100%" alt="">

## Foldable & large-screen layout

<div align="center">
  <img src="docs/ekran/katlanir.png" alt="Two-pane foldable layout for iPhone Duo and Galaxy Z Fold" width="100%">
</div>

Layout splits by window width (`>= 840 dp`) and live display hinge bounds (`MediaQuery.displayFeaturesOf`) rather than hardcoded device names, keeping a 12 pt margin on both sides of the hinge and preserving the current card, face, and combo across fold/unfold transitions.

<img src="docs/media/divider.svg" width="100%" alt="">

## Features

| Feature | Detail |
|---|---|
| **3,920 bundled words** | Overlapping decks: `cikmis` (3,096 past-exam words), `akademik` (600), `saglik` (300), `yds` (308), `uluslararasi` (434 for TOEFL/PTE/IELTS); `fen` and `sosyal` hold 300 premium words, 15 of them also free (4,205 in total). |
| **Past-exam labels** | A card says in how many of 28 YDS/YDT papers (2018–2026) the word appeared, or the YDS session where it was the right answer (`Çıkmış soru · YDS 2021/2`). YDS and e-TEP start with those words. |
| **Falling words** | Learned words drop onto the Profile header and the intro, pile up, slide when the phone tilts and jump when it is shaken (own 2D physics in `lib/logic/physics.dart`). |
| **Look** | 14 drawn backgrounds with parallax and blur, light or dark by choice, and 10 switchable app icons. |
| **8 exam tracks & pacing** | Supports YDS, YÖKDİL Sağlık/Fen/Sosyal, e-TEP, TOEFL iBT, PTE Academic, and IELTS; estimates reachable vocabulary by exam date and switches the final 14 days to review-only. |
| **FSRS spaced repetition** | Runs locally on device (`fsrs: ^2.0.1`) with 0.90 target retention; due cards always precede new words, and unknown words return tomorrow. |
| **Adaptive quick checks** | Every 4th "I know" swipe triggers a 3-choice check (meaning or synonym), scaling to 1-in-8 above 90% accuracy or 1-in-2 below 70%. |
| **Exam-style practice** | 10-question gap-fill and synonym rounds generated from studied words (matching grammatical endings and `a/an` phonetics) without altering the FSRS schedule. |
| **20-question placement test** | Samples 4 words from each fifth of untouched vocabulary; mastered bands move to the end of the queue without deleting any word. |
| **Matching game** | 6-pair English–Turkish matching board with mistake/time tracking, zero-mistake celebration, and one-tap card study for missed pairs. |
| **Personal word lists** | SQLite-backed custom lists (`create`, `rename`, `delete`, toggle words from any word page) playable as card rounds or matching games, included in backups. |
| **Weak-word detection** | Automatically surfaces words missed 3+ times in the last 30 days (or FSRS difficulty `>= 8` with 3+ lapses) until answered right 3 times in a row. |
| **Gamification & reminders** | Combos (`×2`, `×3`, `×5`), daily XP cap (1,000), streaks with 1 forgiven day per week, levels, 12 badges, 12-week calendar, and local daily reminders that fade out if ignored. |
| **Encrypted-free local backup** | Exports/imports full JSON backups (`Backup.read` validates every field before touching SQLite) and provides one-tap local data deletion. |
| **Home screen widgets** | Native Android `DailyWidgetProvider` (`AppWidgetProvider`) and iOS `DailyWidget.swift` (`WidgetKit`) wired via `app.dilsinavihazirlik/widget` `MethodChannel`. |
| **Accessibility & performance** | 200% text scaling, custom VoiceOver/TalkBack actions, keyboard shortcuts, Reduce Motion, High Contrast, and automatic `SlowPhoneWatch` blur/motion fallback. |
| **Optional account** | Native Sign in with Apple (iOS) and Google (iOS, Android), one compressed backup per user on our own server, sign-out and in-app account deletion with Apple token revocation. Hidden when build keys are omitted. |
| **Parked server design** | Supabase schema for leagues, invite-code friends, RevenueCat webhook and opt-in AI explanations; tested, but not connected to the app. |

<img src="docs/media/divider.svg" width="100%" alt="">

## How the learning engine works

| Rule | Implementation | Why |
|---|---|---|
| **Offline-first store** | `Store` (`ChangeNotifier`) over synchronous indexed `sqlite3` (`Db`, schema v2) | Zero latency on card swipes; survives restarts and airplane mode. |
| **No double-counted XP** | `xpFor` in `lib/logic/rules.dart` mirrors `submit_reviews` in Postgres | Same word earns XP once per day; daily cap is 1,000 XP so skipping reviews is never profitable. |
| **Adaptive check rate** | `checkEvery(lastChecks(20))` returns `8` (`> 90%`), `2` (`< 70%`), or `4` | Honest self-raters stay fast; optimistic swipers get checked more often. |
| **No giveaway distractors** | `QuestionMaker` filters same POS, excludes shared meanings/synonyms, and matches `-s/-ed/-ing` and `a/an` | Prevents guessing gap-fill or synonym answers from grammar clues. |
| **No free text between users** | Server-generated nicknames (`Sakin Penguen 42`) and 8-char friend codes (`A7K9-M2P4`) | Eliminates moderation risk and personal data leakage in leagues and friend boards. |
| **Opt-in guarded AI notes** | `ai-explain` Edge Function accepts only `word_id`, requires `ai_consent`, caches in `word_ai_notes`, and enforces atomic daily quota (`5` free / `30` premium) | Zero prompt injection surface and bounded inference cost. |

```mermaid
flowchart LR
  UI[Flutter UI<br/>Phone · Foldable · Tablet] --> ST[Store · ChangeNotifier<br/>FSRS · Rules · QuestionMaker]
  ST --> DB[(SQLite v2<br/>cards · events · days · favs · lists)]
  ST --> WG[HomeWidget Channel<br/>Android AppWidget · iOS WidgetKit]
  ST -. optional build keys .-> CL[ServerCloud<br/>Apple · Google · Sync · Delete]
  CL -- Cloudflare Tunnel --> AP[Account server · Node 24<br/>verifies Apple and Google tokens]
  AP --> FS[(SQLite, own server in Türkiye<br/>one compressed copy per user)]
  ST -. optional build keys .-> RC[RevenueCat SDK]
```

<img src="docs/media/divider.svg" width="100%" alt="">

## Screens

| Screen | File | Role |
|---|---|---|
| **Onboarding** | `app/lib/screens/onboarding.dart` | 2-step exam, exam date, daily goal, optional backup restore or placement test. |
| **Bugün** | `app/lib/screens/home.dart` | Daily goal ring, streak badge, 7-day strip, exam countdown, weak words, practice, matching game, word of the day. |
| **Kartlar** | `app/lib/screens/round.dart` | Swipeable 3D-flip flashcards, undo, combo badge, adaptive quick check sheet, round summary with crystal celebration. |
| **Prova & Seviye** | `app/lib/screens/quiz.dart` | 10-question exam-style practice (gap-fill & synonym) and 20-question placement test. |
| **Eşleştirme** | `app/lib/screens/match.dart` | 6-pair matching game with mistake count, timer, and card-review jump for missed words. |
| **Özet** | `app/lib/screens/stats.dart` | Where you stand in your exam, 7-day bars, recall rate, growth curve (7/30/90 days), route to the exam date, words learned per exam, study calendar, lasting/growing/new words, upcoming reviews, weak words. |
| **Kelimeler & Listeler** | `app/lib/screens/words.dart`, `lists.dart` | Searchable word index with filters, word detail page (audio, lists, opt-in AI tip, error report), custom lists CRUD. |
| **Lig & Arkadaşlar** | `app/lib/screens/league.dart` | 30-person weekly tier leagues and 8-char invite-code friend leaderboard (shown when cloud keys are set). |
| **Profil, Veri & Yasal** | `app/lib/screens/profile.dart`, `account.dart`, `legal.dart` | Avatar/name, 12-week heatmap, 12 badges, reminders, simple mode, JSON backup/restore, delete data, legal docs. |

<img src="docs/media/divider.svg" width="100%" alt="">

## Kept honest by tests

| Suite | Command | What it verifies |
|---|---|---|
| **Flutter unit, widget & layout** | `cd app && flutter test --exclude-tags shots` | **144 tests**: FSRS, XP/combo/streak/pace simulations, 2-year SQLite speed, backups, custom lists, matching game, friends, AI consent, 29 device/notch/foldable shapes, 200% text, contrast, semantics. |
| **On-device integration** | `cd app && flutter test integration_test -d <DEVICE>` | Real SQLite + full onboarding → 10-card round → all tabs → 10-question practice run on iPhone 18 Pro simulator and Android 7/15 CI emulators. |
| **Account server** | `node --test server/server.test.mjs` | Forged, expired and foreign tokens, other users, no session, two phones writing at once, oversized copies, deletion with Apple revocation, daily backups. |
| **Database, billing & AI security** | `cd supabase/tests && npm test` | PGlite RLS attack suite across `0001`–`0003` migrations (XP anti-cheat, cohort promotion, friends isolation, cascade delete), RevenueCat webhook HMAC/replay tests, and `ai-explain` sanitizer/quota tests. |
| **Content & legal gates** | `python3 content/build.py` · `python3 web/build.py` | Validates all 4,205 word rows (IPA, lengths, sentence stems, duplicates), generates `words.json` + `seed.sql`, and builds static legal HTML pages (`--release` blocks unreviewed drafts). |
| **Design & release gate** | `python3 design/build.py && node design/check.js` · `./app/tool/release.sh` | Verifies 38 design artboards, Store icon non-alpha PNG, secret scan, Android `.aab` (16 KB ELF alignment), and iOS release build. |

<img src="docs/media/divider.svg" width="100%" alt="">

## Türkçe özet

**Hafızamda**, YDS, YÖKDİL (Sağlık/Fen/Sosyal), e-TEP, TOEFL iBT, PTE Academic ve IELTS adayları için geliştirilmiş, çevrimdışı çalışan bir Flutter (iOS, Android ve katlanır telefon) kelime öğrenme uygulamasıdır. 3.900 kelimeyi (3.000'den fazlası 2018–2026 YDS ve YDT sınavlarında geçti; kartta etiketi yazar) FSRS aralıklı tekrar motoruyla planlar; "biliyorum" kaydırmalarını uyarlanabilir hızlı kontrolle sınar ve boşluk doldurma/yakın anlam provası, 20 soruluk seviye testi, eşleştirme oyunu, kişisel listeler ve ana ekran widget desteği sunar. Varsayılan derlemede hesap, reklam veya izleme olmadan tamamen cihazda çalışır; istenirse Apple veya Google ile giriş yapılıp ilerleme kendi sunucumuza yedeklenir.

<img src="docs/media/divider.svg" width="100%" alt="">

## Development

Requires Flutter `3.50.4` (Dart `3.14`), Python 3, and Node 24.

```sh
# Run the app locally (offline mode — no server keys required)
cd app && flutter pub get && flutter run

# Run all 144 unit, widget and 29-device layout tests
cd app && flutter analyze && flutter test --exclude-tags shots

# Rebuild word bundle & seeds, legal web pages, and run Postgres RLS + webhook + AI tests
python3 content/build.py
python3 web/build.py
cd supabase/tests && npm ci && npm test

# Full release gate (--draft skips expert-word & legal --release checks for internal builds)
./app/tool/release.sh --draft
```

Optional build-time `--dart-define` keys (empty by default; all cloud/store UI stays hidden when unset): the server address and Google client IDs in `app/config/release.example.json`, `RC_IOS_KEY`, `RC_ANDROID_KEY`.

```text
dil-sinavi-hazirlik/
├── app/                 Flutter app (lib/logic, lib/data, lib/services, lib/ui, lib/screens, test/)
│   ├── android/         Android app + DailyWidgetProvider AppWidget
│   ├── ios/             iOS app + DailyWidget.swift (WidgetKit)
│   └── tool/            test.sh, release.sh
├── content/             TSV word decks (free/ in git, premium/ gitignored) & build.py
├── design/              38 approved light/dark/foldable design artboards & checker
├── docs/                Research, release checklist, server phase guide, screenshots & media SVGs
├── server/              Account server (Node, SQLite, Docker) & tests
├── store/               App Store & Google Play copy drafts, icon & feature graphic
├── supabase/            Postgres migrations (0001–0003), Edge Functions, PGlite security & k6 load tests
└── web/                 Static legal & support page generator (into site/public)
```

<img src="docs/media/divider.svg" width="100%" alt="">

<div align="center">
  <a href="https://github.com/kutluhangil"><img src="docs/media/signature.svg" width="100%" alt="Built by kutluhangil"></a>
  <sub>Past-exam counts derive from the <a href="https://github.com/Kayra0Z/ydt-kelime-listesi">EnglishAFL YDS/YDT word list</a> (CC BY-SA 4.0); <code>content/cikmis-sinavlar.tsv</code> is shared under the same licence. No exam question text is included.<br>Status: code and automated tests complete; word sets await expert review and legal drafts await legal sign-off before store release. Banner progress numbers are illustrative. Exam names belong to their respective owners (ÖSYM, ETS, Pearson, British Council, IDP, Cambridge); this project is independent.</sub>
</div>
