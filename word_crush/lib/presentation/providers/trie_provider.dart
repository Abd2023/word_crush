import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:word_crush/data/trie/trie.dart';
import 'package:word_crush/data/trie/trie_loader.dart';

final trieProvider = FutureProvider<Trie>((ref) async {
  return await TrieLoader.load();
});
