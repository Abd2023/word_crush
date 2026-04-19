import 'package:word_crush/core/locale/turkish_locale.dart';
import 'trie_node.dart';

class Trie {
  final TrieNode root = TrieNode();
  final List<String> allWords = [];

  void insert(String word) {
    if (word.isEmpty) return;
    String upper = trUpper(word);
    TrieNode current = root;
    for (int i = 0; i < upper.length; i++) {
      String char = upper[i];
      current.children.putIfAbsent(char, () => TrieNode());
      current = current.children[char]!;
    }
    if (!current.isWord) {
      current.isWord = true;
      allWords.add(upper);
    }
  }

  bool contains(String word) {
    if (word.isEmpty) return false;
    String upper = trUpper(word);
    TrieNode current = root;
    for (int i = 0; i < upper.length; i++) {
      String char = upper[i];
      if (!current.children.containsKey(char)) return false;
      current = current.children[char]!;
    }
    return current.isWord;
  }

  bool hasPrefix(String prefix) {
    if (prefix.isEmpty) return true;
    String upper = trUpper(prefix);
    TrieNode current = root;
    for (int i = 0; i < upper.length; i++) {
      String char = upper[i];
      if (!current.children.containsKey(char)) return false;
      current = current.children[char]!;
    }
    return true;
  }

  TrieNode? walk(String char, TrieNode current) {
    String upper = trUpper(char);
    return current.children[upper];
  }
}
