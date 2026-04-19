import 'package:hive/hive.dart';
import 'package:word_crush/data/models/game_record.dart';
import 'package:word_crush/data/repositories/user_repository.dart';

class GameHistoryRepository {
  final Box<Map> box;
  final UserRepository userRepo;
  
  GameHistoryRepository(this.box, this.userRepo);

  String get _username => userRepo.getUsername() ?? 'unknown';

  Future<void> add(GameRecord r) async {
    await box.put(r.id, r.toMap());
  }

  List<GameRecord> list() {
    final curUser = _username;
    final results = box.values
        .map((v) => GameRecord.fromMap(v))
        .where((r) => r.username == curUser)
        .toList();
    results.sort((a, b) => b.dateMillis.compareTo(a.dateMillis));
    return results;
  }
}
