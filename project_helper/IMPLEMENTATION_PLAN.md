# Word Crush — Flutter Implementation Plan

> **Audience:** an AI builder agent (or human dev) implementing this project end-to-end.
> **Inputs you must read first:**
> - `project_helper/Yazlab 2- Proje 2.pdf` — the official spec (source of truth for features)
> - `project_helper/SOLUTIONS.md` — pre-decided algorithms for the 7 hard problems
>
> **Rule:** build the phases **in order**. Do not start phase N+1 until phase N's validation gate passes. Each phase has a Definition of Done — treat it as binding.

---

## 0. Project at a Glance

- **Game:** Turkish word-puzzle. Player drags through 8-neighbor adjacent letters on a grid to form valid Turkish words. Words pop, letters cascade, new letters spawn.
- **Platform:** Android (primary) — Flutter targets both, but presentation runs on Android emulator/phone.
- **Deadline:** 2026-05-01. Presentations 2026-05-04 to 2026-05-08.
- **Stack:** Flutter (Dart) + a small Java pre-build tool for the dictionary.

---

## 1. Tech Stack & Key Decisions

| Concern | Choice | Reason |
|---|---|---|
| App framework | **Flutter (stable channel)** | User decision |
| Language | Dart 3.x | Flutter default |
| State management | **`flutter_riverpod` ^2.5** | Compile-time safe, testable, no BuildContext coupling |
| Local key/value | **`shared_preferences`** | Username, gold balance, owned jokers |
| Local DB | **`hive` + `hive_flutter`** (no codegen) | Game history list — simple `Box<Map>` storage |
| Asset compression | **`archive` ^3.x** | Decompress bundled gzipped dictionary |
| Animations | Flutter built-ins + `flutter_animate` ^4.x | Tile pop / cascade / power FX |
| Lints | `flutter_lints` ^4 | Standard |
| Tests | `flutter_test` (built-in) | Unit + widget tests |
| Dictionary pre-build | **Java 17 + Zemberek 0.17.x + Maven** | Per SOLUTIONS.md §1 — Zemberek is Java-only |
| Dictionary asset | gzipped UTF-8, one word per line | Trie is rebuilt in Dart at startup (~100 ms for ~60k words) |

### Decisions intentionally NOT made by this plan
- App icon / branding visuals (placeholder puzzle-piece used per design)

---

## 1.5. Visual Design System — "The Tactile Playground"

A complete reference design lives in `project_helper/stitch_word_crush_mobile/`. **Use it.** Each subfolder is a screen with both `screen.png` (mockup) and `code.html` (Tailwind reference markup with exact color tokens). The design philosophy doc is at `vivid_verb/DESIGN.md`.

### Folder → Flutter screen mapping

| Design folder | Flutter screen | Phase |
|---|---|---|
| `giri_ekran/` | `username_screen.dart` | Phase 11 |
| `ana_men/` | `home_screen.dart` | Phase 11 |
| `oyun_ayarlar/` | `new_game_screen.dart` | Phase 11 |
| `oyun_alan/` | `game_screen.dart` | Phase 15 |
| `skor_tablosu/` | `score_table_screen.dart` | Phase 17 |
| `market/` | `market_screen.dart` | Phase 11 |

### Design tokens (extract from `code.html` — implement in `lib/theme/app_theme.dart`)

```dart
// Colors (Material 3 tonal — "warm sunset" palette)
const surface              = Color(0xFFFFF5ED);
const surfaceContainerLow  = Color(0xFFFFEEDF);
const surfaceContainer     = Color(0xFFFFE3CA);
const surfaceContainerHigh = Color(0xFFFFDCBB);
const surfaceContainerHighest = Color(0xFFFFD5AC);  // tile base
const surfaceVariant       = Color(0xFFFFD5AC);
const surfaceDim           = Color(0xFFFFCB94);     // grid background
const surfaceBright        = Color(0xFFFFF5ED);
const onSurface            = Color(0xFF462800);     // darkest text — never use #000
const onSurfaceVariant     = Color(0xFF7A5427);
const primaryContainer     = Color(0xFFFF8A00);     // orange — primary CTAs, active tile
const surfaceTint          = Color(0xFF8D4A00);
const secondary            = Color(0xFF6B1EF3);     // deep purple — accents, ambient shadow tint
```

- **Font:** Plus Jakarta Sans (add via `google_fonts` package or bundle the `.ttf`).
- **Tile shape:** rounded `8–12 px` (`rounded-md` in design); active tile background = `primaryContainer`.
- **Tile letter score:** small subscript number bottom-right (8 px font, `onSurfaceVariant`). Render directly from `letterScores` map.
- **No hard borders.** Use surface-container layering for separation. If a tile needs definition, ghost border = 1.5 px stroke at 15% opacity.
- **Shadows are colored, not grey.** Active tiles use a primary glow; cards use a soft `surfaceTint` shadow at ~6% opacity.
- **Buttons:** pill shape (full radius), scale-to-0.96 on press.
- **App title in header:** "Kelime Ezme" (the design's product name — use this as the in-app brand; the project spec calls the genre "Word Crush" but the visible Turkish app title is Kelime Ezme).

### Game-screen anatomy (per `oyun_alan/screen.png`)
- **Header:** three rounded cards — Puan / Hamle / Bulunacak Kelime. The "Bulunacak Kelime" card is exactly the live count from `WordCounter` (Phase 7).
- **Grid:** square panel on `surfaceDim` background with `2.5 rem` corner radius; tiles inside on `surfaceContainerHighest` with score subscript. Active tiles transition to `primaryContainer`.
- **Word ribbon:** centered pill below grid showing the current dragged word in real time (e.g. "ELMA" in mockup).
- **Joker bar:** circular icon buttons under the ribbon, each with the gold price below in a small chip.
- **No bottom nav inside Game Screen during cascade** (FSM `isProcessing` lock — Phase 12).

### Design Adjustments REQUIRED (design conflicts with the graded spec)

The mockups include several elements that diverge from the spec. **Always favor the spec — it is graded.** Implement these adjustments:

| # | Design shows | Spec requires | Action |
|---|---|---|---|
| 1 | Persistent bottom nav: Oyna / Skor / Mağaza / **Ayarlar** | 3 buttons on Home only (Yeni Oyun, Skor Tablosu, Market). No "Ayarlar" anywhere | **Drop the bottom nav OR keep it but remove "Ayarlar"** (3 tabs only). Username edit lives top-left of Home (spec §"Oyun Giriş Ekranı"). Pick one — recommend dropping the bottom nav and using Home buttons + back navigation, since spec doesn't reference tabs |
| 2 | Home screen has "Günün Kelimesi" card | Not in spec | **Remove.** Don't ship features the spec doesn't ask for |
| 3 | Settings screen has "Level Bazlı Hamle" toggle + "Tahmini Puan Çarpanı x1.5" | Spec: fixed moves per difficulty (15/20/25), no multiplier | **Remove the toggle and multiplier.** Keep the screen as a 2-step picker: grid size → moves count |
| 4 | Market shows 4 jokers: İpucu (50), Karıştır (30), Ek Süre (100), Sihirli Dokunuş (250) | 6 jokers (spec §9): Balık 100 / Tekerlek 200 / Lolipop Kırıcı 75 / Serbest Değiştirme 125 / Harf Karıştırma 300 / Parti Güçlendiricisi 400 | **Use the 6 spec jokers.** Reuse the visual card style from market mockup; replace icons/names/prices |
| 5 | Game screen joker bar shows 3 jokers with prices 50/120/80 | In-game joker bar shows **owned** jokers, no prices (price is only in market) | **Remove prices from game-screen joker bar.** Show only owned jokers; tap to use |
| 6 | Score cards show "5×5 Grid", "4×4 Grid" | Only 6×6 / 8×8 / 10×10 allowed | **Use only the 3 spec sizes** in the grid-size pill on each card |
| 7 | Performans Özeti shows: En Yüksek Puan, Oyun Sayısı, Ort. Süre | Spec requires: Toplam Oyun, En Yüksek Puan, **Ortalama Puan**, **Toplam Bulunan Kelime**, **En Uzun Kelime**, Toplam Süre | **Add the 3 missing fields** (Avg Score, Total Words, Longest Word). Reuse the same card style — extend the layout |
| 8 | Game cards show: oyun #, date, score, time | Spec also requires: **bulunan kelime sayısı**, **en uzun kelime** | **Add Word Count and Longest Word** to each card. Reuse the chip styling from the existing mockup |

These 8 fixes are **mandatory for grading**. The visual system around them stays exactly as designed.

---

## 2. Project Structure

```
yazlab_2/
├── project_helper/
│   ├── Yazlab 2- Proje 2.pdf         # spec
│   ├── SOLUTIONS.md                   # algorithms
│   └── IMPLEMENTATION_PLAN.md         # this file
│
├── dictionary_builder/                # standalone Java tool — runs ONCE per dict refresh
│   ├── pom.xml
│   ├── inputs/
│   │   ├── tdk_words.txt              # 92,407-word official TR dataset (download)
│   │   └── frequency_top.txt          # wordfreq-derived common-words list
│   ├── outputs/
│   │   └── turkish_words.txt.gz       # final asset, copied into Flutter
│   └── src/main/java/com/wordcrush/dict/
│       ├── Main.java
│       ├── ZemberekExpander.java      # roots → inflected forms
│       ├── FrequencyFilter.java       # keep only common words
│       └── GzipWriter.java
│
└── word_crush/                        # Flutter app
    ├── pubspec.yaml
    ├── analysis_options.yaml
    ├── assets/
    │   ├── dictionary/
    │   │   └── turkish_words.txt.gz   # copied from dictionary_builder/outputs
    │   └── images/
    │       └── jokers/                # 6 joker icons
    │
    ├── lib/
    │   ├── main.dart                  # ProviderScope + runApp
    │   ├── app.dart                   # MaterialApp, routes, theme, locale
    │   │
    │   ├── core/
    │   │   ├── locale/
    │   │   │   └── turkish_locale.dart        # tr-TR safe upper/lower
    │   │   ├── constants/
    │   │   │   ├── letter_scores.dart         # A=1, B=3, ... J=10
    │   │   │   ├── letter_frequencies.dart    # weighted bag for random gen
    │   │   │   ├── game_constants.dart        # grid sizes, moves, joker prices
    │   │   │   └── joker_catalog.dart
    │   │   └── utils/
    │   │       └── result.dart                # Result<T,E> sealed type
    │   │
    │   ├── data/
    │   │   ├── trie/
    │   │   │   ├── trie_node.dart
    │   │   │   ├── trie.dart                  # insert/contains/hasPrefix
    │   │   │   └── trie_loader.dart           # load+gunzip+build
    │   │   ├── repositories/
    │   │   │   ├── user_repository.dart       # username CRUD
    │   │   │   ├── gold_repository.dart       # balance + owned jokers
    │   │   │   └── game_history_repository.dart
    │   │   └── models/
    │   │       └── game_record.dart           # toMap/fromMap
    │   │
    │   ├── domain/
    │   │   ├── models/
    │   │   │   ├── position.dart              # row, col + neighbors()
    │   │   │   ├── tile.dart                  # letter, special?, id
    │   │   │   ├── grid.dart                  # 2D Tile array, immutable copy ops
    │   │   │   ├── word_match.dart            # path, word, score, combos
    │   │   │   ├── special_power.dart         # enum + symbol
    │   │   │   └── joker.dart
    │   │   ├── grid/
    │   │   │   ├── letter_generator.dart      # frequency-weighted random
    │   │   │   ├── grid_generator.dart        # WoSeCon — SOLUTIONS §4
    │   │   │   ├── word_scanner.dart          # Trie-DFS — SOLUTIONS §2
    │   │   │   ├── word_counter.dart          # greedy MIS — SOLUTIONS §3
    │   │   │   └── gravity.dart               # cascade + refill
    │   │   ├── scoring/
    │   │   │   ├── word_scorer.dart           # per-letter sum
    │   │   │   └── combo_detector.dart        # substring scan — SOLUTIONS §6
    │   │   ├── powers/
    │   │   │   ├── special_resolver.dart      # 4/5/6/7+ on-grid powers
    │   │   │   └── joker_resolver.dart        # 6 market jokers
    │   │   ├── commands/
    │   │   │   ├── game_command.dart          # sealed base
    │   │   │   ├── match_tiles_command.dart
    │   │   │   ├── detonate_command.dart
    │   │   │   ├── gravity_command.dart
    │   │   │   ├── spawn_command.dart
    │   │   │   └── action_manager.dart        # FIFO queue — SOLUTIONS §5
    │   │   └── fsm/
    │   │       └── game_phase.dart            # waitingForInput / processing / etc.
    │   │
    │   ├── presentation/
    │   │   ├── providers/
    │   │   │   ├── trie_provider.dart         # async load on app boot
    │   │   │   ├── user_provider.dart
    │   │   │   ├── gold_provider.dart
    │   │   │   ├── history_provider.dart
    │   │   │   └── game_provider.dart         # the big one — game state notifier
    │   │   ├── screens/
    │   │   │   ├── splash_screen.dart
    │   │   │   ├── username_screen.dart
    │   │   │   ├── home_screen.dart
    │   │   │   ├── new_game_screen.dart       # grid size + moves
    │   │   │   ├── game_screen.dart
    │   │   │   ├── score_table_screen.dart
    │   │   │   └── market_screen.dart
    │   │   └── widgets/
    │   │       ├── grid_view.dart             # CustomPaint + GestureDetector
    │   │       ├── tile_widget.dart
    │   │       ├── selection_overlay.dart     # draws path + current word
    │   │       ├── score_header.dart          # score + moves + word count
    │   │       ├── joker_bar.dart
    │   │       └── confirm_exit_dialog.dart
    │   │
    │   └── theme/
    │       └── app_theme.dart
    │
    └── test/
        ├── trie_test.dart
        ├── turkish_locale_test.dart
        ├── word_scorer_test.dart
        ├── combo_detector_test.dart
        ├── word_scanner_test.dart
        ├── word_counter_test.dart
        ├── grid_generator_test.dart
        └── game_provider_test.dart
```

---

## 3. Architecture Overview

```mermaid
flowchart LR
  subgraph "UI (presentation)"
    S[Screens] --> W[Widgets]
    W -->|consumer| P[Providers]
  end

  subgraph "Domain (pure Dart)"
    G[GridGenerator]
    SC[WordScanner]
    WC[WordCounter]
    SCR[Scoring + Combo]
    PWR[Power + Joker Resolvers]
    AM[ActionManager + Commands]
    FSM[Game FSM]
  end

  subgraph "Data"
    T[Trie]
    R1[UserRepository]
    R2[GoldRepository]
    R3[HistoryRepository]
  end

  P --> AM
  AM --> G & SC & WC & SCR & PWR
  G --> T
  SC --> T
  SCR --> T
  P --> R1 & R2 & R3
```

### Layer rules
- `domain/` is **pure Dart** — no Flutter imports, no I/O. Easy to unit test.
- `data/` knows about persistence + asset loading.
- `presentation/` is the only layer allowed to import `package:flutter/...`.
- Providers expose immutable state; mutations go through methods on the notifier.

---

## 4. Game Flow

```mermaid
flowchart TD
  A[App start] --> B{Trie loaded?}
  B -- loading --> Splash
  B -- ready --> C{Username?}
  C -- no --> UN[Username Screen]
  C -- yes --> H[Home Screen]
  UN --> H

  H --> NG[New Game]
  H --> ST[Score Table]
  H --> MK[Market]

  NG --> GS[Pick grid size 6/8/10]
  GS --> MV[Pick moves 25/20/15]
  MV --> GEN[WoSeCon generates grid]
  GEN --> GAME[Game Screen]

  GAME --> IN{Player drags path}
  IN -- finger up --> VAL[Validate via Trie]
  VAL -- valid --> SCORE[Compute score + combos]
  VAL -- invalid --> REV[Revert selection]
  SCORE --> Q[ActionManager: match → power → gravity → spawn]
  Q --> CNT[Recount available words]
  REV --> DEC[moves -= 1]
  CNT --> DEC
  DEC --> CHK{moves > 0?}
  CHK -- yes --> RESH{words == 0?}
  RESH -- yes --> SHUF[Reshuffle / regenerate]
  RESH -- no --> GAME
  SHUF --> GAME
  CHK -- no --> SAVE[Persist GameRecord]
  SAVE --> H
```

---

## 5. Phase-by-Phase Build Plan

Every phase has:
- **Goal** — one sentence
- **Files** — what to create
- **Steps** — concrete implementation
- **Validation** — how to prove it works
- **Definition of Done** — checklist

---

### Phase 0 — Repo Bootstrap

**Goal:** scaffold both projects, verify toolchain.

**Steps**
1. From `C:\fun_project\yazlab_2\`, run `flutter create word_crush --org com.wordcrush --platforms android`.
2. Add `dictionary_builder/` directory; init Maven project (`mvn archetype:generate -DgroupId=com.wordcrush.dict -DartifactId=dictionary_builder`).
3. Edit `word_crush/pubspec.yaml`:
   - Add deps: `flutter_riverpod ^2.5`, `shared_preferences ^2.3`, `hive ^2.2`, `hive_flutter ^1.1`, `archive ^3.6`, `flutter_animate ^4.5`.
   - Declare `assets/dictionary/` and `assets/images/jokers/` under `flutter > assets:`.
4. Replace generated counter app in `lib/main.dart` with a stub `runApp(MaterialApp(home: Scaffold(body: Center(child: Text('Word Crush')))));`.

**Validation**
- `flutter pub get` succeeds.
- `flutter run` on Android emulator shows the stub screen.
- `mvn -v` prints in `dictionary_builder/`.

**Definition of Done**
- [ ] Stub Flutter app runs on emulator
- [ ] Maven project builds (empty `mvn package`)
- [ ] `analysis_options.yaml` includes `flutter_lints`

---

### Phase 1 — Turkish Dictionary Pre-Build (Java + Zemberek)

**Goal:** produce `turkish_words.txt.gz` containing common, valid, inflected Turkish words. **Per SOLUTIONS.md §1.**

**Files**
- `dictionary_builder/inputs/tdk_words.txt` — download the 92,407-word TDK dataset (root forms)
- `dictionary_builder/inputs/frequency_top.txt` — top ~80k Turkish words from `wordfreq` (Python one-liner: `for w, _ in top_n_list('tr', 80000): print(w)`)
- `dictionary_builder/src/main/java/com/wordcrush/dict/Main.java`
- `ZemberekExpander.java`, `FrequencyFilter.java`, `GzipWriter.java`
- Output: `dictionary_builder/outputs/turkish_words.txt.gz`

**Steps**
1. Add Zemberek to `pom.xml`:
   ```xml
   <dependency>
     <groupId>tr.com.zemberek</groupId>
     <artifactId>zemberek-morphology</artifactId>
     <version>0.17.1</version>
   </dependency>
   ```
   (Repository: `https://repo.maven.apache.org/maven2/`)
2. `ZemberekExpander`:
   - Init `TurkishMorphology.createWithDefaults()`.
   - For each root in `tdk_words.txt`, generate inflected forms via `morphology.getWordGenerator().generate(...)` over a curated list of `Morpheme` combinations (cases: nominative, accusative, genitive; possessives 1sg/2sg/3sg; plurals; verb tenses present/past/future for 3sg). Keep it conservative — over-generation hurts gameplay.
   - Lowercase using `String.toLowerCase(new Locale("tr","TR"))`.
   - Output to a `Set<String>`.
3. `FrequencyFilter`: load `frequency_top.txt` into a `HashSet`. Keep only inflected forms whose lemma OR surface form appears there. Removes archaic noise.
4. `GzipWriter`: sort the resulting set, write line-by-line, wrap `FileOutputStream` in `GZIPOutputStream`.
5. Copy `turkish_words.txt.gz` to `word_crush/assets/dictionary/`.

**Validation**
- Word count between 40,000 and 80,000 (sanity range — too few = under-inflected, too many = noise).
- Manual presence checks via `grep -E '^(elma|kelime|soru|adana|dana|ana|ada|sari|ari|masal|masa|asa|sal)$'` — every word in the spec's combo examples must be present.
- File size `< 800 KB` gzipped (else trim).

**Definition of Done**
- [ ] `mvn package && java -jar target/dictionary_builder.jar` produces the gzip
- [ ] Asset copied into Flutter project
- [ ] Spec-required example words verified present
- [ ] Word count logged and within range

---

### Phase 2 — Core Constants & Turkish Locale Helper

**Goal:** ground truth for letter scores, frequencies, and the `tr-TR` casing fix from SOLUTIONS.md §1.

**Files**
- `lib/core/constants/letter_scores.dart`
- `lib/core/constants/letter_frequencies.dart`
- `lib/core/constants/game_constants.dart`
- `lib/core/constants/joker_catalog.dart`
- `lib/core/locale/turkish_locale.dart`
- `test/turkish_locale_test.dart`

**Steps**
1. `letter_scores.dart`: `const Map<String,int> letterScores = { 'A':1, 'B':3, 'C':4, 'Ç':4, 'D':3, 'E':1, 'F':7, 'G':5, 'Ğ':8, 'H':5, 'I':2, 'İ':1, 'J':10, 'K':1, 'L':1, 'M':2, 'N':1, 'O':2, 'Ö':7, 'P':5, 'R':1, 'S':2, 'Ş':4, 'T':1, 'U':2, 'Ü':3, 'V':7, 'Y':3, 'Z':4 };`
2. `letter_frequencies.dart`: weighted bag (per spec §4 + SOLUTIONS context). Three tiers:
   - High (weight 12): A, E, İ, L, R, N
   - Mid (weight 6): K, M, T, S, Y, D
   - Low (weight 1): J, Ğ, F, V
   - Default (weight 3): all others
   Expose `String pickWeighted(Random rng)`.
3. `game_constants.dart`: enums + maps:
   ```dart
   enum Difficulty { easy, medium, hard }
   const gridSize = {Difficulty.easy: 10, Difficulty.medium: 8, Difficulty.hard: 6};
   const moveCount = {Difficulty.easy: 25, Difficulty.medium: 20, Difficulty.hard: 15};
   const minWordLength = 3;
   const startingGold = 10000;
   ```
4. `joker_catalog.dart`: list of 6 jokers (id, name, price) — Balık 100 / Tekerlek 200 / Lolipop 75 / Serbest Değiştirme 125 / Harf Karıştırma 300 / Parti Güçlendiricisi 400.
5. `turkish_locale.dart`: pure-Dart implementation (Dart's `String.toLowerCase()` is locale-insensitive). Provide:
   ```dart
   String trLower(String s) => s.replaceAll('I','ı').replaceAll('İ','i').toLowerCase();
   String trUpper(String s) => s.replaceAll('i','İ').replaceAll('ı','I').toUpperCase();
   ```
   Use these **everywhere** instead of native methods.

**Validation (`test/turkish_locale_test.dart`)**
```dart
expect(trLower('İSTANBUL'), 'istanbul');
expect(trLower('IŞIK'), 'ışık');
expect(trUpper('iyi'), 'İYİ');
expect(trUpper('ışık'), 'IŞIK');
```

**Definition of Done**
- [ ] All constants compile
- [ ] Locale tests pass
- [ ] Letter score map covers all 29 Turkish letters

---

### Phase 3 — Trie Data Structure & Loader

**Goal:** build the in-memory Trie at app start. **Per SOLUTIONS.md §2.**

**Files**
- `lib/data/trie/trie_node.dart`
- `lib/data/trie/trie.dart`
- `lib/data/trie/trie_loader.dart`
- `lib/presentation/providers/trie_provider.dart`
- `test/trie_test.dart`

**Steps**
1. `TrieNode`: `Map<String, TrieNode> children = {};` and `bool isWord = false;`. Use UPPER-CASE single-char keys (use `trUpper`).
2. `Trie`:
   - `void insert(String word)` — uppercase via `trUpper`, walk/create nodes.
   - `bool contains(String word)` — walk, must end at `isWord` node.
   - `bool hasPrefix(String prefix)` — walk only.
   - `TrieNode? walk(String char, TrieNode current)` — used by the scanner DFS to step in lockstep.
3. `TrieLoader.load()`:
   - `final bytes = await rootBundle.load('assets/dictionary/turkish_words.txt.gz');`
   - `final decoded = GZipDecoder().decodeBytes(bytes.buffer.asUint8List());`
   - `final text = utf8.decode(decoded);`
   - For each non-empty line: `trie.insert(line.trim())`.
   - Time the build; log it.
4. `trieProvider`: `FutureProvider<Trie>` that runs `TrieLoader.load()`.

**Validation (`trie_test.dart`)**
- Insert `['ELMA','EL','EV']`, assert `contains('ELMA') && !contains('ELM') && hasPrefix('EL')`.
- Smoke test: load real asset in a `flutter test` integration-ish setup → assert `contains('SORU')` and `contains('KELİME')`.
- Build time logged < 500 ms on a midrange device.

**Definition of Done**
- [ ] Trie unit tests pass
- [ ] Real asset loads and contains spec example words
- [ ] `trieProvider` exposed and ready

---

### Phase 4 — Domain Models (Position, Tile, Grid)

**Goal:** immutable data primitives the rest of the engine builds on.

**Files**
- `lib/domain/models/position.dart`
- `lib/domain/models/tile.dart`
- `lib/domain/models/special_power.dart`
- `lib/domain/models/grid.dart`
- `lib/domain/models/word_match.dart`

**Steps**
1. `Position`: `final int row, col;` + `==`/`hashCode` + `Iterable<Position> neighbors8(int rows, int cols)` filtering bounds.
2. `SpecialPower` enum: `none, rowClear, areaBomb, colClear, mega` + helper `symbol()` and `static fromWordLength(int)` per spec table.
3. `Tile`: `final String letter; final SpecialPower power; final int id;` (id = stable identity for animation tracking).
4. `Grid`:
   - `final List<List<Tile?>> cells;`
   - `final int rows, cols;`
   - `Tile? at(Position p)`.
   - `Grid copyWith({Map<Position,Tile?>? changes})` for immutable updates.
   - `Iterable<Position> allPositions()`.

**Validation**
- Unit test `Position.neighbors8` returns exactly 8 in interior, 3 in corners, 5 on edges.
- `Grid.copyWith` returns a new instance (no shared rows).

**Definition of Done**
- [ ] All models compile, no Flutter imports
- [ ] Position neighbor tests pass

---

### Phase 5 — Word Scorer & Combo Detector

**Goal:** scoring math, including the substring combo from SOLUTIONS.md §6.

**Files**
- `lib/domain/scoring/word_scorer.dart`
- `lib/domain/scoring/combo_detector.dart`
- `test/word_scorer_test.dart`
- `test/combo_detector_test.dart`

**Steps**
1. `WordScorer.score(String word) → int`: sum `letterScores[ch]` after `trUpper`.
2. `ComboDetector(Trie trie)`:
   - `Set<String> findSubWords(String mainWord)`:
     - For `i in 0..L-3`, for `j in i+3..L`, take `sub = main[i..j]`.
     - If `trie.contains(sub)` and `sub != mainWord`, add to result.
   - Returns the **set** (HashSet dedup — SOLUTIONS §6).
3. `ComboResult { String main; Set<String> subs; int totalScore; }` — total = score(main) + sum of score(sub).

**Validation**
- `score('SORU')` = 7 (per spec example).
- Given a trie with `[ADANA, DANA, ANA, ADA]`, `findSubWords('ADANA')` returns `{DANA, ANA, ADA}`; combo total = 7+5+3+4 = 19 (assert exact).
- Given trie with `[SARI, ARI]`, `'SARI'` → `{ARI}`; total = 6+4 = 10 (matches spec example).
- `findSubWords('MASAL')` with trie `[MASAL,MASA,ASA,SAL]` → `{MASA,ASA,SAL}`.

**Definition of Done**
- [ ] All scoring tests pass with exact spec values

---

### Phase 6 — Letter Generator & Word Scanner (Trie-DFS)

**Goal:** find every valid word currently on the grid. **Per SOLUTIONS.md §2.**

**Files**
- `lib/domain/grid/letter_generator.dart`
- `lib/domain/grid/word_scanner.dart`
- `test/word_scanner_test.dart`

**Steps**
1. `LetterGenerator(Random rng)`: wraps `pickWeighted` from constants.
2. `WordScanner(Trie trie)`:
   - `List<WordMatch> scan(Grid grid)`:
     - For each cell, DFS up to length 12 (cap to bound runtime on 10×10).
     - Walk the Trie in lockstep — abort branch the moment `trie.walk(letter, currentNode) == null`.
     - Visited tracking: `Set<Position>` (do NOT mutate the grid; using a set avoids breaking immutability).
     - On `node.isWord`: emit `WordMatch(path: List<Position>, word: String)`. **Do not** flip `isWord` (need to reuse trie across scans); dedupe at the result level via `Set<String>` if requested.
   - `int countWordsBy(Grid grid)` → returns ALL matches (caller will pass through WordCounter for the displayed count).

**Validation**
- Hand-built 4×4 grid containing the literal word `KELİME` along a known path → scanner emits a `WordMatch` with that exact path.
- Empty/all-`A` grid → returns 0 matches (assuming `AAAA…` not in trie).
- Performance: `scan` on a 10×10 random grid completes in < 50 ms (debug build) on developer machine.

**Definition of Done**
- [ ] Path correctness test passes
- [ ] Performance budget met
- [ ] Deduplication confirmed

---

### Phase 7 — Non-Overlapping Word Counter (Greedy MIS)

**Goal:** the on-screen "available words" number. **Per SOLUTIONS.md §3.**

**Files**
- `lib/domain/grid/word_counter.dart`
- `test/word_counter_test.dart`

**Steps**
1. `WordCounter.count(List<WordMatch> matches) → int`:
   - Build conflict graph: vertex per match, edge when `match.path.toSet().intersection(other.path.toSet()).isNotEmpty`.
   - Loop while graph non-empty: pick vertex with **fewest edges** (ties broken by longest word, then alphabetical), add to independent set, remove it + all neighbors.
   - Return independent set size.

**Validation**
- Three matches with paths `[A,B,C]`, `[D,E,F]`, `[A,D,G]` → count = 2 (pick non-overlapping pair).
- Two matches sharing every cell → count = 1.
- Empty input → 0.

**Definition of Done**
- [ ] Greedy correctness on hand-crafted inputs
- [ ] Runs in `< 5 ms` on 200-match input

---

### Phase 8 — Grid Generator (WoSeCon)

**Goal:** generate a grid that **always** contains ≥1 valid word, no retry loops. **Per SOLUTIONS.md §4.**

**Files**
- `lib/domain/grid/grid_generator.dart`
- `test/grid_generator_test.dart`

**Steps**
1. `GridGenerator(Trie trie, LetterGenerator gen)`:
   - `Grid generate(int size, {int seedWords = 3, int? rngSeed})`:
     - **Phase 1 (Forward Seeding)**:
       - Pick `seedWords` random dictionary words sized 3–min(7, size). Use the trie's word list (cache a `List<String>` at trie-load time for sampling).
       - For each word: shuffle all `(row, col, direction)` triples (8 directions); try each — placement valid if all cells fit in bounds AND any pre-occupied cell already has the matching letter.
       - Lock placement.
     - **Phase 2 (Backtracking)**:
       - If a word can't be placed: pop the previous word, record its failed position, try the next position for it. On step-back, flush the failed-positions list of the word being retried (geometry changed).
       - Hard cap: if backtracking exceeds N=200 steps, restart the whole generator with a fresh sample of words.
     - **Phase 3 (Random Fill)**: every empty cell gets `LetterGenerator.pick()`.
   - After generation, run `WordScanner` to verify ≥1 word — else restart (defensive; should not happen).

**Validation**
- Run `generate(6)`, `generate(8)`, `generate(10)` 100 times each. Assert every result has `WordScanner.scan().isNotEmpty`.
- Reproducibility: same `rngSeed` → identical grid.
- Average generation time < 30 ms per call (10×10).

**Definition of Done**
- [ ] 100% solvable across 300 random runs
- [ ] Performance budget met
- [ ] Restart fallback wired

---

### Phase 9 — Gravity & Refill

**Goal:** when tiles are removed, those above fall and new ones spawn from the top.

**Files**
- `lib/domain/grid/gravity.dart`

**Steps**
1. `Grid applyGravity(Grid grid)`:
   - For each column, collect non-null tiles top-to-bottom, then place them at the bottom of the column (preserving order). Top cells become null.
2. `Grid refillTop(Grid grid, LetterGenerator gen)`:
   - Replace every null with a freshly-generated `Tile` (new id).
3. After `refillTop`, the next pipeline step (in Phase 14) re-runs `WordScanner`; if zero matches, the FSM enqueues a reshuffle.

**Validation**
- Unit test: hand-crafted column `[A, null, B, null]` → gravity → `[null, null, A, B]` → refill → no nulls.

**Definition of Done**
- [ ] Gravity preserves relative order
- [ ] Refill produces no nulls and uses weighted generator

---

### Phase 10 — Persistence Layer

**Goal:** username, gold, owned jokers, game history.

**Files**
- `lib/data/repositories/user_repository.dart`
- `lib/data/repositories/gold_repository.dart`
- `lib/data/repositories/game_history_repository.dart`
- `lib/data/models/game_record.dart`
- `lib/presentation/providers/{user,gold,history}_provider.dart`

**Steps**
1. **Hive init** in `main.dart`:
   ```dart
   await Hive.initFlutter();
   await Hive.openBox<Map>('history');
   ```
2. `UserRepository` (SharedPreferences key `username`).
3. `GoldRepository` (SharedPreferences keys `gold`, `owned_jokers` as JSON).
4. `GameRecord`: fields `id, dateMillis, gridSize, finalScore, wordCount, longestWord, durationSeconds`. `toMap` / `fromMap`.
5. `GameHistoryRepository.add(GameRecord r)` writes to the Hive box; `list()` returns newest-first.

**Validation**
- Round-trip: write a record, restart-simulate (close & reopen box in test), read it back identical.
- Username persists across `main()` invocations (manual: kill + relaunch app).

**Definition of Done**
- [ ] All three repos covered by unit tests
- [ ] No PII or secrets logged

---

### Phase 11 — UI Shell: Splash → Username → Home → Sub-screens

**Goal:** all navigation works; data plumbing in place. **Match the visual design in `project_helper/stitch_word_crush_mobile/`** — see Section 1.5 for tokens and per-screen folder mapping. Apply the 8 design adjustments listed in Section 1.5 (drop "Günün Kelimesi", drop "Ayarlar" tab, drop "Level Bazlı Hamle"/multiplier, use 6 spec jokers, etc.).

**Files**
- `lib/app.dart` (named routes or `MaterialApp.router`; named routes is simpler here)
- `lib/presentation/screens/{splash,username,home,new_game,score_table,market}_screen.dart`
- `lib/presentation/widgets/score_header.dart` (placeholder used by game screen later)

**Steps**
1. `SplashScreen`: watches `trieProvider`. Shows progress; on success, routes to `UsernameScreen` if `userRepository.username == null`, else `HomeScreen`.
2. `UsernameScreen`: text field + Continue button → save → push `HomeScreen`.
3. `HomeScreen`: shows username top-left (tap to edit → returns to `UsernameScreen`), three big buttons centered: Yeni Oyun / Skor Tablosu / Market.
4. `NewGameScreen`: two-step picker (grid size → moves) → push `GameScreen` with `GameConfig(difficulty)`.
5. `ScoreTableScreen`: top summary card (totals computed from history) + ListView of game cards.
6. `MarketScreen`: gold balance top-right; ListView of jokers with Buy buttons (disable when not enough gold or already owned for one-shot jokers).

**Validation**
- Full nav flow walked in an emulator GIF — no runtime errors.
- Killing & relaunching skips username screen.
- Buying a joker decrements gold and persists across restart.

**Definition of Done**
- [ ] Every screen renders, every button navigates
- [ ] Username edit flow works end to end
- [ ] Score table and market read live data

---

### Phase 12 — FSM, Commands, Action Manager

**Goal:** the safety scaffolding for cascades. **Per SOLUTIONS.md §5.**

**Files**
- `lib/domain/fsm/game_phase.dart`
- `lib/domain/commands/*.dart`
- `lib/domain/commands/action_manager.dart`

**Steps**
1. `enum GamePhase { waitingForInput, animatingSwipe, processingMatches, resolvingGravity, gameOver }`.
2. `sealed class GameCommand`. Subclasses:
   - `MatchTilesCommand(List<Position> path, ComboResult combo)`
   - `DetonateCommand(Position origin, SpecialPower power)`
   - `GravityCommand()`
   - `SpawnCommand()`
3. `ActionManager`:
   - `final Queue<GameCommand> _q = Queue();`
   - `Future<Grid> run(Grid initial, GameState state)`:
     - while `_q.isNotEmpty`: dequeue, dispatch by type, mutate grid, append any spawned commands to **back**.
   - Dispatch handlers call into `SpecialResolver` / `GravityHelper` / etc.
4. **Hard rule**: a global `bool isProcessing` flag (held in `GameNotifier`) blocks input while `run` is in flight.

**Validation**
- Unit test: enqueue `[Match, Detonate, Gravity, Spawn]`, drain → final grid has expected state. Order of side-effect logs matches input order.
- Concurrency probe: while `run` is active, attempting to enqueue input commands is ignored.

**Definition of Done**
- [ ] Sequential drain proven
- [ ] Input lock behaves

---

### Phase 13 — Power Resolvers

**Goal:** translate special powers into tile-removal sets. Spec §6/§9.

**Files**
- `lib/domain/powers/special_resolver.dart` — on-grid 4/5/6/7+ powers
- `lib/domain/powers/joker_resolver.dart` — 6 market jokers

**Steps**
1. `SpecialResolver.affectedTiles(Grid g, Position origin, SpecialPower p)`:
   - `rowClear` → all positions in `origin.row`
   - `areaBomb` → 3×3 around origin
   - `colClear` → all positions in `origin.col`
   - `mega` → 5×5 around origin (radius 2)
2. When `MatchTilesCommand` runs and the matched word's length triggers a special, the **last tile of the path** stays put with `power` set; only the other tiles are removed.
3. When a `MatchTilesCommand` later includes a tile that already has `power != none`, enqueue a corresponding `DetonateCommand` for it. Chain reactions are naturally handled by FIFO queue (SOLUTIONS §5).
4. `JokerResolver.apply(Grid g, JokerType t, {Position? targetA, Position? targetB})` → returns affected positions list / new grid.

**Validation**
- Unit tests for each affected-tiles helper on a 6×6 grid.
- Chain-reaction test: place a `mega` tile inside an `areaBomb`'s blast — both fire in queue order, no infinite loop, final tile set is the union.

**Definition of Done**
- [ ] All 4 specials and 6 jokers covered by unit tests
- [ ] Chain reaction proven without recursion

---

### Phase 14 — GameNotifier (Riverpod) — The Game Loop

**Goal:** wire everything together behind a single state.

**Files**
- `lib/presentation/providers/game_provider.dart`

**Steps**
1. Define `GameState`:
   ```dart
   class GameState {
     final Grid grid;
     final int score;
     final int movesLeft;
     final List<Position> currentSelection;   // path being drawn
     final String currentWord;                // trUpper of selection letters
     final int availableWordCount;
     final List<String> foundWords;
     final String longestWord;
     final DateTime startedAt;
     final GamePhase phase;
     final bool isProcessing;
   }
   ```
2. `GameNotifier extends Notifier<GameState>`:
   - `void startGame(Difficulty d)` — call `GridGenerator`, init counters, recompute available count.
   - `void onTileTouchStart(Position p)` / `onTileDrag(Position p)` — append to selection if `neighbors8`-valid + not visited.
   - `Future<void> onTileTouchEnd()`:
     - If `currentSelection.length < 3`: clear selection, no move spent? (Spec says any submission costs a move, including invalid; but a sub-3-letter selection is "geçersiz sayılır" — clarify with user during testing; default to **NOT** spending a move on under-length).
     - Build word via `trUpper`; if `trie.contains(word)`:
       - Compute combo score; enqueue `MatchTilesCommand` + chained `Detonate` for any specials on path.
       - After draining queue → run `WordScanner` → `WordCounter`. If count == 0 → enqueue reshuffle (call `Joker.shuffle` or regenerate).
       - Update `score`, `foundWords`, `longestWord`, `movesLeft -= 1`.
     - Else: clear selection, `movesLeft -= 1`.
     - If `movesLeft == 0`: persist `GameRecord`, set phase `gameOver`.
3. `useJoker(JokerType t, ...)` — same pattern, no move cost (jokers are paid in gold, not moves; spec doesn't say jokers consume a move — confirm with user).

**Validation**
- Widget-test: start a game, fake a known-word selection, assert score updates and move decrements.
- Test invalid word path: assert score unchanged, move decrements.
- Test moves-exhausted: assert `GameRecord` written and phase = `gameOver`.

**Definition of Done**
- [ ] Notifier orchestrates without leaking domain logic into UI
- [ ] Three core test cases pass

---

### Phase 15 — Game Screen UI

**Goal:** the actual playable screen — render grid, capture swipe, show overlays. **Reference design:** `project_helper/stitch_word_crush_mobile/oyun_alan/screen.png` (mockup) + `code.html` (Tailwind tokens). Render the score subscript on each tile (8 px, bottom-right) per design. Joker bar shows owned jokers only — no prices in-game (Adjustment #5 in Section 1.5).

**Files**
- `lib/presentation/screens/game_screen.dart`
- `lib/presentation/widgets/grid_view.dart`
- `lib/presentation/widgets/tile_widget.dart`
- `lib/presentation/widgets/selection_overlay.dart`
- `lib/presentation/widgets/joker_bar.dart`
- `lib/presentation/widgets/confirm_exit_dialog.dart`

**Steps**
1. **Layout** (top-to-bottom):
   - Header: score, moves left, available-word count, current word being formed.
   - Grid (square, max width = screen width - 16).
   - Joker bar (horizontal scroll, only owned jokers).
2. **Grid render** via `CustomPaint` for tiles + an overlay `CustomPaint` for the selection line.
3. **Touch handling** — apply SOLUTIONS.md §7:
   - `GestureDetector` with `onPanStart/Update/End`.
   - **Radial hit-test:** convert pointer position to grid coords; only register a cell when distance from cell center < `cellSize * 0.4` (dead zone at borders).
   - **Linear interpolation:** if last registered cell ≠ adjacent of new cell, interpolate intermediate cells along the line and add any that lie within radial threshold.
   - **Predictive snapping:** track last 3 pointer samples; project velocity ahead one cell width; if the projected cell + current selection forms a valid trie prefix, expand its hit radius to `cellSize * 0.55` for the next sample.
4. **Visual feedback**:
   - Selected tiles: scale 1.1 + glow.
   - Current word floats above selection path (like spec screenshot 2).
   - Valid word: `flutter_animate` shrink+pop; invalid: red flash + revert.
5. **Back button**: `WillPopScope` → `ConfirmExitDialog` (Evet/Hayır per spec §11).

**Validation (manual + GIF)**
- Use `mcp__claude-in-chrome__gif_creator` style or device screen recording to capture: a 6×6 game, draw a valid word, see it pop, see cascade, draw an invalid path, see revert, exit with confirm.
- Assert no jank during cascade (target 60 FPS in profile mode).

**Definition of Done**
- [ ] Smooth swipe input on emulator (no missed cells in slow drag)
- [ ] All header values update live
- [ ] Exit confirm dialog implemented per spec wording

---

### Phase 16 — Available-Word Counter UI Hookup & Reshuffle

**Goal:** live "Gridde Oluşturulabilir Kelime Sayısı" display + auto-reshuffle on zero.

**Steps**
1. After every drained `ActionManager.run`, `GameNotifier` calls `WordScanner.scan + WordCounter.count` and updates `availableWordCount`.
2. If 0: enqueue `JokerResolver.apply(JokerType.shuffleAll, ...)`; if **after** shuffle still 0, fall back to `GridGenerator.generate(currentSize)` to fully replace the grid.
3. Header widget binds to `availableWordCount`.

**Validation**
- Set up a deterministic grid where the next match leaves 0 valid words; assert reshuffle fires and final state has ≥1 word again.

**Definition of Done**
- [ ] Reshuffle path proven by test
- [ ] Counter never displays 0 after a settled state

---

### Phase 17 — Score Table Aggregations

**Goal:** Skor Tablosu summary card per spec §3. **Reference design:** `project_helper/stitch_word_crush_mobile/skor_tablosu/`. Apply Adjustments #6, #7, #8 from Section 1.5 — restrict grid pills to 6×6/8×8/10×10, add the 3 missing summary fields (Avg Score, Total Words, Longest Word), and add Word Count + Longest Word chips to each game card.

**Steps**
1. `historyProvider` exposes `List<GameRecord>` (newest first).
2. Compute summary:
   - total games = list.length
   - high score = max(finalScore)
   - avg score = mean(finalScore) rounded
   - total words = sum(wordCount)
   - longest word = the one with max length across all records
   - total time = sum(durationSeconds) → format `H saat M dakika`
3. List item card per spec layout.

**Validation**
- Unit test summary aggregation on a fixture list.
- After playing 2 games end-to-end, both appear in the table newest-first with correct stats.

**Definition of Done**
- [ ] Summary card matches spec example formatting
- [ ] Order is newest-first

---

### Phase 18 — Polish

**Goal:** final layer of UX.

**Steps**
1. Theme: rounded tiles, warm wood/letter look (reference spec screenshots).
2. Sound? — out of scope unless user requests.
3. Localization: app text in **Turkish** (per spec). Centralize strings in a single `strings.dart`.
4. Joker animations — short `flutter_animate` sequences.
5. Profile & test on a physical device (presentation requirement).

**Validation**
- Final demo recording: full nav + game + market purchase + score table.

**Definition of Done**
- [ ] No `TODO`/`FIXME` left in committed code
- [ ] Runs cleanly on Android emulator AND a physical device
- [ ] Screen-recording demo saved to `project_helper/demo.mp4`

---

## 6. Testing Strategy Summary

| Layer | Tool | Coverage target |
|---|---|---|
| `core/`, `domain/` | `flutter_test` (pure Dart) | high — every algorithm has at least one happy + one edge case |
| `data/` repositories | `flutter_test` with in-memory Hive / mock SharedPreferences | round-trip tests |
| `presentation/` providers | `flutter_test` + `ProviderContainer` | core game-loop transitions |
| Widget rendering | `flutter_test` widget tests | smoke only — main work happens via manual emulator runs |
| End-to-end | manual emulator recording | once per phase + final demo |

Run all unit tests with `flutter test` before merging each phase.

---

## 7. Risks & Gotchas

1. **Zemberek over-generation** — generating every possible inflection inflates the dictionary with rare forms players will never recognize. Tune the morpheme combinations conservatively in Phase 1.
2. **Turkish locale bugs** — any `toLowerCase()`/`toUpperCase()` call without `trLower/trUpper` will silently corrupt `İ/ı` words. Add a custom lint or grep check in CI.
3. **WoSeCon infinite loops** — without the 200-step backtracking cap (Phase 8), pathological seed-word picks can hang. The cap + restart guarantees liveness.
4. **State during cascade** — never let UI poll `grid` mid-cascade; bind to the immutable `GameState` after `ActionManager.run` completes. The `isProcessing` flag is the gate.
5. **Combo scoring inflation** — same sub-word found twice via different start indices must score once. The `Set<String>` in `ComboDetector` enforces this.
6. **Asset size** — keep `turkish_words.txt.gz` under 800 KB or APK bloat becomes a problem.

---

## 8. Quick Reference — Where Each SOLUTIONS.md Item Lives

| SOLUTIONS § | Implemented in phase | Files |
|---|---|---|
| §1 Dictionary + tr-TR | Phase 1, Phase 2, Phase 3 | `dictionary_builder/*`, `core/locale/turkish_locale.dart`, `data/trie/*` |
| §2 Trie-DFS scan | Phase 6 | `domain/grid/word_scanner.dart` |
| §3 Greedy non-overlap count | Phase 7 | `domain/grid/word_counter.dart` |
| §4 WoSeCon generation | Phase 8 | `domain/grid/grid_generator.dart` |
| §5 Command + FSM | Phase 12 | `domain/commands/*`, `domain/fsm/*` |
| §6 Combo substring | Phase 5 | `domain/scoring/combo_detector.dart` |
| §7 Swipe accuracy | Phase 15 | `presentation/widgets/grid_view.dart` |

---

## 9. Phase Completion Tracker (fill in as you build)

- [ ] Phase 0 — Bootstrap
- [ ] Phase 1 — Dictionary pre-build
- [ ] Phase 2 — Constants + locale
- [ ] Phase 3 — Trie + loader
- [ ] Phase 4 — Domain models
- [ ] Phase 5 — Scorer + combo
- [ ] Phase 6 — Letter gen + scanner
- [ ] Phase 7 — Word counter
- [ ] Phase 8 — Grid generator
- [ ] Phase 9 — Gravity + refill
- [ ] Phase 10 — Persistence
- [ ] Phase 11 — UI shell
- [ ] Phase 12 — FSM + commands
- [ ] Phase 13 — Power resolvers
- [ ] Phase 14 — GameNotifier
- [ ] Phase 15 — Game screen UI
- [ ] Phase 16 — Available count + reshuffle
- [ ] Phase 17 — Score table
- [ ] Phase 18 — Polish + demo
