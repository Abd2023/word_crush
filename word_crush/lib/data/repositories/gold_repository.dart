import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class GoldRepository {
  final SharedPreferences prefs;
  
  GoldRepository(this.prefs);

  int getGold() {
    return prefs.getInt('gold') ?? 0;
  }

  Future<void> addGold(int amount) async {
    int current = getGold();
    await prefs.setInt('gold', current + amount);
  }

  Future<void> setGold(int amount) async {
    await prefs.setInt('gold', amount);
  }

  Map<String, int> getOwnedJokers() {
    String? jsonStr = prefs.getString('owned_jokers');
    if (jsonStr == null) return {};
    return Map<String, int>.from(jsonDecode(jsonStr));
  }

  Future<void> addJoker(String jokerId, int count) async {
    final jokers = getOwnedJokers();
    jokers[jokerId] = (jokers[jokerId] ?? 0) + count;
    await prefs.setString('owned_jokers', jsonEncode(jokers));
  }

  Future<void> spendJoker(String jokerId) async {
    final jokers = getOwnedJokers();
    int current = jokers[jokerId] ?? 0;
    if (current > 0) {
      jokers[jokerId] = current - 1;
      await prefs.setString('owned_jokers', jsonEncode(jokers));
    }
  }
}
