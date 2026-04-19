import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:word_crush/data/repositories/gold_repository.dart';
import 'user_provider.dart';

import 'package:word_crush/presentation/providers/username_provider.dart';

final goldRepositoryProvider = Provider<GoldRepository>((ref) {
  ref.watch(usernameProvider);
  return GoldRepository(
    ref.watch(sharedPreferencesProvider),
    ref.watch(userRepositoryProvider),
  );
});

class GoldCountNotifier extends Notifier<int> {
  @override
  int build() => ref.watch(goldRepositoryProvider).getGold();
  
  Future<void> addGold(int amount) async {
    await ref.read(goldRepositoryProvider).addGold(amount);
    state = ref.read(goldRepositoryProvider).getGold();
  }
}

class OwnedJokersNotifier extends Notifier<Map<String, int>> {
  @override
  Map<String, int> build() => ref.watch(goldRepositoryProvider).getOwnedJokers();

  Future<void> spendJoker(String jokerId) async {
    await ref.read(goldRepositoryProvider).spendJoker(jokerId);
    state = ref.read(goldRepositoryProvider).getOwnedJokers();
  }

  Future<void> addJoker(String jokerId, int count) async {
    await ref.read(goldRepositoryProvider).addJoker(jokerId, count);
    state = ref.read(goldRepositoryProvider).getOwnedJokers();
  }
}

final goldCountProvider = NotifierProvider<GoldCountNotifier, int>(() => GoldCountNotifier());
final ownedJokersProvider = NotifierProvider<OwnedJokersNotifier, Map<String, int>>(() => OwnedJokersNotifier());
