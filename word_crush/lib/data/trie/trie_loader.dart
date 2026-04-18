import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:archive/archive.dart';
import 'package:word_crush/data/trie/trie.dart';

class TrieLoader {
  static Future<Trie> load() async {
    final stopwatch = Stopwatch()..start();
    
    final bytes = await rootBundle.load('assets/dictionary/turkish_words.txt.gz');
    final decoded = GZipDecoder().decodeBytes(bytes.buffer.asUint8List());
    final text = utf8.decode(decoded);
    
    final trie = Trie();
    final lines = LineSplitter.split(text);
    int count = 0;
    
    for (String line in lines) {
      final trimmed = line.trim();
      if (trimmed.isNotEmpty) {
        trie.insert(trimmed);
        count++;
      }
    }
    
    stopwatch.stop();
    print('TrieLoader initialized $count words in ${stopwatch.elapsedMilliseconds}ms');
    return trie;
  }
}
