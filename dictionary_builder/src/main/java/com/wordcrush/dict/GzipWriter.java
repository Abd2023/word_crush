package com.wordcrush.dict;

import java.io.BufferedWriter;
import java.io.OutputStream;
import java.io.OutputStreamWriter;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Set;
import java.util.zip.GZIPOutputStream;

public class GzipWriter {

    public static void write(Set<String> words, Path path) throws Exception {
        List<String> sorted = new ArrayList<>(words);
        Collections.sort(sorted);

        try (OutputStream fos = Files.newOutputStream(path);
             GZIPOutputStream gos = new GZIPOutputStream(fos);
             BufferedWriter w = new BufferedWriter(new OutputStreamWriter(gos, StandardCharsets.UTF_8))) {
            for (String word : sorted) {
                w.write(word);
                w.newLine();
            }
        }
    }
}
