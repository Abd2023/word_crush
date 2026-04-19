import 'package:flutter/material.dart';

class ScoreHeader extends StatelessWidget {
  const ScoreHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Text('Puan: 0'),
          Text('Hamle: 15'),
          Text('Bulunacak: 0'),
        ],
      ),
    );
  }
}
