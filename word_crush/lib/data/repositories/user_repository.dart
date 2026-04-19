import 'package:shared_preferences/shared_preferences.dart';

class UserRepository {
  final SharedPreferences prefs;
  
  UserRepository(this.prefs);

  String? getUsername() {
    return prefs.getString('username');
  }

  Future<void> setUsername(String username) async {
    await prefs.setString('username', username);
  }
}
