import 'package:word_crush/data/trie/trie.dart';
import 'package:word_crush/data/trie/trie_node.dart';
import 'package:word_crush/domain/models/grid.dart';
import 'package:word_crush/domain/models/position.dart';
import 'package:word_crush/domain/models/word_match.dart';
import 'package:word_crush/core/locale/turkish_locale.dart';

class WordScanner {
  final Trie trie;

  WordScanner(this.trie);

  List<WordMatch> scan(Grid grid) {
    final List<WordMatch> matches = [];
    final Set<String> foundWords = {};

    for (int r = 0; r < grid.rows; r++) {
      for (int c = 0; c < grid.cols; c++) {
        final pos = Position(r, c);
        final tile = grid.at(pos);
        if (tile == null) continue;

        TrieNode? node = trie.walk(tile.letter, trie.root);
        if (node != null) {
          _dfs(grid, pos, node, [pos], trUpper(tile.letter), matches, foundWords);
        }
      }
    }
    return matches;
  }

  void _dfs(
    Grid grid,
    Position currentPos,
    TrieNode currentNode,
    List<Position> currentPath,
    String currentWord,
    List<WordMatch> matches,
    Set<String> foundWords,
  ) {
    if (currentNode.isWord && currentWord.length >= 3) {
      if (!foundWords.contains(currentWord)) {
        foundWords.add(currentWord);
        matches.add(WordMatch(path: List.from(currentPath), word: currentWord));
      }
    }

    if (currentPath.length >= 12) return;

    for (Position nextPos in currentPos.neighbors8(grid.rows, grid.cols)) {
      if (currentPath.contains(nextPos)) continue;

      final tile = grid.at(nextPos);
      if (tile == null) continue;

      TrieNode? nextNode = trie.walk(tile.letter, currentNode);
      if (nextNode != null) {
        currentPath.add(nextPos);
        _dfs(grid, nextPos, nextNode, currentPath, currentWord + trUpper(tile.letter), matches, foundWords);
        currentPath.removeLast();
      }
    }
  }

  int countWordsBy(Grid grid) {
    return scan(grid).length;
  }
}
