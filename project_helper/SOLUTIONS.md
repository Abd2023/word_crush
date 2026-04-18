# Word Crush - Solutions

---

## Solution 1: Turkish Dictionary & The "i" Problem

### Dictionary Strategy: Pre-Computed Frequency Trie
- Do NOT use root-only lists (too frustrating) or exhaustive inflection lists (too much memory).
- Do NOT run a live NLP engine on mobile (too slow, drains battery).
- **Use Zemberek NLP library (Java) as an OFFLINE pre-build tool** to generate all valid inflected forms from root words.
- Cross-reference generated words against frequency tables (e.g., `wordfreq` Python library) to keep only commonly-used words.
- Serialize the final word list into a binary Trie and bundle it into the app at compile time.

**Word list sources:**
- `wordfreq` Python library — massive frequency tables
- GitHub repositories with ~63,840 curated Turkish words
- Official Turkish government dictionary dataset — 92,407 words

### The Turkish "i" Fix
Turkish has 4 distinct letters: `I/ı` (dotless) and `İ/i` (dotted). Standard `toLowerCase()` breaks everything.

**Fix per framework:**

| Framework | WRONG | CORRECT |
|-----------|-------|---------|
| Java / Android | `str.toLowerCase()` | `str.toLowerCase(Locale.forLanguageTag("tr-TR"))` |
| C# / Unity | `str.ToLower()` | `str.ToLowerInvariant()` or set `CultureInfo("tr-TR")` globally |
| Dart / Flutter | `str.toLowerCase()` | Custom Unicode mapping utility for Turkish chars |

**Rule:** Set the locale to `tr-TR` globally at app initialization so ALL string operations respect Turkish rules automatically.

---

## Solution 2: Grid Word Scanning — Trie-Optimized DFS

### The Problem
Naive DFS from every cell = `O(N² × 8^L)` — millions of dead-end paths, unplayable on mobile.

### The Solution: Trie + DFS with Prefix Pruning
1. Load the pre-computed Turkish dictionary as a **Trie** into memory at game startup.
2. For each cell on the grid, start a DFS and **simultaneously walk the Trie**.
3. At each step, check if the current letter sequence is a valid Trie prefix.
4. **If no prefix exists → kill that entire branch immediately.** This is the key optimization — it prunes millions of impossible paths.
5. Mark cells as visited during recursion (swap char to `#`), restore on backtrack.
6. When a Trie node has `isWord = true`, add to results and toggle the flag to `false` to prevent counting the same word via different paths.

### Performance

| Algorithm | Pruning | Mobile Performance |
|-----------|---------|-------------------|
| Naive DFS + HashSet | None | Unplayable lag |
| BFS + Binary Search | None | Heavy stuttering |
| **Trie-Optimized DFS** | **Aggressive prefix pruning** | **60 FPS, smooth** |

The Trie restricts processing to only paths that could form real Turkish words. Result: linear relative to valid prefixes.

---

## Solution 3: Non-Overlapping Word Count (NP-Hard → Greedy)

### The Problem
Finding the maximum set of words sharing no cells = Maximum Independent Set = NP-hard. Exact solution is impossible in real-time.

### The Solution: Minimum Degree Greedy Heuristic (Vertex of Least Degree)
1. Run the Trie-DFS scan to find all valid words on the grid.
2. Build a **conflict graph**: each word = vertex, edge between words that share any cell.
3. Repeat until graph is empty:
   - Pick the word with the **fewest conflicts** (least edges).
   - Add it to the independent set.
   - Remove it AND all its neighbors from the graph.
4. The size of the independent set = displayed word count.

**Why this heuristic works well:** By always picking the least-conflicting word, it minimizes "collateral damage" — preserving the most remaining options. Accuracy is ~90-95% of the true maximum.

**Complexity:** `O(V + E)` — runs in a fraction of a millisecond.

| Strategy | Complexity | Accuracy | Viable? |
|----------|-----------|----------|---------|
| Exact brute force | Exponential | 100% | NO (will crash) |
| **Vertex of Least Degree** | **O(V + E)** | **~90-95%** | **YES (recommended)** |
| Luby's Algorithm | O(log n) parallel | High | Needs multithreading |

---

## Solution 4: Grid Generation with Guaranteed Words

### The Problem
Random grid + validate + retry = can take thousands of retries. Unacceptable.

### The Solution: WoSeCon Algorithm (Word Search Construction)
A two-phase deterministic approach: **Forward Allocation + Backtracking.**

**Phase 1 — Forward Seeding:**
1. Pick a random word from the dictionary (scaled to difficulty).
2. Use a `Random-Locator` (shuffled list of all grid coordinates) to find a placement.
3. Validate: word fits within grid bounds, and any intersecting cells share the same character.
4. If valid → lock the word in. Move to next word.

**Phase 2 — Backward Resolution (Backtracking):**
1. If a word can't fit anywhere → retract the previously placed word.
2. Record the failed coordinate in a "tested locations" memory list.
3. Try a new position for the retracted word.
4. When stepping backward, flush the failed word's tested locations (because the geometry changed).

**Phase 3 — Fill remaining cells:**
- After planting a safety threshold of words (e.g., 3 guaranteed words), fill all empty cells with **frequency-weighted random Turkish letters**.

**Result:** Grid always has valid words. No retry loops. Looks natural because remaining cells follow Turkish letter frequency distribution.

| Phase | Action | If Conflict |
|-------|--------|------------|
| Forward Seeding | Plant word, validate bounds & intersections | Move to next word |
| Collision | Halt forward | Switch to backtracking |
| Backtracking | Remove previous word, record failed position | Try new position |
| State Reset | Flush future memory | Resume forward seeding |

---

## Solution 5: Power Chain Reactions — Command Pattern + FSM

### The Problem
Power A destroys a tile containing Power B → Power B fires while Power A is mid-execution → crash / infinite loop / corrupted state.

### The Solution: Two architectural patterns working together.

### Part A: Command Pattern with FIFO Queue
- **Never execute actions immediately.** Wrap every action as a Command object:
  - `MatchTilesCommand`
  - `DetonateBombCommand`
  - `ApplyGravityCommand`
  - `SpawnNewTilesCommand`
- Push all Commands into a **FIFO queue**.
- An `ActionManager` processes them **one at a time, sequentially**.
- If `DetonateBombCommand` hits another power tile → it creates a NEW `DetonateBombCommand` and pushes it to the **back** of the queue.
- The primary explosion finishes completely before the secondary one even starts.

### Part B: Finite State Machine (FSM)
Define strict game states:
- `WaitingForInput` → player can swipe
- `AnimatingSwipe` → swipe animation playing
- `ProcessingMatches` → evaluating word + powers
- `ResolvingGravity` → letters falling

**Critical rule:** A global `isProcessing` flag **blocks ALL touch input** while the queue is being processed. Player cannot interfere during cascades.

**Flow:** Valid swipe → FSM enters `ProcessingMatches` → Command queue processes all effects → queue empty → run Trie-DFS safety check → FSM returns to `WaitingForInput`.

| Component | Prevents |
|-----------|----------|
| Command Objects | Unpredictable callback execution |
| FIFO Queue | Infinite recursive explosion loops |
| FSM | Overlapping mechanics / input during animation |
| Processing Lock | Player touching grid during cascade |

---

## Solution 6: Combo Sub-Word Detection

### Decision: Contiguous Substrings (based on spec examples)
The examples (ADANA → ADANA, DANA, ANA, ADA) are all contiguous substrings, not subsequences. Use contiguous substring detection.

### The Solution: Trie-based Substring Scan
For a word of length L, extract all substrings of length 3 to L-1:
```
For each start position i (0 to L-3):
  For each end position j (i+3 to L):
    Check substring [i..j] against the Trie
    If isWord → add to results HashSet
```

**Complexity:** `O(L²)` per word — perfectly fast since L is rarely > 10.

### Advanced Option: Aho-Corasick with Suffix Links
- Augment the Trie with **suffix links** (like Aho-Corasick automaton).
- As you parse the main word through the Trie, follow suffix links to instantly find all nested valid words in `O(L)` time.
- Overkill for our word lengths, but elegant.

### Duplicate Prevention
Use a **HashSet** for the results. "ANA" appearing at two positions in a word only counts once. This prevents score inflation.

---

## Solution 7: Swipe Accuracy on Small Grid Cells

### The Solution: Three techniques combined.

### Technique 1: Radial Distance Hit-Testing
- Do NOT use bounding box collision.
- For each touch point `(X, Y)`, calculate the **Euclidean distance** to the **center** of every nearby cell.
- Only select a cell if the touch is within a **tight inner radius** of its center.
- This creates a dead-zone at cell borders that filters out accidental touches.

### Technique 2: Linear Interpolation for Skipped Cells
- If the finger jumps from cell A directly to cell C in one frame (skipping B):
  - Check if B lies on the straight line between A and C.
  - If yes → auto-insert B into the selection buffer.
- Fixes dropped inputs from fast swipes or low touch polling rates.

### Technique 3: Predictive Snapping
- Track swipe velocity and angle over recent frames.
- Project a "cone of intent" ahead of the finger.
- If the trajectory aligns with a valid word path in the Trie, **slightly enlarge the next cell's hit area** to magnetically guide the finger.
- The player feels precise and fluid without knowing the system is helping.

| Technique | What It Fixes |
|-----------|--------------|
| Radial distance | Accidental diagonal touches |
| Interpolation | Skipped letters during fast swipes |
| Predictive snapping | Guides finger toward valid words |

---

## Implementation Order

```
1. Turkish dictionary (Zemberek pre-build + Trie) ← everything depends on this
2. Grid word scanning (Trie-DFS)                  ← core gameplay loop
3. Grid generation (WoSeCon backtracking)          ← game can't start without it
4. Swipe mechanics (radial + interpolation)        ← game is unplayable without it
5. Power chain reactions (Command + FSM)           ← needed for special powers
6. Non-overlapping word count (greedy heuristic)   ← UI display requirement
7. Combo sub-words (substring Trie scan)           ← scoring enhancement
```
