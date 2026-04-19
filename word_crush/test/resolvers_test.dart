import 'package:flutter_test/flutter_test.dart';
import 'dart:math';
import 'package:word_crush/domain/models/grid.dart';
import 'package:word_crush/domain/models/position.dart';
import 'package:word_crush/domain/models/tile.dart';
import 'package:word_crush/domain/models/special_power.dart';
import 'package:word_crush/domain/powers/special_resolver.dart';
import 'package:word_crush/domain/powers/joker_resolver.dart';
import 'package:word_crush/core/constants/joker_catalog.dart';
import 'package:word_crush/domain/commands/game_command.dart';
import 'package:word_crush/domain/commands/action_manager.dart';
import 'package:word_crush/domain/grid/letter_generator.dart';

class MockGameState extends GameState {
  int score = 0;
  @override
  void addScore(int delta) => score += delta;
  @override
  final LetterGenerator generator = LetterGenerator(Random(123));
}

void main() {
  test('SpecialResolver core calculations', () {
    final cells = List.generate(6, (r) => List.generate(6, (c) => Tile(letter: 'A', id: r*6+c, power: SpecialPower.none)));
    final grid = Grid(cells);

    final rowPts = SpecialResolver.affectedTiles(grid, const Position(2, 3), SpecialPower.rowClear);
    expect(rowPts.length, 6);
    expect(rowPts.every((p) => p.row == 2), isTrue);

    final colPts = SpecialResolver.affectedTiles(grid, const Position(2, 3), SpecialPower.colClear);
    expect(colPts.length, 6);
    expect(colPts.every((p) => p.col == 3), isTrue);
    
    final areaPts = SpecialResolver.affectedTiles(grid, const Position(2, 3), SpecialPower.areaBomb);
    expect(areaPts.length, 9);
    
    final megaPts = SpecialResolver.affectedTiles(grid, const Position(2, 3), SpecialPower.mega);
    expect(megaPts.length, 25);
  });

  test('JokerResolver logic', () {
    final cells = List.generate(6, (r) => List.generate(6, (c) => Tile(letter: 'X', id: r*6+c, power: SpecialPower.none)));
    final grid = Grid(cells);
    
    final lollipop = JokerResolver.apply(grid, JokerType.lolipop, targetA: const Position(0, 0));
    expect(lollipop.affected.length, 1);
    expect(lollipop.grid.at(const Position(0, 0)), isNull);
    
    cells[0][1] = Tile(letter: 'Y', id: 100, power: SpecialPower.none);
    final grid2 = Grid(cells);
    final swap = JokerResolver.apply(grid2, JokerType.serbestDegistirme, targetA: const Position(0, 0), targetB: const Position(0, 1));
    expect(swap.grid.at(const Position(0, 0))?.letter, 'Y');
    expect(swap.grid.at(const Position(0, 1))?.letter, 'X');
    
    final party = JokerResolver.apply(grid, JokerType.partiGuclendiricisi);
    expect(party.affected.length, 10);
    
    final fish = JokerResolver.apply(grid, JokerType.balik);
    expect(fish.affected.length, 0); // Passive
  });

  test('ActionManager chain reaction resolution without infinite loops', () async {
    final cells = List.generate(6, (r) => List.generate(6, (c) => Tile(letter: 'A', id: r*6+c, power: SpecialPower.none)));
    // Place a mega bomb exactly in the radius of an area bomb
    cells[1][1] = Tile(letter: 'X', id: 10, power: SpecialPower.mega);
    cells[2][2] = Tile(letter: 'Y', id: 20, power: SpecialPower.areaBomb);
    final grid = Grid(cells);

    final manager = ActionManager();
    manager.enqueue(const DetonateCommand(Position(2, 2), SpecialPower.areaBomb));
    
    final endGrid = await manager.run(grid, MockGameState());
    
    // Both origins should be destroyed
    expect(endGrid.at(const Position(1, 1)), isNull);
    expect(endGrid.at(const Position(2, 2)), isNull);
    // Mega bomb blast should be carried out (reaches 0,0)
    expect(endGrid.at(const Position(0, 0)), isNull);
    
    // There should be exactly 2 detonation commands executed
    expect(manager.logs.where((msg) => msg == 'Executing DetonateCommand').length, 2);
  });
}
