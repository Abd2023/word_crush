import 'package:flutter_test/flutter_test.dart';
import 'package:word_crush/data/trie/trie.dart';
import 'package:word_crush/domain/grid/word_scanner.dart';
import 'package:word_crush/domain/models/grid.dart';
import 'package:word_crush/domain/models/position.dart';
import 'package:word_crush/domain/models/tile.dart';
import 'dart:math';
import 'package:word_crush/domain/grid/letter_generator.dart';

void main() {
  test('WordScanner path correctness KELİME', () {
    final trie = Trie();
    trie.insert('KELİME');
    trie.insert('KEDİ');
    
    // K E L İ
    // X X M E
    // A B C D
    // Z Y W V
    final cells = List.generate(4, (r) => List<Tile?>.filled(4, null));
    cells[0][0] = const Tile(letter: 'K', id: 1);
    cells[0][1] = const Tile(letter: 'E', id: 2);
    cells[0][2] = const Tile(letter: 'L', id: 3);
    cells[0][3] = const Tile(letter: 'İ', id: 4);
    
    cells[1][2] = const Tile(letter: 'M', id: 5);
    cells[1][3] = const Tile(letter: 'E', id: 6);
    
    final grid = Grid(cells);
    final scanner = WordScanner(trie);
    final matches = scanner.scan(grid);
    
    expect(matches.length, 1);
    expect(matches.first.word, 'KELİME');
    expect(matches.first.path.length, 6);
    expect(matches.first.path[0], const Position(0,0));
    expect(matches.first.path[5], const Position(1,3));
  });

  test('WordScanner performance 10x10', () {
    final trie = Trie();
    ['ELMA', 'KELİME', 'DANA', 'ADANA', 'MASA', 'SORU'].forEach(trie.insert);

    final rng = Random(42);
    final letterGen = LetterGenerator(rng);
    final cells = List.generate(10, (r) => List.generate(10, (c) {
      return Tile(letter: letterGen.pick(), id: r * 10 + c);
    }));
    final grid = Grid(cells);
    final scanner = WordScanner(trie);

    final stopwatch = Stopwatch()..start();
    final count = scanner.countWordsBy(grid);
    stopwatch.stop();

    expect(count, greaterThanOrEqualTo(0)); // Fix unused count lint
    expect(stopwatch.elapsedMilliseconds, lessThan(50));
  });

  test('WordScanner empty grid returns 0', () {
    final trie = Trie();
    trie.insert('ELMA');
    
    final cells = List.generate(4, (r) => List.generate(4, (c) => const Tile(letter: 'A', id: 0)));
    final grid = Grid(cells);
    final scanner = WordScanner(trie);
    
    expect(scanner.countWordsBy(grid), 0);
  });
}
