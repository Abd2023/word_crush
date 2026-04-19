import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:word_crush/presentation/providers/game_provider.dart';

class ScoreHeader extends ConsumerWidget {
  const ScoreHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameProvider);
    if (state == null) return const SizedBox();

    return Row(
      children: [
        _buildHudItem(context, 'Puan', '${state.score}', Icons.star, Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        _buildHudItem(context, 'Hamle', '${state.movesLeft}', Icons.timelapse, Theme.of(context).colorScheme.secondary),
        const SizedBox(width: 8),
        _buildHudItem(context, 'Bulunacak', '${state.availableWordCount}', Icons.search, Theme.of(context).colorScheme.tertiary),
      ],
    );
  }

  Widget _buildHudItem(BuildContext context, String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label, style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                const SizedBox(height: 4),
                Text(value, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900, color: color)),
              ],
            ),
            Positioned(
              right: -10,
              bottom: -10,
              child: Icon(icon, size: 48, color: color.withOpacity(0.08)),
            ),
          ],
        ),
      ),
    );
  }
}
