# Word Crush - Hard Problems for Research

## Project Brief

**Word Crush** is a Turkish-language mobile word game (university project, deadline 01.05.2026). The player interacts with a 2D grid of letters (6x6, 8x8, or 10x10) by swiping across adjacent cells (8 directions) to form valid Turkish words. When a valid word is formed, those letters are removed, letters above fall down (gravity), and new letters fill from the top. The player has a limited number of moves (15/20/25) and tries to maximize their score.

### Core Mechanics
- **Grid**: NxN grid filled with Turkish letters based on frequency distribution
- **Word selection**: Swipe across adjacent cells (8-directional), minimum 3 letters, no cell reuse
- **Validation**: Formed word is checked against a Turkish dictionary. Valid = letters explode. Invalid = letters reset. Both cost 1 move.
- **Scoring**: Each Turkish letter has a specific point value (e.g., A=1, J=10, Ğ=8)
- **Special powers**: 4-letter word = row clear, 5 = area blast, 6 = column clear, 7+ = mega blast. Power is placed on the last letter's cell as a special tile. When that tile is used in a future word, the power activates.
- **Combo**: If a valid word contains valid sub-words (contiguous substrings, 3+ letters, in order), each sub-word's points are added too.
- **Jokers**: Purchasable from market with in-game gold. 6 types: Fish (random destroy), Wheel (row+column clear), Lollipop (destroy 1 cell), Free Swap (swap 2 adjacent letters), Shuffle (randomize grid), Party (destroy all + regenerate).
- **Grid safety rule**: The grid must ALWAYS contain at least 1 valid word. After every move, the system checks and regenerates if needed.
- **Word count display**: The number of non-overlapping (no shared letters) valid words currently possible on the grid is shown to the player.
- **Score history**: Full game history with stats (per-game and aggregate).

### Tech Constraints
- Must be mobile (Android or iOS), any language/framework allowed
- Demo on emulator or real phone only (no web/desktop)
- Turkish language only (with special chars: ç, ğ, ı, İ, ö, ş, ü)

---

## Hard Problems

### Problem 1: Turkish Dictionary Acquisition & The Turkish "i" Problem

**What**: The game needs a complete Turkish word list for validation. Turkish is agglutinative — a single root like "ev" (house) generates hundreds of forms: "evler", "evlerin", "evlerine", "evlerinden", etc. We need to decide: do we accept only root words, or also inflected forms? Root-only makes the game too hard; full inflection makes the dictionary massive.

**Why it's hard**: TDK (official Turkish language authority) doesn't provide a downloadable word list. Community lists vary in quality and completeness. Additionally, Turkish has a critical locale bug: it has TWO distinct "i" letters — `I/ı` (dotless) and `İ/i` (dotted). Standard `toUpperCase()`/`toLowerCase()` in Java/Kotlin/Dart defaults to English locale and will convert `i → I` instead of `i → İ`, silently breaking every dictionary lookup that involves the letter "i".

**Research needed**: 
- Best available Turkish word list sources (open-source, comprehensive, properly encoded)
- Recommended approach for handling Turkish locale in string operations per framework (Flutter/Kotlin/React Native)
- Optimal data structure for dictionary storage and lookup on mobile (Trie vs SQLite vs in-memory HashSet — considering 100k+ words)

---

### Problem 2: Grid Word Scanning Algorithm (Performance Critical)

**What**: After every single move, the system must scan the entire grid to find ALL valid words that can be formed by following adjacent cells (8-directional, no cell reuse). This is needed for: (a) displaying the "available word count", (b) checking if at least 1 word remains, (c) potentially triggering grid regeneration.

**Why it's hard**: This is a DFS/BFS problem starting from every cell, exploring all 8 directions, up to max word length. Naive complexity is `O(N² × 8^L)` where N is grid size and L is max word length. On a 10x10 grid, this explodes. It must run after EVERY move without visible lag on a mobile device. The algorithm also needs to check each path against the dictionary — without prefix pruning, it will explore millions of dead-end paths.

**Research needed**:
- Best algorithm for word search on a letter grid (Trie-based DFS with prefix pruning)
- Performance benchmarks: can a Trie with 100k+ Turkish words fit in mobile memory and respond in <100ms per full grid scan?
- Any existing implementations or libraries for this exact problem (Boggle solvers adapted for Turkish)

---

### Problem 3: Non-Overlapping Word Count (NP-Hard)

**What**: The spec requires displaying how many words can be formed on the grid such that **no two words share any letter cell**. This is repeated twice in the spec (sections 8 and 9), emphasizing its importance.

**Why it's hard**: This is a **Maximum Independent Set problem** on a conflict graph (where words are nodes and edges connect words that share cells). Maximum Independent Set is NP-hard in general. For a 10x10 grid with potentially hundreds of valid words, exact computation is infeasible in real-time.

**Research needed**:
- Practical approximation algorithms for maximum independent set on this type of graph
- Is there a greedy heuristic that gives good-enough results? (e.g., pick shortest words first to minimize cell usage, or pick words with least conflicts)
- Could we simplify: instead of true maximum independent set, use a greedy "find words one by one, marking cells as used"? Would this satisfy the spec?

---

### Problem 4: Grid Generation with Guaranteed Valid Words

**What**: When the grid is first created, and after every move when new letters fall in, the grid MUST contain at least 1 valid Turkish word formable via adjacent cells. If not, the system must regenerate using "rule-based letter generation" (not pure random).

**Why it's hard**: Naive approach — generate random grid, scan for words, retry if none — could take hundreds of retries, causing visible delay. The smarter approach (plant a known word into the grid first, then fill the rest randomly) requires: picking a word from the dictionary, finding a valid path on the grid for that word, placing those letters, then filling the rest with frequency-weighted random letters. This "word planting" itself is non-trivial on arbitrary grid states (especially after gravity drops, where only the top rows are empty).

**Research needed**:
- Best algorithm for "seeding" a grid with at least one guaranteed word
- How to handle post-gravity regeneration (only top cells are new — can we guarantee a word exists using a mix of old and new letters?)
- Fallback strategy: if after N retries no valid grid is found, should we shuffle the entire grid?

---

### Problem 5: Special Power Chain Reactions & Interactions

**What**: When a 4+ letter word is formed, the last cell gets a special power tile. When that tile is later used in a word, the power activates (row clear / area blast / column clear / mega blast). The spec does NOT define what happens when:
- A power activation destroys another power tile → does that trigger too?
- A word contains multiple power tiles → activation order?
- A joker (e.g., Lollipop or Wheel) destroys a power tile → does the power activate?
- A Mega Blast (5x5 area) on a 6x6 grid clears 25/36 cells → massive regeneration

**Why it's hard**: Without defined rules, chain reactions can cause infinite loops (power A triggers power B which triggers power A). Even without loops, cascading effects require careful sequencing: destroy → activate powers → gravity → fill new letters → check for words → repeat? This is similar to Candy Crush's cascade system, which is notoriously complex to implement correctly.

**Research needed**:
- How do similar games (Candy Crush, Bejeweled) handle power chain reactions?
- Recommended design pattern for sequential effect resolution (queue-based? stack-based?)
- Should we cap chain depth to prevent infinite loops?
- Animation sequencing architecture for cascading effects on mobile

---

### Problem 6: Combo Sub-Word Detection — Substring vs Subsequence Ambiguity

**What**: When a player forms a word like "ADANA", the system must find all valid sub-words within it. The spec says sub-words must follow "ana kelimenin harf sirasina gore" (the letter order of the main word). The examples given are: ADANA → {ADANA, DANA, ANA, ADA}. These are all **contiguous substrings**. But "ADA" from "ADANA" uses positions 1,2,3 — while "ANA" uses positions 3,4,5. The spec also lists them together, suggesting contiguous substrings.

**Why it's hard**: If contiguous substrings: a word of length L has `O(L²)` substrings to check. If subsequences: it's `O(2^L)`. The spec examples suggest substrings, but the wording is ambiguous. Additionally, duplicate substrings (e.g., "ANA" appears twice in "BANANA") should only count once per the spec's "no duplicate" rule. The combo scoring also adds ALL sub-word points on top of the main word, which can make long words extremely overpowered without balance.

**Research needed**:
- Confirm: contiguous substrings only (based on examples) — and design the algorithm accordingly
- Efficient algorithm: for each valid word, extract all substrings of length 3+, check each against dictionary, deduplicate
- Should this use the same Trie as the main dictionary for O(1) prefix checks?

---

### Problem 7: Swipe Gesture Accuracy on Small Grid Cells

**What**: On a 10x10 grid displayed on a phone screen (~5-6 inches), each cell is roughly 8-10mm. The player must swipe diagonally across these tiny cells to select letters. The system must determine in real-time which cell the finger is over, validate adjacency, prevent re-selection, and provide instant visual feedback.

**Why it's hard**: Touch coordinates are imprecise (especially on budget phones). Diagonal movement between two cells passes through other cells — the system might register unintended intermediate cells. Fast swipes skip cells entirely. The difference between "swiping diagonally" and "swiping right then down" is a few millimeters at this scale. Standard gesture detectors are not built for grid-cell-level precision.

**Research needed**:
- Best practices for grid-based swipe detection in mobile games
- Cell hit-testing strategies: center-point proximity vs bounding box
- How to handle "skipped" cells during fast swipes (auto-fill intermediate cells? reject?)
- Framework-specific: Flutter GestureDetector vs Kotlin touch events vs React Native PanResponder for this use case

---

## Summary Table

| # | Problem | Core Difficulty | Impact |
|---|---------|----------------|--------|
| 1 | Turkish dictionary & locale | Data acquisition + locale bug | Blocks all word validation |
| 2 | Grid word scanning | O(N² × 8^L) on every move | Blocks gameplay if slow |
| 3 | Non-overlapping word count | NP-hard (Max Independent Set) | Required by spec, needs approximation |
| 4 | Grid generation guarantee | Must always have ≥1 word | Blocks game start and every move |
| 5 | Power chain reactions | Undefined cascading behavior | Can cause infinite loops |
| 6 | Combo sub-word detection | Ambiguous spec + performance | Affects scoring correctness |
| 7 | Swipe accuracy on small cells | Hardware/UX precision limit | Affects playability |
