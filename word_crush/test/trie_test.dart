import 'package:flutter_test/flutter_test.dart';
import 'package:word_crush/data/trie/trie.dart';
import 'package:word_crush/data/trie/trie_loader.dart';
import 'package:flutter/widgets.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Trie basic operations', () {
    final trie = Trie();
    trie.insert('ELMA');
    trie.insert('EL');
    trie.insert('EV');

    expect(trie.contains('ELMA'), isTrue);
    expect(trie.contains('ELM'), isFalse);
    expect(trie.hasPrefix('EL'), isTrue);
  });

  testWidgets('Smoke test: load real asset', (WidgetTester tester) async {
    final trie = await TrieLoader.load();
    expect(trie.contains('SORU'), isTrue);
    expect(trie.contains('KELİME'), isTrue);
  });
}
