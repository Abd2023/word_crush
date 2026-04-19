import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:word_crush/data/trie/trie.dart';
import 'package:word_crush/presentation/providers/trie_provider.dart';
import 'package:word_crush/presentation/providers/game_provider.dart';
import 'package:word_crush/presentation/providers/history_provider.dart';
import 'package:word_crush/data/models/game_record.dart';
import 'package:word_crush/data/repositories/game_history_repository.dart';
import 'package:word_crush/data/repositories/user_repository.dart';
import 'package:word_crush/presentation/providers/user_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:word_crush/domain/models/tile.dart';
import 'package:word_crush/domain/models/position.dart';
import 'package:word_crush/domain/models/grid.dart';
import 'package:word_crush/domain/models/special_power.dart';

Trie _buildTrie() {
  final trie = Trie();
  // Only DAL is in the trie; filler 'X' cells can never form a word.
  trie.insert('DAL');
  return trie;
}

class _MockHistoryRepo implements GameHistoryRepository {
  final List<GameRecord> records = [];
  @override Future<void> add(GameRecord r) async => records.add(r);
  @override List<GameRecord> list() => records;
  @override Box<Map> get box => throw UnimplementedError();
  @override UserRepository get userRepo => throw UnimplementedError();
}

class MockUserRepo implements UserRepository {
  @override
  String? getUsername() => 'test_user';
  @override
  Future<void> setUsername(String v) async {}
  @override
  SharedPreferences get prefs => throw UnimplementedError();
}

/// 3×3 grid:  Row0 = D A L  (the only valid word)
///            Rows 1-2 = X X X (no valid words possible)
Grid _deadGrid() {
  int id = 0;
  final row0 = ['D', 'A', 'L']
      .map((l) => Tile(id: id++, letter: l, power: SpecialPower.none))
      .toList();
  final filler = List.generate(
    3,
    (r) => List.generate(3, (c) => Tile(id: id++, letter: 'X', power: SpecialPower.none)),
  );
  return Grid([row0, ...filler]);
}

void main() {
  test('reshuffle: availableWordCount never stays 0 after a match', () async {
    final trie = _buildTrie();
    final mockHistory = _MockHistoryRepo();

    final container = ProviderContainer(overrides: [
      trieProvider.overrideWith((ref) => trie),
      gameHistoryRepositoryProvider.overrideWith((ref) => mockHistory),
      userRepositoryProvider.overrideWith((ref) => MockUserRepo()),
    ]);
    addTearDown(container.dispose);

    final notifier = container.read(gameProvider.notifier);

    // Inject a grid where DAL is the only match; filler rows contain no words.
    notifier.initFromGrid(_deadGrid(), 15);

    final before = container.read(gameProvider)!;
    expect(before.availableWordCount, greaterThan(0),
        reason: 'initial grid must contain ≥1 word');

    // Swipe D→A→L (row 0, cols 0,1,2)
    notifier.onTileTouchStart(Position(0, 0));
    notifier.onTileDrag(Position(0, 1));
    notifier.onTileDrag(Position(0, 2));
    await notifier.onTileTouchEnd();

    final after = container.read(gameProvider)!;

    // After the match, gravity pulls in filler Xs; scanner finds 0 words on
    // the raw post-gravity grid.  _resolveWordCount must fire and leave ≥1.
    expect(after.availableWordCount, greaterThan(0),
        reason: '_resolveWordCount must restore ≥1 available word via shuffle or regen');
  });
}
