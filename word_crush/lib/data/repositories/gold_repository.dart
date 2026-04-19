import 'package:shared_preferences/shared_preferences.dart';
import 'package:word_crush/data/repositories/user_repository.dart';
import 'package:word_crush/core/constants/game_constants.dart';
import 'dart:convert';

class GoldRepository {
  final SharedPreferences prefs;
  final UserRepository userRepo;
  
  GoldRepository(this.prefs, this.userRepo);

  String get _username => userRepo.getUsername() ?? 'unknown';
  String get _goldKey => '${_username}_gold';
  String get _jokersKey => '${_username}_owned_jokers';

  int getGold() {
    return prefs.getInt(_goldKey) ?? startingGold;
  }

  Future<void> addGold(int amount) async {
    int current = getGold();
    await prefs.setInt(_goldKey, current + amount);
  }

  Future<void> setGold(int amount) async {
    await prefs.setInt(_goldKey, amount);
  }

  Map<String, int> getOwnedJokers() {
    String? jsonStr = prefs.getString(_jokersKey);
    if (jsonStr == null) return {};
    return Map<String, int>.from(jsonDecode(jsonStr));
  }

  Future<void> addJoker(String jokerId, int count) async {
    final jokers = getOwnedJokers();
    jokers[jokerId] = (jokers[jokerId] ?? 0) + count;
    await prefs.setString(_jokersKey, jsonEncode(jokers));
  }

  Future<void> spendJoker(String jokerId) async {
    final jokers = getOwnedJokers();
    int current = jokers[jokerId] ?? 0;
    if (current > 0) {
      jokers[jokerId] = current - 1;
      await prefs.setString(_jokersKey, jsonEncode(jokers));
    }
  }
}
