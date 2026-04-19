import 'dart:math';
import 'package:word_crush/core/constants/letter_frequencies.dart' as lf;

class LetterGenerator {
  final Random rng;

  const LetterGenerator(this.rng);

  String pick() {
    return lf.LetterGenerator.pickWeighted(rng);
  }
}
