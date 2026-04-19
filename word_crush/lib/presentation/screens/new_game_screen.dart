import 'package:flutter/material.dart';

class GameConfig {
  final int gridSize;
  final int moves;
  GameConfig(this.gridSize, this.moves);
}

class NewGameScreen extends StatefulWidget {
  const NewGameScreen({super.key});

  @override
  State<NewGameScreen> createState() => _NewGameScreenState();
}

class _NewGameScreenState extends State<NewGameScreen> {
  int _gridSize = 6;
  int _moves = 15;

  void _start() {
    Navigator.pushNamed(context, '/game', arguments: GameConfig(_gridSize, _moves));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Yeni Oyun')),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('Grid Boyutu: ${_gridSize}x$_gridSize', style: Theme.of(context).textTheme.titleLarge),
          Slider(
            value: _gridSize.toDouble(),
            min: 6, max: 10, divisions: 2,
            onChanged: (v) => setState(() => _gridSize = v.toInt()),
          ),
          const SizedBox(height: 32),
          Text('Hamle Sayısı: $_moves', style: Theme.of(context).textTheme.titleLarge),
          Slider(
            value: _moves.toDouble(),
            min: 15, max: 25, divisions: 2,
            onChanged: (v) => setState(() => _moves = v.toInt()),
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: _start,
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              child: Text('Başla'),
            ),
          )
        ],
      ),
    );
  }
}
