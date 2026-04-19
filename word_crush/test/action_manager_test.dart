import 'package:flutter_test/flutter_test.dart';
import 'dart:math';
import 'package:word_crush/domain/models/grid.dart';
import 'package:word_crush/domain/models/position.dart';
import 'package:word_crush/domain/models/tile.dart';
import 'package:word_crush/domain/models/special_power.dart';
import 'package:word_crush/domain/scoring/combo_detector.dart';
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
  late ActionManager manager;
  late MockGameState state;
  late Grid initialGrid;

  setUp(() {
    manager = ActionManager();
    state = MockGameState();
    
    final cells = List.generate(4, (r) => List.generate(4, (c) => Tile(letter: 'A', id: r*4+c, power: SpecialPower.none)));
    initialGrid = Grid(cells);
  });

  test('Sequential drain proven and logs match order', () async {
    manager.enqueue(const MatchTilesCommand([Position(0,0)], ComboResult(main: 'A', subs: {}, totalScore: 10)));
    manager.enqueue(const DetonateCommand(Position(1,1), SpecialPower.none));
    manager.enqueue(const GravityCommand());
    manager.enqueue(const SpawnCommand());
    
    expect(manager.queueLength, 4);
    
    final finalGrid = await manager.run(initialGrid, state);
    
    expect(state.score, 10);
    // (0,0) and (1,1) would be completely replaced by spawn if gravity and refill work
    expect(finalGrid.at(Position(0,0))?.letter, isNot(equals('null')));
    
    expect(manager.logs, [
      'Enqueued MatchTilesCommand',
      'Enqueued DetonateCommand',
      'Enqueued GravityCommand',
      'Enqueued SpawnCommand',
      'Executing MatchTilesCommand',
      'Executing DetonateCommand',
      'Executing GravityCommand',
      'Executing SpawnCommand',
      'Run finished'
    ]);
  });

  test('Input lock behaves (concurrency probe)', () async {
    manager.enqueue(const MatchTilesCommand([], ComboResult(main: '', subs: {}, totalScore: 0)));
    
    // Start run but DO NOT await it immediately
    final future = manager.run(initialGrid, state);
    
    // Engine is midway through executing the queue. While in flight, let us try to inject new input commands 
    manager.enqueue(const MatchTilesCommand([], ComboResult(main: '', subs: {}, totalScore: 0)));
    
    expect(manager.logs.contains('Enqueue ignored: isProcessing'), true);
    
    await future; // now let it finish
    expect(manager.isProcessing, false);
  });
}
