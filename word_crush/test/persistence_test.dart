import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:word_crush/data/models/game_record.dart';
import 'package:word_crush/data/repositories/user_repository.dart';
import 'package:word_crush/data/repositories/gold_repository.dart';
import 'package:word_crush/data/repositories/game_history_repository.dart';

void main() {
  test('UserRepository persists username', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = UserRepository(prefs);
    
    expect(repo.getUsername(), isNull);
    await repo.setUsername('test_user');
    expect(repo.getUsername(), 'test_user');
  });

  test('GoldRepository persists gold and jokers', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final userRepo = UserRepository(prefs);
    await userRepo.setUsername('test_user');
    final repo = GoldRepository(prefs, userRepo);
    
    await repo.addGold(150);
    expect(repo.getGold(), 150);
    
    await repo.addJoker('bomb', 2);
    expect(repo.getOwnedJokers()['bomb'], 2);
    
    await repo.spendJoker('bomb');
    expect(repo.getOwnedJokers()['bomb'], 1);
  });

  test('GameHistoryRepository round-trip using mock Hive', () async {
    Hive.init('.');
    final box = await Hive.openBox<Map>('test_history');
    await box.clear();
    
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final userRepo = UserRepository(prefs);
    await userRepo.setUsername('test_user');
    
    final repo = GameHistoryRepository(box, userRepo);
    final record = GameRecord(
      id: 'abc',
      dateMillis: 1000,
      gridSize: 6,
      finalScore: 100,
      wordCount: 5,
      longestWord: 'KEDİ',
      durationSeconds: 30,
      username: 'test_user',
    );
    
    await repo.add(record);
    
    final results = repo.list();
    expect(results.length, 1);
    expect(results.first.longestWord, 'KEDİ');
    
    await box.close();
    
    final reopenedBox = await Hive.openBox<Map>('test_history');
    final repo2 = GameHistoryRepository(reopenedBox, userRepo);
    final results2 = repo2.list();
    
    expect(results2.length, 1);
    expect(results2.first.id, 'abc');
    expect(results2.first.finalScore, 100);
    
    await reopenedBox.clear();
  });
}
