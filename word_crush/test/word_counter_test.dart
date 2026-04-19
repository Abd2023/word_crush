import 'package:flutter_test/flutter_test.dart';
import 'package:word_crush/domain/grid/word_counter.dart';
import 'package:word_crush/domain/models/position.dart';
import 'package:word_crush/domain/models/word_match.dart';

void main() {
  test('WordCounter counts non-overlapping components accurately', () {
    final pA = const Position(0,0);
    final pB = const Position(0,1);
    final pC = const Position(0,2);
    final pD = const Position(1,0);
    final pE = const Position(1,1);
    final pF = const Position(1,2);
    final pG = const Position(2,0);

    final matches1 = [
      WordMatch(path: [pA, pB, pC], word: 'ABC'),
      WordMatch(path: [pD, pE, pF], word: 'DEF'),
      WordMatch(path: [pA, pD, pG], word: 'ADG'),
    ];
    
    expect(WordCounter.count(matches1), 2);

    final matches2 = [
      WordMatch(path: [pA, pB, pC], word: 'ABC'),
      WordMatch(path: [pA, pB, pC], word: 'CAB'),
    ];
    expect(WordCounter.count(matches2), 1);

    expect(WordCounter.count([]), 0);
  });

  test('WordCounter runs fast on 200 matches', () {
    final matches = <WordMatch>[];
    for (int i = 0; i < 200; i++) {
        final path = [Position(i % 10, i ~/ 10), Position((i+1) % 10, i ~/ 10)];
        matches.add(WordMatch(path: path, word: 'W_$i'));
    }

    // Warm up JIT
    WordCounter.count(matches);

    final stopwatch = Stopwatch()..start();
    final count = WordCounter.count(matches);
    stopwatch.stop();

    expect(stopwatch.elapsedMilliseconds, lessThan(5));
    expect(count, greaterThan(0));
  });
}
