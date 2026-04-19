import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:word_crush/data/repositories/game_history_repository.dart';
import 'package:word_crush/presentation/providers/user_provider.dart';

final historyBoxProvider = Provider<Box<Map>>((ref) => throw UnimplementedError());

final gameHistoryRepositoryProvider = Provider<GameHistoryRepository>((ref) {
  return GameHistoryRepository(
    ref.watch(historyBoxProvider),
    ref.watch(userRepositoryProvider),
  );
});
