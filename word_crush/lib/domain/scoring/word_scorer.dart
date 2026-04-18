import 'package:word_crush/core/constants/letter_scores.dart';
import 'package:word_crush/core/locale/turkish_locale.dart';

class WordScorer {
  static int score(String word) {
    if (word.isEmpty) return 0;
    int total = 0;
    String upper = trUpper(word);
    for (int i = 0; i < upper.length; i++) {
      total += letterScores[upper[i]] ?? 0;
    }
    return total;
  }
}
