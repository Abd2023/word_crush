import 'dart:math';
import 'package:word_crush/data/trie/trie.dart';
import 'package:word_crush/domain/grid/letter_generator.dart';
import 'package:word_crush/domain/grid/word_scanner.dart';
import 'package:word_crush/domain/models/grid.dart';
import 'package:word_crush/domain/models/tile.dart';

class _Placement {
  final int r;
  final int c;
  final int dr;
  final int dc;

  const _Placement(this.r, this.c, this.dr, this.dc);
}

class GridGenerator {
  final Trie trie;
  final LetterGenerator letterGen;
  
  GridGenerator(this.trie, this.letterGen);

  Grid generate(int size, {int seedWords = 3, int? rngSeed}) {
    final rng = rngSeed != null ? Random(rngSeed) : Random();
    final activeLetterGen = rngSeed != null ? LetterGenerator(rng) : letterGen;
    
    if (trie.allWords.isEmpty) {
      return _generateRandomFill(size, activeLetterGen);
    }
    
    int maxOverallRetries = 10;
    for (int overall = 0; overall < maxOverallRetries; overall++) {
      final availableWords = trie.allWords;
      final wordsToPlace = <String>[];
      int failedPicks = 0;
      
      while(wordsToPlace.length < seedWords && failedPicks < 100) {
        String candidate = availableWords[rng.nextInt(availableWords.length)];
        if (candidate.length >= 3 && candidate.length <= min(7, size)) {
          wordsToPlace.add(candidate);
        } else {
          failedPicks++;
        }
      }

      int backtrackSteps = 0;
      List<List<String?>> board = List.generate(size, (_) => List.filled(size, null));
      List<_Placement> currentPlacements = [];
      List<List<_Placement>> failedPlacementsList = List.generate(wordsToPlace.length, (_) => []);

      int wordIdx = 0;
      bool hardRestart = false;

      while (wordIdx < wordsToPlace.length && backtrackSteps < 200) {
        String word = wordsToPlace[wordIdx];
        final possible = _getAllPlacements(size, word, board);
        possible.shuffle(rng);
        
        final failedForThisLevel = failedPlacementsList[wordIdx];
        _Placement? chosen;
        
        for (var p in possible) {
          bool alreadyFailed = false;
          for (var fp in failedForThisLevel) {
            if (fp.r == p.r && fp.c == p.c && fp.dr == p.dr && fp.dc == p.dc) {
              alreadyFailed = true;
              break;
            }
          }
          if (!alreadyFailed) {
            chosen = p;
            break;
          }
        }

        if (chosen != null) {
          currentPlacements.add(chosen);
          _applyPlacement(board, word, chosen);
          wordIdx++;
        } else {
          backtrackSteps++;
          failedPlacementsList[wordIdx].clear();
          if (wordIdx == 0) {
            hardRestart = true;
            break; // Impossible to place 1st word, force restart outer loop
          } else {
            wordIdx--;
            final p = currentPlacements.removeLast();
            
            // Rebuild board from scratch up to wordIdx (cannot undo overlaps cleanly)
            board = List.generate(size, (_) => List.filled(size, null));
            for (int i = 0; i < wordIdx; i++) {
              _applyPlacement(board, wordsToPlace[i], currentPlacements[i]);
            }
            failedPlacementsList[wordIdx].add(p);
          }
        }
      }

      if (wordIdx == wordsToPlace.length && !hardRestart) {
        int idCounter = 0;
        final cells = List.generate(size, (r) => List.generate(size, (c) {
          String letter = board[r][c] ?? activeLetterGen.pick();
          return Tile(letter: letter, id: ++idCounter);
        }));
        
        final grid = Grid(cells);
        final scanner = WordScanner(trie);
        if (scanner.scan(grid).isNotEmpty) {
          return grid;
        }
      }
    }
    
    // Fallback exactly to fully random if graph mathematically impossible
    return _generateRandomFill(size, activeLetterGen);
  }

  Grid _generateRandomFill(int size, LetterGenerator gen) {
    int idCounter = 0;
    final cells = List.generate(size, (r) => List.generate(size, (c) {
      return Tile(letter: gen.pick(), id: ++idCounter);
    }));
    return Grid(cells);
  }

  void _applyPlacement(List<List<String?>> board, String word, _Placement p) {
    for (int i = 0; i < word.length; i++) {
      board[p.r + p.dr * i][p.c + p.dc * i] = word[i];
    }
  }

  List<_Placement> _getAllPlacements(int size, String word, List<List<String?>> board) {
    int len = word.length;
    List<_Placement> valid = [];
    final dirs = const [
      [0,1], [1,0], [1,1], [1,-1],
      [0,-1], [-1,0], [-1,-1], [-1,1]
    ];
    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        for (var dir in dirs) {
          int dr = dir[0];
          int dc = dir[1];
          int endR = r + dr * (len - 1);
          int endC = c + dc * (len - 1);
          if (endR >= 0 && endR < size && endC >= 0 && endC < size) {
            bool fits = true;
            for (int i = 0; i < len; i++) {
              int rr = r + dr * i;
              int cc = c + dc * i;
              String? existing = board[rr][cc];
              if (existing != null && existing != word[i]) {
                fits = false;
                break;
              }
            }
            if (fits) valid.add(_Placement(r, c, dr, dc));
          }
        }
      }
    }
    return valid;
  }
}
