import 'package:flutter_test/flutter_test.dart';
import 'package:word_crush/data/models/game_record.dart';

// The aggregation logic mirrors _ScoreSummary.from() in score_table_screen.dart.
// We test it in pure Dart so no Flutter widgets are needed.
class ScoreSummary {
  final int totalGames;
  final int highScore;
  final int avgScore;
  final int totalWords;
  final String longestWord;
  final int totalSeconds;

  const ScoreSummary({
    required this.totalGames,
    required this.highScore,
    required this.avgScore,
    required this.totalWords,
    required this.longestWord,
    required this.totalSeconds,
  });

  static ScoreSummary from(List<GameRecord> records) {
    if (records.isEmpty) {
      return const ScoreSummary(
          totalGames: 0, highScore: 0, avgScore: 0,
          totalWords: 0, longestWord: '', totalSeconds: 0);
    }
    final high = records.map((r) => r.finalScore).reduce((a, b) => a > b ? a : b);
    final avg  = (records.map((r) => r.finalScore).reduce((a, b) => a + b) / records.length).round();
    final words = records.map((r) => r.wordCount).reduce((a, b) => a + b);
    final longest = records
        .map((r) => r.longestWord)
        .reduce((a, b) => a.length >= b.length ? a : b);
    final secs = records.map((r) => r.durationSeconds).reduce((a, b) => a + b);
    return ScoreSummary(
        totalGames: records.length,
        highScore: high,
        avgScore: avg,
        totalWords: words,
        longestWord: longest,
        totalSeconds: secs);
  }

  String get formattedTime {
    final h = totalSeconds ~/ 3600;
    final m = (totalSeconds % 3600) ~/ 60;
    if (h > 0) return '$h saat $m dakika';
    if (m > 0) return '$m dakika';
    return '$totalSeconds saniye';
  }
}

// Fixture records
final _fixture = [
  GameRecord(
    id: '1',
    dateMillis: 1000000,
    gridSize: 6,
    finalScore: 8450,
    wordCount: 12,
    longestWord: 'MANZARA',
    durationSeconds: 324,
    username: 'test_user',
  ),
  GameRecord(
    id: '2',
    dateMillis: 2000000, // newer → should come first in list()
    gridSize: 8,
    finalScore: 14250,
    wordCount: 18,
    longestWord: 'KAHRAMAN',
    durationSeconds: 540,
    username: 'test_user',
  ),
  GameRecord(
    id: '3',
    dateMillis: 500000,
    gridSize: 6,
    finalScore: 6120,
    wordCount: 9,
    longestWord: 'DAL',
    durationSeconds: 225,
    username: 'test_user',
  ),
];

void main() {
  group('ScoreSummary aggregation', () {
    late ScoreSummary s;

    setUpAll(() {
      s = ScoreSummary.from(_fixture);
    });

    test('totalGames', () => expect(s.totalGames, 3));

    test('highScore picks maximum', () => expect(s.highScore, 14250));

    test('avgScore rounds correctly', () {
      // (8450 + 14250 + 6120) / 3 = 28820 / 3 = 9606.67 → 9607
      expect(s.avgScore, 9607);
    });

    test('totalWords sums correctly', () => expect(s.totalWords, 39));

    test('longestWord picks longest string', () => expect(s.longestWord, 'KAHRAMAN'));

    test('totalSeconds sums all durations', () {
      expect(s.totalSeconds, 324 + 540 + 225); // 1089
    });

    test('formattedTime for < 1 hour', () {
      // 1089 seconds = 18 min 9 sec → "18 dakika"
      expect(s.formattedTime, '18 dakika');
    });

    test('formattedTime for >= 1 hour', () {
      final big = ScoreSummary(
          totalGames: 1, highScore: 0, avgScore: 0,
          totalWords: 0, longestWord: '', totalSeconds: 7520);
      // 7520 seconds = 2h 5m
      expect(big.formattedTime, '2 saat 5 dakika');
    });

    test('empty list returns zeros', () {
      final empty = ScoreSummary.from([]);
      expect(empty.totalGames, 0);
      expect(empty.highScore, 0);
      expect(empty.longestWord, '');
    });

    test('newest-first ordering of fixture (sorted by dateMillis desc)', () {
      final sorted = List<GameRecord>.from(_fixture)
        ..sort((a, b) => b.dateMillis.compareTo(a.dateMillis));
      expect(sorted.first.id, '2');
      expect(sorted.last.id, '3');
    });
  });
}
