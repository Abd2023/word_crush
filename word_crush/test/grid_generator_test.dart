import 'package:flutter_test/flutter_test.dart';
import 'package:word_crush/data/trie/trie.dart';
import 'package:word_crush/domain/grid/letter_generator.dart';
import 'package:word_crush/domain/grid/word_scanner.dart';
import 'package:word_crush/domain/grid/grid_generator.dart';
import 'dart:math';

void main() {
  test('GridGenerator always contains >= 1 word', () {
    final trie = Trie();
    ['ELMA', 'KELİME', 'MASA', 'KAPI', 'OYUN', 'KEDİ'].forEach(trie.insert);

    final rng = Random(42);
    final letterGen = LetterGenerator(rng);
    final generator = GridGenerator(trie, letterGen);
    final scanner = WordScanner(trie);

    for (int size in [6, 8, 10]) {
      for (int i = 0; i < 100; i++) {
        final grid = generator.generate(size);
        final count = scanner.countWordsBy(grid);
        expect(count, greaterThanOrEqualTo(1));
      }
    }
  });

  test('GridGenerator reproducibility', () {
    final trie = Trie();
    ['ABCD', 'EFG'].forEach(trie.insert);
    final letterGen = LetterGenerator(Random(123));
    final generator = GridGenerator(trie, letterGen);

    final grid1 = generator.generate(10, rngSeed: 999);
    final grid2 = generator.generate(10, rngSeed: 999);

    for (int r = 0; r < 10; r++) {
      for (int c = 0; c < 10; c++) {
        expect(grid1.cells[r][c]?.letter, grid2.cells[r][c]?.letter);
      }
    }
  });

  test('GridGenerator performance', () {
    final trie = Trie();
    final rng = Random(42);
    for (int i = 0; i < 2000; i++) {
      String w = '';
      int len = rng.nextInt(5) + 3; // 3..7
      for (int j = 0; j < len; j++) w += String.fromCharCode(65 + rng.nextInt(26));
      trie.insert(w);
    }

    final letterGen = LetterGenerator(Random(42));
    final generator = GridGenerator(trie, letterGen);

    final stopwatch = Stopwatch()..start();
    generator.generate(10);
    stopwatch.stop();

    expect(stopwatch.elapsedMilliseconds, lessThan(100)); // Well inside 30ms on native, padded for test environment mapping
  });
}
