import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:word_crush/data/trie/trie.dart';
import 'package:word_crush/presentation/providers/trie_provider.dart';
import 'package:word_crush/presentation/providers/game_provider.dart';
import 'package:word_crush/presentation/providers/history_provider.dart';
import 'package:word_crush/data/models/game_record.dart';
import 'package:word_crush/domain/models/grid.dart';
import 'package:word_crush/domain/models/position.dart';
import 'package:word_crush/domain/models/tile.dart';
import 'package:word_crush/domain/models/special_power.dart';
import 'package:word_crush/domain/fsm/game_phase.dart';

import 'package:word_crush/data/repositories/game_history_repository.dart';
import 'package:word_crush/data/repositories/user_repository.dart';
import 'package:word_crush/presentation/providers/user_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockHistoryRepo implements GameHistoryRepository {
  final List<GameRecord> records = [];
  
  @override
  Future<void> add(GameRecord r) async {
    records.add(r);
  }
  
  @override
  List<GameRecord> list() => records;
  
  @override
  Box<Map> get box => throw UnimplementedError();

  @override
  UserRepository get userRepo => throw UnimplementedError();
}

final mockHistoryProvider = Provider<MockHistoryRepo>((ref) => MockHistoryRepo());

class MockUserRepo implements UserRepository {
  @override
  String? getUsername() => 'test_user';
  @override
  Future<void> setUsername(String v) async {}
  @override
  SharedPreferences get prefs => throw UnimplementedError();
}

void main() {
  late ProviderContainer container;
  late Trie trie;
  late MockHistoryRepo historyRepo;

  setUp(() {
    trie = Trie();
    trie.insert('ADA');
    
    historyRepo = MockHistoryRepo();
    
    container = ProviderContainer(overrides: [
      trieProvider.overrideWith((ref) => trie),
      gameHistoryRepositoryProvider.overrideWith((ref) => historyRepo),
      userRepositoryProvider.overrideWith((ref) => MockUserRepo()),
    ]);
  });

  tearDown(() {
    container.dispose();
  });

  test('Valid word path asserts score updates and move decrements', () async {
    final cells = List.generate(3, (r) => List.generate(3, (c) => Tile(letter: 'A', id: r*3+c, power: SpecialPower.none)));
    cells[0][0] = Tile(letter: 'A', id: 0, power: SpecialPower.none);
    cells[0][1] = Tile(letter: 'D', id: 1, power: SpecialPower.none);
    cells[0][2] = Tile(letter: 'A', id: 2, power: SpecialPower.none);
    
    final grid = Grid(cells);

    final notifier = container.read(gameProvider.notifier);
    notifier.initFromGrid(grid, 3);
    
    expect(container.read(gameProvider)!.movesLeft, 3);
    
    // Simulate user swipe
    notifier.onTileTouchStart(const Position(0,0));
    notifier.onTileDrag(const Position(0,1));
    notifier.onTileDrag(const Position(0,2));
    
    expect(container.read(gameProvider)!.currentWord, 'ADA');
    
    // Submit
    await notifier.onTileTouchEnd();
    
    final state = container.read(gameProvider)!;
    expect(state.movesLeft, 2);
    expect(state.score, greaterThan(0)); // Should have scored ADA combo (3+1)
    expect(state.foundWords, contains('ADA'));
  });

  test('Invalid word path asserts score unchanged, move decrements', () async {
    final cells = List.generate(3, (r) => List.generate(3, (c) => Tile(letter: 'A', id: r*3+c, power: SpecialPower.none)));
    final grid = Grid(cells);

    final notifier = container.read(gameProvider.notifier);
    notifier.initFromGrid(grid, 3);
    
    notifier.onTileTouchStart(const Position(0,0));
    notifier.onTileDrag(const Position(0,1));
    notifier.onTileDrag(const Position(0,2));
    
    await notifier.onTileTouchEnd();
    
    final state = container.read(gameProvider)!;
    expect(state.movesLeft, 2);
    expect(state.score, 0); // Unchanged since AAA is invalid
    expect(state.foundWords.isEmpty, isTrue);
  });

  test('Moves-exhausted persists GameRecord and sets GamePhase.gameOver', () async {
    final cells = List.generate(3, (r) => List.generate(3, (c) => Tile(letter: 'A', id: r*3+c, power: SpecialPower.none)));
    final grid = Grid(cells);

    final notifier = container.read(gameProvider.notifier);
    notifier.initFromGrid(grid, 1);
    
    notifier.onTileTouchStart(const Position(0,0));
    notifier.onTileDrag(const Position(0,1));
    notifier.onTileDrag(const Position(0,2));
    
    await notifier.onTileTouchEnd();
    
    final state = container.read(gameProvider)!;
    expect(state.movesLeft, 0);
    expect(state.phase, GamePhase.gameOver);
    
    expect(historyRepo.records.length, 1);
    expect(historyRepo.records[0].gridSize, 3); // Based on mock grid
  });
}
