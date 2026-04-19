import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:word_crush/presentation/providers/history_provider.dart';

class ScoreTableScreen extends ConsumerWidget {
  const ScoreTableScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyRepo = ref.watch(gameHistoryRepositoryProvider);
    final history = historyRepo.list();
    
    int totalGames = history.length;
    int highestScore = history.isEmpty ? 0 : history.map((e) => e.finalScore).reduce((a, b) => a > b ? a : b);
    double avgScore = history.isEmpty ? 0 : history.map((e) => e.finalScore).reduce((a, b) => a + b) / totalGames;
    int totalWords = history.isEmpty ? 0 : history.map((e) => e.wordCount).reduce((a, b) => a + b);
    String longestWord = history.isEmpty ? '' : history.reduce((a, b) => a.longestWord.length > b.longestWord.length ? a : b).longestWord;

    return Scaffold(
      appBar: AppBar(title: const Text('Skor Tablosu')),
      body: Column(
        children: [
          Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                   Text('Performans Özeti', style: Theme.of(context).textTheme.titleLarge),
                   Text('Toplam Oyun: $totalGames'),
                   Text('En Yüksek Puan: $highestScore'),
                   Text('Ortalama Puan: ${avgScore.toStringAsFixed(1)}'),
                   Text('Toplam Bulunan Kelime: $totalWords'),
                   Text('En Uzun Kelime: $longestWord'),
                ]
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: history.length,
              itemBuilder: (context, index) {
                final r = history[index];
                return ListTile(
                  title: Text('Skor: ${r.finalScore} (${r.gridSize}x${r.gridSize})'),
                  subtitle: Text('Kelime: ${r.wordCount} | En Uzun: ${r.longestWord}'),
                  trailing: Text('${r.durationSeconds}sn'),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
