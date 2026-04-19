import 'package:flutter_test/flutter_test.dart';
import 'package:word_crush/domain/models/grid.dart';
import 'package:word_crush/domain/models/tile.dart';
import 'package:word_crush/domain/grid/letter_generator.dart';
import 'package:word_crush/domain/grid/gravity.dart';
import 'dart:math';

void main() {
  test('applyGravity correctly preserves relative order and falls to bottom', () {
    final cells = [
      [const Tile(letter: 'A', id: 1)],
      [null],
      [const Tile(letter: 'B', id: 2)],
      [null]
    ];
    final grid = Grid(cells);
    
    final gravitated = Gravity.applyGravity(grid);
    
    expect(gravitated.cells[0][0], isNull);
    expect(gravitated.cells[1][0], isNull);
    expect(gravitated.cells[2][0]?.letter, 'A');
    expect(gravitated.cells[3][0]?.letter, 'B');
  });

  test('refillTop produces no nulls and generates tiles correctly', () {
    final cells = [
      [null],
      [null],
      [const Tile(letter: 'A', id: 10)],
      [const Tile(letter: 'B', id: 11)]
    ];
    final grid = Grid(cells);
    final letterGen = LetterGenerator(Random(123));
    
    final refilled = Gravity.refillTop(grid, letterGen);
    
    for (int r = 0; r < 4; r++) {
      expect(refilled.cells[r][0], isNotNull);
    }
    
    expect(refilled.cells[2][0]?.letter, 'A');
    expect(refilled.cells[3][0]?.letter, 'B');
    
    expect(refilled.cells[0][0]!.id, 12);
    expect(refilled.cells[1][0]!.id, 13);
  });
}
