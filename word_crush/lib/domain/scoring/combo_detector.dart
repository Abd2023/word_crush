import 'package:word_crush/data/trie/trie.dart';
import 'package:word_crush/domain/scoring/word_scorer.dart';

class ComboResult {
  final String main;
  final Set<String> subs;
  final int totalScore;

  const ComboResult({
    required this.main,
    required this.subs,
    required this.totalScore,
  });
}

class ComboDetector {
  final Trie trie;

  ComboDetector(this.trie);

  Set<String> findSubWords(String mainWord) {
    Set<String> result = {};
    int len = mainWord.length;
    if (len < 3) return result;

    for (int i = 0; i <= len - 3; i++) {
      for (int j = i + 3; j <= len; j++) {
        String sub = mainWord.substring(i, j);
        if (sub != mainWord && trie.contains(sub)) {
          result.add(sub);
        }
      }
    }
    return result;
  }
  
  ComboResult detect(String mainWord) {
    Set<String> subs = findSubWords(mainWord);
    int total = WordScorer.score(mainWord);
    for (String sub in subs) {
      total += WordScorer.score(sub);
    }
    return ComboResult(
      main: mainWord,
      subs: subs,
      totalScore: total,
    );
  }
}
