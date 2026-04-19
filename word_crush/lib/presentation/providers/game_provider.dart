import 'dart:math';
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:word_crush/domain/models/grid.dart';
import 'package:word_crush/domain/models/position.dart';
import 'package:word_crush/domain/models/tile.dart';
import 'package:word_crush/domain/fsm/game_phase.dart';
import 'package:word_crush/domain/commands/action_manager.dart' as am;
import 'package:word_crush/domain/grid/grid_generator.dart';
import 'package:word_crush/domain/grid/letter_generator.dart';
import 'package:word_crush/domain/grid/word_scanner.dart';
import 'package:word_crush/domain/grid/word_counter.dart';
import 'package:word_crush/domain/scoring/combo_detector.dart';
import 'package:word_crush/domain/commands/game_command.dart';
import 'package:word_crush/core/constants/joker_catalog.dart';
import 'package:word_crush/presentation/providers/trie_provider.dart';
import 'package:word_crush/presentation/providers/history_provider.dart';
import 'package:word_crush/data/models/game_record.dart';
import 'package:word_crush/core/locale/turkish_locale.dart';
import 'package:word_crush/domain/powers/joker_resolver.dart';
import 'package:word_crush/presentation/providers/user_provider.dart';
import 'package:word_crush/presentation/providers/gold_provider.dart';
import 'package:word_crush/presentation/providers/audio_provider.dart';

class GameState {
  final Grid grid;
  final int score;
  final int movesLeft;
  final List<Position> currentSelection;
  final String currentWord;
  final int availableWordCount;
  final List<String> foundWords;
  final String longestWord;
  final DateTime startedAt;
  final GamePhase phase;
  final bool isProcessing;
  final JokerType? pendingJoker;
  final List<Position> jokerTargets;

  const GameState({
    required this.grid,
    required this.score,
    required this.movesLeft,
    this.currentSelection = const [],
    this.currentWord = '',
    required this.availableWordCount,
    this.foundWords = const [],
    this.longestWord = '',
    required this.startedAt,
    this.phase = GamePhase.waitingForInput,
    this.isProcessing = false,
    this.pendingJoker,
    this.jokerTargets = const [],
  });

  GameState copyWith({
    Grid? grid,
    int? score,
    int? movesLeft,
    List<Position>? currentSelection,
    String? currentWord,
    int? availableWordCount,
    List<String>? foundWords,
    String? longestWord,
    DateTime? startedAt,
    GamePhase? phase,
    bool? isProcessing,
    JokerType? pendingJoker,
    bool clearPendingJoker = false,
    List<Position>? jokerTargets,
  }) {
    return GameState(
      grid: grid ?? this.grid,
      score: score ?? this.score,
      movesLeft: movesLeft ?? this.movesLeft,
      currentSelection: currentSelection ?? this.currentSelection,
      currentWord: currentWord ?? this.currentWord,
      availableWordCount: availableWordCount ?? this.availableWordCount,
      foundWords: foundWords ?? this.foundWords,
      longestWord: longestWord ?? this.longestWord,
      startedAt: startedAt ?? this.startedAt,
      phase: phase ?? this.phase,
      isProcessing: isProcessing ?? this.isProcessing,
      pendingJoker: clearPendingJoker ? null : (pendingJoker ?? this.pendingJoker),
      jokerTargets: jokerTargets ?? this.jokerTargets,
    );
  }
}

class _GameStateShim implements am.GameState {
  final GameNotifier notifier;
  _GameStateShim(this.notifier);

  @override
  void addScore(int delta) {
    notifier.addScore(delta);
  }

  @override
  late final LetterGenerator generator = LetterGenerator(Random());
}

class GameNotifier extends Notifier<GameState?> {
  late am.ActionManager _actionManager;
  
  @override
  GameState? build() {
    return null;
  }

  void startGame(int gridSize, int moves) {
    _actionManager = am.ActionManager();
    final trie = ref.read(trieProvider).value!;
    final gen = LetterGenerator(Random());
    final generator = GridGenerator(trie, gen);
    
    final grid = generator.generate(gridSize);
    final count = WordCounter.count(WordScanner(trie).scan(grid));
    
    state = GameState(
      grid: grid,
      score: 0,
      movesLeft: moves,
      availableWordCount: count,
      startedAt: DateTime.now(),
    );
  }
  
  void initFromGrid(Grid g, int moves) {
     // Explicitly exposed for headless unit testing injecting predetermined boards
     _actionManager = am.ActionManager();
     final trie = ref.read(trieProvider).value!;
     state = GameState(
       grid: g, score: 0, movesLeft: moves, 
       availableWordCount: WordCounter.count(WordScanner(trie).scan(g)),
       startedAt: DateTime.now()
     );
  }

  void addScore(int delta) {
    if (state != null) {
      state = state!.copyWith(score: state!.score + delta);
    }
  }

  void onTileTouchStart(Position p) {
    if (state == null || state!.isProcessing || state!.phase == GamePhase.gameOver) return;
    ref.read(audioProvider).playSwipe();
    state = state!.copyWith(
      currentSelection: [p],
      currentWord: state!.grid.at(p)?.letter ?? '',
      phase: GamePhase.animatingSwipe,
    );
  }

  void onTileDrag(Position p) {
    if (state == null || state!.isProcessing || state!.phase != GamePhase.animatingSwipe) return;
    
    final sel = List<Position>.from(state!.currentSelection);
    if (!sel.contains(p) && state!.grid.at(p) != null) {
      if (sel.isEmpty || sel.last.neighbors8(state!.grid.rows, state!.grid.cols).contains(p)) {
        sel.add(p);
        ref.read(audioProvider).playSwipe();
        final word = sel.map((pos) => state!.grid.at(pos)?.letter ?? '').join();
        state = state!.copyWith(
          currentSelection: sel,
          currentWord: word,
        );
      }
    }
  }

  Future<void> onTileTouchEnd() async {
    if (state == null || state!.isProcessing || state!.phase != GamePhase.animatingSwipe) return;
    
    if (state!.currentSelection.length < 3) {
      ref.read(audioProvider).playError();
      state = state!.copyWith(
        currentSelection: [],
        currentWord: '',
        phase: GamePhase.waitingForInput
      );
      return; 
    }

    final upperWord = trUpper(state!.currentWord);
    final trie = ref.read(trieProvider).value!;
    
    if (trie.contains(upperWord)) {
      ref.read(audioProvider).playMatch();
      state = state!.copyWith(isProcessing: true, phase: GamePhase.processingMatches);
      
      final combo = ComboDetector(trie).detect(upperWord);
      _actionManager.enqueue(MatchTilesCommand(state!.currentSelection, combo));
      _actionManager.enqueue(const GravityCommand());
      _actionManager.enqueue(const SpawnCommand());
      
      Grid newGrid = await _actionManager.run(state!.grid, _GameStateShim(this));
      
      final newFound = List<String>.from(state!.foundWords)..add(upperWord);
      final newLongest = upperWord.length > state!.longestWord.length ? upperWord : state!.longestWord;
      
      int moves = state!.movesLeft - 1;
      
      // Resolve available word count — auto-reshuffle if zero
      final (:count, :resolvedGrid) = await _resolveWordCount(newGrid, trie);
      newGrid = resolvedGrid;
      
      state = state!.copyWith(
        grid: newGrid,
        currentSelection: [],
        currentWord: '',
        movesLeft: moves,
        foundWords: newFound,
        longestWord: newLongest,
        availableWordCount: count,
        isProcessing: false,
        phase: moves <= 0 ? GamePhase.gameOver : GamePhase.waitingForInput
      );
      
      if (moves <= 0) {
        _persistGame();
      }
      
    } else {
      ref.read(audioProvider).playError();
      int moves = state!.movesLeft - 1;
      state = state!.copyWith(
        currentSelection: [],
        currentWord: '',
        movesLeft: moves,
        phase: moves <= 0 ? GamePhase.gameOver : GamePhase.waitingForInput
      );
      if (moves <= 0) {
        _persistGame();
      }
    }
  }

  void _persistGame() {
    if (state == null) return;
    final gs = state!;
    final dur = DateTime.now().difference(gs.startedAt).inSeconds;
    
    final username = ref.read(userRepositoryProvider).getUsername() ?? 'unknown';
    
    final rec = GameRecord(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      dateMillis: DateTime.now().millisecondsSinceEpoch,
      gridSize: gs.grid.rows,
      finalScore: gs.score,
      wordCount: gs.foundWords.length,
      longestWord: gs.longestWord,
      durationSeconds: dur,
      username: username,
    );
    ref.read(gameHistoryRepositoryProvider).add(rec);
  }

  Future<void> useJoker(JokerType type) async {
    if (state == null || state!.isProcessing || state!.phase == GamePhase.gameOver) return;
    
    if (state!.phase == GamePhase.selectingJokerTarget) {
       if (state!.pendingJoker == type) {
          state = state!.copyWith(phase: GamePhase.waitingForInput, clearPendingJoker: true, jokerTargets: []);
       } else {
          final count = ref.read(ownedJokersProvider)[type.name] ?? 0;
          if (count > 0) {
             state = state!.copyWith(pendingJoker: type, jokerTargets: []);
          }
       }
       return;
    }

    final count = ref.read(ownedJokersProvider)[type.name] ?? 0;
    if (count <= 0) return;

    if (type == JokerType.lolipop || type == JokerType.tekerlek || type == JokerType.serbestDegistirme) {
      state = state!.copyWith(
        phase: GamePhase.selectingJokerTarget,
        pendingJoker: type,
        jokerTargets: [],
      );
      return;
    }

    await _applyJokerAndProcess(type);
  }

  Future<void> onJokerTargetSelected(Position pos) async {
    if (state == null || state!.phase != GamePhase.selectingJokerTarget || state!.pendingJoker == null) return;
    
    final joker = state!.pendingJoker!;
    
    if (joker == JokerType.serbestDegistirme) {
      if (state!.jokerTargets.isEmpty) {
         state = state!.copyWith(jokerTargets: [pos]);
      } else {
         final first = state!.jokerTargets.first;
         if (first.neighbors8(state!.grid.rows, state!.grid.cols).contains(pos)) {
            await _applyJokerAndProcess(joker, targetA: first, targetB: pos);
         } else {
            state = state!.copyWith(jokerTargets: [pos]);
         }
      }
    } else {
       await _applyJokerAndProcess(joker, targetA: pos);
    }
  }

  Future<void> _applyJokerAndProcess(JokerType type, {Position? targetA, Position? targetB}) async {
    final jokerCount = ref.read(ownedJokersProvider)[type.name] ?? 0;
    if (jokerCount <= 0) {
       state = state!.copyWith(phase: GamePhase.waitingForInput, clearPendingJoker: true, jokerTargets: []);
       return;
    }
    
    ref.read(audioProvider).playJoker();
    await ref.read(ownedJokersProvider.notifier).spendJoker(type.name);

    state = state!.copyWith(
      isProcessing: true, 
      phase: GamePhase.processingMatches, 
      clearPendingJoker: true, 
      jokerTargets: []
    );
    
    final res = JokerResolver.apply(state!.grid, type, targetA: targetA, targetB: targetB);
    
    if (res.affected.isNotEmpty) {
       state = state!.copyWith(jokerTargets: res.affected, phase: GamePhase.animatingJoker);
       await Future.delayed(const Duration(milliseconds: 500));
       state = state!.copyWith(jokerTargets: []);
    }
    
    _actionManager.enqueue(const GravityCommand());
    _actionManager.enqueue(const SpawnCommand());
    
    Grid newGrid = await _actionManager.run(res.grid, _GameStateShim(this));
    
    final trie = ref.read(trieProvider).value!;
    final (:count, :resolvedGrid) = await _resolveWordCount(newGrid, trie);
    newGrid = resolvedGrid;
    
    state = state!.copyWith(
      grid: newGrid,
      availableWordCount: count,
      isProcessing: false,
      phase: GamePhase.waitingForInput
    );
  }

  /// Returns the current available-word count, running a shuffle then a full
  /// grid regeneration if the count equals zero after settling.
  Future<({int count, Grid resolvedGrid})> _resolveWordCount(Grid g, dynamic trie) async {
    int count = WordCounter.count(WordScanner(trie).scan(g));
    if (count > 0) return (count: count, resolvedGrid: g);

    // Attempt 1: in-place letter shuffle
    final allPositions = g.allPositions().toList();
    final tiles = allPositions.map((p) => g.at(p)).toList();
    tiles.shuffle();
    final changes = <Position, Tile?>{};
    for (int i = 0; i < allPositions.length; i++) {
      changes[allPositions[i]] = tiles[i];
    }
    Grid shuffled = g.copyWith(changes: changes);
    count = WordCounter.count(WordScanner(trie).scan(shuffled));
    if (count > 0) return (count: count, resolvedGrid: shuffled);

    // Attempt 2: full grid regeneration
    final gen = GridGenerator(trie, LetterGenerator(Random()));
    final fresh = gen.generate(g.rows);
    count = WordCounter.count(WordScanner(trie).scan(fresh));
    return (count: count, resolvedGrid: fresh);
  }
}

final gameProvider = NotifierProvider<GameNotifier, GameState?>(() => GameNotifier());
