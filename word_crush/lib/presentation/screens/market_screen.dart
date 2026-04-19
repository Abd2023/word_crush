import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:word_crush/presentation/providers/gold_provider.dart';
import 'package:word_crush/core/constants/joker_catalog.dart';

class MarketScreen extends ConsumerStatefulWidget {
  const MarketScreen({super.key});

  @override
  ConsumerState<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends ConsumerState<MarketScreen> {
  @override
  Widget build(BuildContext context) {
    final goldRepo = ref.watch(goldRepositoryProvider);
    int gold = goldRepo.getGold();
    final owned = goldRepo.getOwnedJokers();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Market'),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Text('🪙 $gold', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          )
        ],
      ),
      body: ListView.builder(
        itemCount: jokerCatalog.length,
        itemBuilder: (context, index) {
          final joker = jokerCatalog[index];
          final hasOwned = (owned[joker.id.name] ?? 0) > 0;
          final isOneShot = joker.id != JokerType.balik && joker.id != JokerType.tekerlek;
          final canAfford = gold >= joker.price;

          final isDisabled = !canAfford || (isOneShot && hasOwned);

          return ListTile(
             leading: const Icon(Icons.star, color: Colors.orange),
             title: Text(joker.name),
             subtitle: Text('🪙 ${joker.price} ${hasOwned ? "(Sahipsiniz)" : ""}'),
             trailing: ElevatedButton(
               onPressed: isDisabled ? null : () async {
                  await goldRepo.addGold(-joker.price);
                  await goldRepo.addJoker(joker.id.name, 1);
                  if (mounted) setState(() {});
               },
               child: const Text('Satın Al'),
             ),
          );
        },
      ),
    );
  }
}
