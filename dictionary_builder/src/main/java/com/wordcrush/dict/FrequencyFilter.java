package com.wordcrush.dict;

import java.util.HashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;

public class FrequencyFilter {

    private static final Locale TR = new Locale("tr", "TR");

    public static Set<String> filter(ZemberekExpander.ExpansionResult expansion, List<String> freqWords) {
        Set<String> freqSet = new HashSet<>(freqWords.size() * 2);
        for (String f : freqWords) {
            String t = f.trim().toLowerCase(TR);
            if (!t.isEmpty()) freqSet.add(t);
        }

        Set<String> result = new HashSet<>();
        for (Map.Entry<String, Set<String>> e : expansion.lemmaToSurfaces.entrySet()) {
            String lemma = e.getKey();
            boolean lemmaCommon = freqSet.contains(lemma);
            for (String surface : e.getValue()) {
                if (surface.length() < 3) continue;
                if (lemmaCommon || freqSet.contains(surface)) {
                    result.add(surface);
                }
            }
        }
        return result;
    }
}
