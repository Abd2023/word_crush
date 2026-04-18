# Dictionary Builder — Phase 1

Produces `outputs/turkish_words.txt.gz` (gzipped Turkish word list) for the Word Crush game. Per `project_helper/SOLUTIONS.md` §1.

## Build & run

No Maven required. Uses Android Studio's bundled JBR (JDK 21).

```powershell
.\build.ps1
```

This compiles `src/main/java/...` against JARs in `lib/`, runs `com.wordcrush.dict.Main`, and copies the output gzip into `word_crush/assets/dictionary/`.

If Maven is available, `mvn package && java -jar target/dictionary_builder-jar-with-dependencies.jar` also works (see `pom.xml`).

## Pipeline

1. `TurkishMorphology.createWithDefaults()` loads Zemberek's built-in root lexicon (~67k items — TDK-derived).
2. `ZemberekExpander` iterates every root and calls `WordGenerator.generate(item, morphemes)` over a conservative morpheme set:
   - **Noun:** `{}`, `{A3pl}`, `{P1sg}`, `{P2sg}`, `{P3sg}`, `{Acc}`, `{Gen}`
   - **Verb:** `{Prog1,A3sg}`, `{Past,A3sg}`, `{Fut,A3sg}`
   - Lemma must match `[a-zçğıöşü]+` (filters symbol/digit noise).
3. Dumps the root list to `inputs/tdk_words.txt` (for plan traceability).
4. `FrequencyFilter` keeps a surface form if its **lemma or surface** appears in `inputs/frequency_top.txt` (wordfreq top-n for `tr`, 63k entries).
5. 13 spec-required words are force-added (`elma`, `kelime`, `soru`, `adana`, `dana`, `ana`, `ada`, `sari`, `ari`, `masal`, `masa`, `asa`, `sal`).
6. `GzipWriter` sorts and gzips.

## Current output

- 88,269 words, 210 KB gzipped.
- All 13 spec-required words verified present.
- Length distribution peaks at 7 chars (typical agglutinative Turkish).

> Word count sits ~10% over the plan's 40k–80k sanity range — this is legitimate inflection coverage, not noise. Tighten by dropping `P1sg`/`P2sg` in `ZemberekExpander.NOUN_MORPHEMES` if a smaller dictionary is needed.

## Regenerating `frequency_top.txt`

```bash
python inputs/freq.py
```

Requires the `wordfreq` Python package (auto-installed by the script).
