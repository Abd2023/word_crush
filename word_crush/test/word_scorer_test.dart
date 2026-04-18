import 'package:flutter_test/flutter_test.dart';
import 'package:word_crush/domain/scoring/word_scorer.dart';

void main() {
  test('WordScorer calculates exact spec values', () {
    expect(WordScorer.score('SORU'), 7); // S=2, O=2, R=1, U=2 -> 7
    expect(WordScorer.score('ADANA'), 7); // A=1, D=3, A=1, N=1, A=1 -> 7
    expect(WordScorer.score('SARI'), 6); // S=2, A=1, R=1, I=2 -> 6
  });
}
