package com.wordcrush.dict;

import zemberek.core.turkish.PrimaryPos;
import zemberek.morphology.TurkishMorphology;
import zemberek.morphology.generator.WordGenerator;
import zemberek.morphology.lexicon.DictionaryItem;
import zemberek.morphology.lexicon.RootLexicon;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;

public class ZemberekExpander {

    private static final Locale TR = new Locale("tr", "TR");
    private static final java.util.regex.Pattern TR_LETTERS = java.util.regex.Pattern.compile("^[a-zçğıöşü]+$");

    private static boolean isCleanTurkish(String s) {
        return s != null && !s.isEmpty() && TR_LETTERS.matcher(s).matches();
    }

    private static final String[][] NOUN_MORPHEMES = {
            {},
            {"A3pl"},
            {"P1sg"},
            {"P2sg"},
            {"P3sg"},
            {"Acc"},
            {"Gen"},
    };

    private static final String[][] VERB_MORPHEMES = {
            {"Prog1", "A3sg"},
            {"Past", "A3sg"},
            {"Fut", "A3sg"},
    };

    static class ExpansionResult {
        final Map<String, Set<String>> lemmaToSurfaces = new HashMap<>();
        final List<String> roots = new ArrayList<>();

        int surfaceCount() {
            Set<String> all = new HashSet<>();
            for (Set<String> s : lemmaToSurfaces.values()) all.addAll(s);
            return all.size();
        }
    }

    public static ExpansionResult expand(TurkishMorphology morphology) {
        ExpansionResult out = new ExpansionResult();
        WordGenerator generator = morphology.getWordGenerator();
        RootLexicon lexicon = morphology.getLexicon();

        for (DictionaryItem item : lexicon) {
            if (item.isUnknown()) continue;
            String lemma = item.lemma == null ? null : item.lemma.toLowerCase(TR);
            if (lemma == null || lemma.length() < 2) continue;
            if (!isCleanTurkish(lemma)) continue;

            out.roots.add(lemma);
            Set<String> surfaces = out.lemmaToSurfaces.computeIfAbsent(lemma, k -> new HashSet<>());
            surfaces.add(lemma);

            String[][] morphemeSets = pickMorphemeSets(item.primaryPos);
            for (String[] morphemes : morphemeSets) {
                try {
                    List<WordGenerator.Result> results = generator.generate(item, morphemes);
                    for (WordGenerator.Result r : results) {
                        if (r.surface == null) continue;
                        String s = r.surface.toLowerCase(TR);
                        if (isCleanTurkish(s)) surfaces.add(s);
                    }
                } catch (Exception ignored) {
                }
            }
        }
        return out;
    }

    private static String[][] pickMorphemeSets(PrimaryPos pos) {
        if (pos == PrimaryPos.Verb) return VERB_MORPHEMES;
        return NOUN_MORPHEMES;
    }
}
