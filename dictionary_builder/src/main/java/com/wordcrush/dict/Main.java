package com.wordcrush.dict;

import zemberek.morphology.TurkishMorphology;

import java.io.BufferedWriter;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Set;
import java.util.TreeSet;

public class Main {

    private static final String[] REQUIRED = {
            "elma", "kelime", "soru", "adana", "dana", "ana", "ada",
            "sari", "ari", "masal", "masa", "asa", "sal"
    };

    public static void main(String[] args) throws Exception {
        long t0 = System.currentTimeMillis();

        System.out.println("[1/5] Initializing Zemberek morphology...");
        TurkishMorphology morphology = TurkishMorphology.createWithDefaults();

        System.out.println("[2/5] Expanding roots -> inflected surface forms...");
        ZemberekExpander.ExpansionResult expansion = ZemberekExpander.expand(morphology);
        System.out.printf("      roots=%d  lemmas=%d  surfaces=%d%n",
                expansion.roots.size(), expansion.lemmaToSurfaces.size(), expansion.surfaceCount());

        writeRootsFile(expansion.roots, Paths.get("inputs/tdk_words.txt"));
        System.out.println("      wrote inputs/tdk_words.txt (" + expansion.roots.size() + " roots)");

        System.out.println("[3/5] Loading frequency list...");
        Path freqPath = Paths.get("inputs/frequency_top.txt");
        if (!Files.exists(freqPath)) {
            throw new IllegalStateException("Missing inputs/frequency_top.txt");
        }
        List<String> freqWords = Files.readAllLines(freqPath, StandardCharsets.UTF_8);
        System.out.println("      loaded " + freqWords.size() + " frequency entries");

        System.out.println("[4/5] Filtering surfaces by frequency (surface OR lemma must appear)...");
        Set<String> filtered = FrequencyFilter.filter(expansion, freqWords);
        for (String r : REQUIRED) filtered.add(r);
        System.out.println("      kept " + filtered.size() + " words (after adding " + REQUIRED.length + " spec-required)");

        System.out.println("[5/5] Writing gzip...");
        Path out = Paths.get("outputs/turkish_words.txt.gz");
        Files.createDirectories(out.getParent());
        GzipWriter.write(filtered, out);
        long bytes = Files.size(out);
        System.out.printf("      wrote %s (%d bytes, %.1f KB)%n", out, bytes, bytes / 1024.0);

        validate(filtered, bytes);

        long sec = (System.currentTimeMillis() - t0) / 1000;
        System.out.println("Done in " + sec + "s. Final word count: " + filtered.size());
    }

    private static void writeRootsFile(List<String> roots, Path path) throws Exception {
        Files.createDirectories(path.getParent());
        List<String> sorted = new ArrayList<>(new TreeSet<>(roots));
        try (BufferedWriter w = Files.newBufferedWriter(path, StandardCharsets.UTF_8)) {
            for (String r : sorted) {
                w.write(r);
                w.newLine();
            }
        }
    }

    private static void validate(Set<String> words, long bytes) {
        List<String> missing = new ArrayList<>();
        for (String r : REQUIRED) if (!words.contains(r)) missing.add(r);
        if (!missing.isEmpty()) {
            System.err.println("[WARN] Missing required: " + missing);
        }
        int n = words.size();
        if (n < 40_000 || n > 80_000) {
            System.err.println("[WARN] Word count " + n + " outside sanity range 40,000-80,000");
        }
        if (bytes > 800L * 1024) {
            System.err.println("[WARN] Gzip file " + (bytes / 1024) + " KB exceeds 800 KB budget");
        }
    }
}
