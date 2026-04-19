import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:word_crush/presentation/providers/game_provider.dart';
import 'package:word_crush/presentation/widgets/grid_view.dart';
import 'package:word_crush/presentation/widgets/score_header.dart';
import 'package:word_crush/presentation/widgets/joker_bar.dart';
import 'package:word_crush/presentation/widgets/confirm_exit_dialog.dart';
import 'package:word_crush/presentation/screens/new_game_screen.dart';
import 'package:word_crush/presentation/providers/audio_provider.dart';

class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key});

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      final args = ModalRoute.of(context)?.settings.arguments;
      int size = 6;
      int moves = 15;
      if (args is GameConfig) {
         size = args.gridSize;
         moves = args.moves;
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(gameProvider.notifier).startGame(size, moves);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gameProvider);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, dynamic) async {
        if (didPop) return;
        final confirm = await showDialog<bool>(
          context: context,
          builder: (ctx) => const ConfirmExitDialog(),
        );
        if (confirm == true && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Oyun Alanı', style: TextStyle(fontStyle: FontStyle.italic, fontWeight: FontWeight.w900)),
          centerTitle: true,
          actions: [
            IconButton(
              icon: Icon(ref.watch(audioProvider).isMuted ? Icons.volume_off : Icons.volume_up),
              color: Theme.of(context).colorScheme.primary,
              onPressed: () {
                ref.read(audioProvider).toggleAllMute();
                setState(() {});
              },
            ),
          ],
        ),
        body: SafeArea(
          child: state == null 
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    child: ScoreHeader(),
                  ),
                  const SizedBox(height: 16),
                  
                  if (state.currentWord.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(32),
                      ),
                      child: Text(
                        state.currentWord, 
                        style: TextStyle(
                          fontSize: 24, 
                          fontWeight: FontWeight.bold, 
                          letterSpacing: 2, 
                          color: Theme.of(context).colorScheme.onPrimaryContainer
                        )
                      ),
                    )
                  else 
                    const SizedBox(height: 48), 
                    
                  const SizedBox(height: 16),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.0),
                    child: GameGridView(),
                  ),
                  const Spacer(),
                  const JokerBar(),
                  const SizedBox(height: 16),
                ],
              ),
        ),
      ),
    );
  }
}
