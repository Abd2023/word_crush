import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:word_crush/presentation/providers/gold_provider.dart';
import 'package:word_crush/core/constants/joker_catalog.dart';
import 'package:word_crush/presentation/widgets/joker_preview_animation.dart';

class MarketScreen extends ConsumerStatefulWidget {
  const MarketScreen({super.key});

  @override
  ConsumerState<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends ConsumerState<MarketScreen> {
  @override
  Widget build(BuildContext context) {
    final gold = ref.watch(goldCountProvider);
    final owned = ref.watch(ownedJokersProvider);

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
             onTap: () => _showJokerInfoDialog(context, joker),
             horizontalTitleGap: 16,
             leading: const Icon(Icons.info_outline, color: Colors.blueAccent),
             title: Text(joker.name),
             subtitle: Text('🪙 ${joker.price} ${hasOwned ? "(Sahipsiniz)" : ""}'),
               trailing: ElevatedButton(
                 onPressed: isDisabled ? null : () async {
                    await ref.read(goldCountProvider.notifier).addGold(-joker.price);
                    await ref.read(ownedJokersProvider.notifier).addJoker(joker.id.name, 1);
                 },
                 child: const Text('Satın Al'),
               ),
          );
        },
      ),
    );
  }

  void _showJokerInfoDialog(BuildContext context, JokerInfo joker) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(joker.name, textAlign: TextAlign.center),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              JokerPreviewAnimation(type: joker.id),
              const SizedBox(height: 24),
              Text(_getJokerDescription(joker.id), textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Anladım')),
          ],
        );
      }
    );
  }

  String _getJokerDescription(JokerType type) {
    switch (type) {
      case JokerType.balik: return "Rastgele olarak harfleri yok etmektedir. Rastgele yok olan harflerin üzerindeki harfler aşağıya düşmektedir.";
      case JokerType.tekerlek: return "Seçilen harfin bulunduğu satır ve sütundaki tüm harfler yok olmaktadır.";
      case JokerType.lolipop: return "Seçilen bir harfi yok etmek için kullanılmaktadır. Bu harf yok olduğunda yukarısındaki kelimeler aşağı düşmektedir.";
      case JokerType.serbestDegistirme: return "Birbirine temas eden iki harfin yer değiştirilmesini sağlamaktadır.";
      case JokerType.harfKaristirma: return "Bu özellik seçildiğinde gridde bulunan harflerin rastgele bir şekilde karıştırılmasını sağlamaktadır.";
      case JokerType.partiGuclendiricisi: return "Bu özellik seçildiğinde gridde bulunan 10 harf yok edilir ve aşağıya düşer.";
    }
  }
}
