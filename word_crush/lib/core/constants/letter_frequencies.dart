import 'dart:math';

class LetterGenerator {
  static final Map<String, int> _frequencies = {
    // High (weight 12)
    'A': 12, 'E': 12, 'İ': 12, 'L': 12, 'R': 12, 'N': 12,
    // Mid (weight 6)
    'K': 6, 'M': 6, 'T': 6, 'S': 6, 'Y': 6, 'D': 6,
    // Low (weight 1)
    'J': 1, 'Ğ': 1, 'F': 1, 'V': 1,
    // Default (weight 3)
    'B': 3, 'C': 3, 'Ç': 3, 'H': 3, 'I': 3, 'O': 3, 'Ö': 3,
    'P': 3, 'Ş': 3, 'U': 3, 'Ü': 3, 'Z': 3
  };

  static final List<String> _bag = _buildBag();

  static List<String> _buildBag() {
    final bag = <String>[];
    _frequencies.forEach((letter, weight) {
      for (var i = 0; i < weight; i++) {
        bag.add(letter);
      }
    });
    return bag;
  }

  static String pickWeighted(Random rng) {
    if (_bag.isEmpty) return 'A'; // fallback
    return _bag[rng.nextInt(_bag.length)];
  }
}
