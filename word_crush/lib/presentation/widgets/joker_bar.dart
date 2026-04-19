import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:word_crush/presentation/providers/gold_provider.dart';
import 'package:word_crush/presentation/providers/game_provider.dart';
import 'package:word_crush/core/constants/joker_catalog.dart';

class JokerBar extends ConsumerWidget {
  const JokerBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goldRepo = ref.watch(goldRepositoryProvider);
    final owned = goldRepo.getOwnedJokers();
    
    final jokersToShow = jokerCatalog.where((j) => (owned[j.id.name] ?? 0) > 0 || j.id == JokerType.balik || j.id == JokerType.tekerlek).toList();

    if (jokersToShow.isEmpty) return const SizedBox();

    return SizedBox(
      height: 70,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: jokersToShow.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final joker = jokersToShow[index];
          final count = owned[joker.id.name] ?? 0;
          
          return _JokerButton(
            joker: joker,
            count: count,
            onTap: () {
               ref.read(gameProvider.notifier).useJoker(joker.id);
            },
          );
        },
      ),
    );
  }
}

class _JokerButton extends StatelessWidget {
  final JokerInfo joker;
  final int count;
  final VoidCallback onTap;

  const _JokerButton({required this.joker, required this.count, required this.onTap});

  @override
  Widget build(BuildContext context) {
    IconData icon = Icons.star;
    if (joker.id == JokerType.balik) icon = Icons.phishing;
    if (joker.id == JokerType.tekerlek) icon = Icons.cyclone;
    if (joker.id == JokerType.lolipop) icon = Icons.cookie;
    if (joker.id == JokerType.serbestDegistirme) icon = Icons.swap_horiz;
    if (joker.id == JokerType.harfKaristirma) icon = Icons.shuffle;
    if (joker.id == JokerType.partiGuclendiricisi) icon = Icons.celebration;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 64,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary, size: 32),
            if (count > 0)
              Positioned(
                top: 4,
                right: 4,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.error,
                    shape: BoxShape.circle,
                  ),
                  child: Text('$count', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
