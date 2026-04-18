import 'package:flutter_test/flutter_test.dart';
import 'package:word_crush/data/trie/trie.dart';
import 'package:word_crush/domain/scoring/combo_detector.dart';

void main() {
  test('ComboDetector ADANA logic', () {
    final trie = Trie();
    ['ADANA', 'DANA', 'ANA', 'ADA'].forEach(trie.insert);

    final detector = ComboDetector(trie);
    final result = detector.detect('ADANA');
    
    expect(result.subs.contains('DANA'), isTrue);
    expect(result.subs.contains('ANA'), isTrue);
    expect(result.subs.contains('ADA'), isTrue);
    expect(result.subs.length, 3);
    
    // total = 7 (ADANA) + 6 (DANA) + 3 (ANA) + 5 (ADA) = 21
    expect(result.totalScore, 21);
  });

  test('ComboDetector SARI logic', () {
    final trie = Trie();
    ['SARI', 'ARI'].forEach(trie.insert);

    final detector = ComboDetector(trie);
    final result = detector.detect('SARI');
    
    expect(result.subs.contains('ARI'), isTrue);
    expect(result.subs.length, 1);
    
    expect(result.totalScore, 10);
  });
  
  test('ComboDetector MASAL logic', () {
    final trie = Trie();
    ['MASAL', 'MASA', 'ASA', 'SAL'].forEach(trie.insert);

    final detector = ComboDetector(trie);
    final result = detector.detect('MASAL');
    
    expect(result.subs.contains('MASA'), isTrue);
    expect(result.subs.contains('ASA'), isTrue);
    expect(result.subs.contains('SAL'), isTrue);
    expect(result.subs.length, 3);
  });
}
