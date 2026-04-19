import 'package:hive/hive.dart';
import 'package:word_crush/data/models/game_record.dart';

class GameHistoryRepository {
  final Box<Map> box;
  
  GameHistoryRepository(this.box);

  Future<void> add(GameRecord r) async {
    await box.put(r.id, r.toMap());
  }

  List<GameRecord> list() {
    final results = box.values.map((v) => GameRecord.fromMap(v)).toList();
    results.sort((a, b) => b.dateMillis.compareTo(a.dateMillis));
    return results;
  }
}
