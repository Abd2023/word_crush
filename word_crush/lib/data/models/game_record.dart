class GameRecord {
  final String id;
  final int dateMillis;
  final int gridSize;
  final int finalScore;
  final int wordCount;
  final String longestWord;
  final int durationSeconds;
  final String username;

  const GameRecord({
    required this.id,
    required this.dateMillis,
    required this.gridSize,
    required this.finalScore,
    required this.wordCount,
    required this.longestWord,
    required this.durationSeconds,
    required this.username,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'dateMillis': dateMillis,
      'gridSize': gridSize,
      'finalScore': finalScore,
      'wordCount': wordCount,
      'longestWord': longestWord,
      'durationSeconds': durationSeconds,
      'username': username,
    };
  }

  factory GameRecord.fromMap(Map<dynamic, dynamic> map) {
    return GameRecord(
      id: map['id'] as String,
      dateMillis: map['dateMillis'] as int,
      gridSize: map['gridSize'] as int,
      finalScore: map['finalScore'] as int,
      wordCount: map['wordCount'] as int,
      longestWord: map['longestWord'] as String,
      durationSeconds: map['durationSeconds'] as int,
      username: map['username'] as String? ?? 'unknown',
    );
  }
}
