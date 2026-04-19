import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:word_crush/presentation/providers/game_provider.dart';
import 'package:word_crush/domain/grid/word_scanner.dart';
import 'package:word_crush/domain/grid/word_counter.dart';
import 'package:word_crush/presentation/providers/trie_provider.dart';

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
        _buildHudItem(context, 'Bulunacak', '${state.availableWordCount}', Icons.search, Theme.of(context).colorScheme.tertiary, onTap: () => _showWordsDialog(context, ref, state)),
      ],
    );
  }

  void _showWordsDialog(BuildContext context, WidgetRef ref, GameState state) {
    final trie = ref.read(trieProvider).value;
    if (trie == null) return;
    final allMatches = WordScanner(trie).scan(state.grid);
    final independentMatches = WordCounter.getIndependentSet(allMatches);
    final words = independentMatches.map((m) => m.word).toList()..sort();

    if (words.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Boardda bulunabilecek kelime yok!')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) {
         return AlertDialog(
            title: const Text('Olası Kelimeler (Hile!)'),
            content: SizedBox(
               width: double.maxFinite,
               child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: words.length,
                  itemBuilder: (context, index) => ListTile(
                     title: Text(words[index], style: const TextStyle(fontWeight: FontWeight.bold)),
                     leading: const Icon(Icons.travel_explore, color: Colors.blueAccent),
                  ),
               ),
            ),
            actions: [
               TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Kapat')),
            ],
         );
      }
    );
  }

  Widget _buildHudItem(BuildContext context, String label, String value, IconData icon, Color color, {VoidCallback? onTap}) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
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
      ),
    );
  }
}
