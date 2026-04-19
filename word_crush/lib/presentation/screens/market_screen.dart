import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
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
             onTap: () => _showJokerInfoDialog(context, joker),
             horizontalTitleGap: 16,
             leading: const Icon(Icons.info_outline, color: Colors.blueAccent),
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

  void _showJokerInfoDialog(BuildContext context, JokerInfo joker) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(joker.name, textAlign: TextAlign.center),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 80, child: Center(child: _getJokerAnimation(joker.id))),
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

  Widget _getJokerAnimation(JokerType type) {
    switch (type) {
      case JokerType.balik:
        return const Icon(Icons.phishing, size: 64, color: Colors.blue)
               .animate(onPlay: (c) => c.repeat())
               .shakeX(duration: const Duration(seconds: 1));
      case JokerType.tekerlek:
        return const Icon(Icons.cyclone, size: 64, color: Colors.green)
               .animate(onPlay: (c) => c.repeat())
               .rotate(duration: const Duration(seconds: 2));
      case JokerType.lolipop:
        return const Icon(Icons.cookie, size: 64, color: Colors.pink)
               .animate(onPlay: (c) => c.repeat())
               .scale(duration: const Duration(seconds: 1), curve: Curves.easeInOut)
               .then().scale(duration: const Duration(seconds: 1), begin: const Offset(2, 2), end: const Offset(1, 1));
      case JokerType.serbestDegistirme:
        return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
           const Icon(Icons.square, size: 32, color: Colors.orange)
             .animate(onPlay: (c) => c.repeat())
             .moveX(end: 32, duration: const Duration(seconds: 1), curve: Curves.easeInOut)
             .then().moveX(end: 0, duration: const Duration(seconds: 1), curve: Curves.easeInOut),
           const Icon(Icons.square, size: 32, color: Colors.purple)
             .animate(onPlay: (c) => c.repeat())
             .moveX(end: -32, duration: const Duration(seconds: 1), curve: Curves.easeInOut)
             .then().moveX(end: 0, duration: const Duration(seconds: 1), curve: Curves.easeInOut)
        ]);
      case JokerType.harfKaristirma:
        return const Icon(Icons.shuffle, size: 64, color: Colors.amber)
               .animate(onPlay: (c) => c.repeat())
               .shake(duration: const Duration(seconds: 1));
      case JokerType.partiGuclendiricisi:
        return const Icon(Icons.celebration, size: 64, color: Colors.red)
               .animate(onPlay: (c) => c.repeat())
               .scaleXY(end: 1.5, duration: const Duration(milliseconds: 500))
               .then().scaleXY(end: 1/1.5, duration: const Duration(milliseconds: 500));
    }
  }
}
