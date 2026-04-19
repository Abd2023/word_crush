import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:word_crush/data/repositories/gold_repository.dart';
import 'user_provider.dart';

final goldRepositoryProvider = Provider<GoldRepository>((ref) {
  return GoldRepository(
    ref.watch(sharedPreferencesProvider),
    ref.watch(userRepositoryProvider),
  );
});
