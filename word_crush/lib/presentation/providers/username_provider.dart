import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:word_crush/presentation/providers/user_provider.dart';

class UsernameNotifier extends Notifier<String> {
  @override
  String build() {
    return ref.watch(userRepositoryProvider).getUsername() ?? 'Oyuncu';
  }

  void updateUsername(String newName) {
    state = newName;
  }
}

final usernameProvider = NotifierProvider<UsernameNotifier, String>(() {
  return UsernameNotifier();
});
