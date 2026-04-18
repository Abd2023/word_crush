import 'package:flutter_test/flutter_test.dart';
import 'package:word_crush/domain/models/position.dart';
import 'package:word_crush/domain/models/grid.dart';
import 'package:word_crush/domain/models/tile.dart';

void main() {
  test('Position neighbors8 bounds filtering', () {
    final center = Position(1, 1);
    expect(center.neighbors8(3, 3).length, 8); // interior

    final corner = Position(0, 0);
    expect(corner.neighbors8(3, 3).length, 3); // corner

    final edge = Position(0, 1);
    expect(edge.neighbors8(3, 3).length, 5); // edge
  });

  test('Grid.copyWith immutability', () {
    final cells = List.generate(3, (r) => List<Tile?>.filled(3, null));
    final grid = Grid(cells);

    final pos = Position(1, 1);
    final tile = Tile(letter: 'A', id: 1);

    final newGrid = grid.copyWith(changes: {pos: tile});

    expect(grid.at(pos), isNull); // original unchanged
    expect(newGrid.at(pos), isNotNull); // new one has it
    expect(newGrid.at(pos)!.letter, 'A');
    expect(identical(grid.cells[0], newGrid.cells[0]), isFalse); // rows should not share same list memory reference
  });
}
