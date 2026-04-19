import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:word_crush/data/repositories/user_repository.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) => throw UnimplementedError());

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository(ref.watch(sharedPreferencesProvider));
});
