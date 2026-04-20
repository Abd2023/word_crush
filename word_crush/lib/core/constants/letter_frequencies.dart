import 'dart:math';

class LetterGenerator {
  // Biased arrays for Turkish casual play. Heavy emphasis on popular letters.
  static final List<String> _vowels = [
    'A', 'A', 'A', 'A', 'E', 'E', 'E', 'E', // High tier
    'İ', 'İ', 'I', 'I', 'O', 'U', // Mid tier
    'Ö', 'Ü' // Low tier
  ];
  
  static final List<String> _consonants = [
    'L', 'L', 'L', 'N', 'N', 'N', 'R', 'R', 'R', 'K', 'K', 'K', // High tier
    'M', 'M', 'T', 'T', 'S', 'S', 'Y', 'Y', 'D', 'D', // Mid tier
    'B', 'C', 'Ç', 'H', 'P', 'Ş', 'Z', 'G', 'F', 'V', 'Ğ', 'J' // Low tier
  ];

  static String pickWeighted(Random rng) {
    // 45% chance to force a vowel prevents impossible consonant clusters
    // and naturally makes board formation incredibly easy and educational.
    if (rng.nextDouble() < 0.45) {
      return _vowels[rng.nextInt(_vowels.length)];
    } else {
      return _consonants[rng.nextInt(_consonants.length)];
    }
  }
}
