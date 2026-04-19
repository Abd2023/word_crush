import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:word_crush/domain/models/position.dart';
import 'package:word_crush/presentation/providers/game_provider.dart';
import 'package:word_crush/presentation/providers/trie_provider.dart';
import 'package:word_crush/presentation/widgets/tile_widget.dart';
import 'package:word_crush/presentation/widgets/selection_overlay.dart';
import 'package:word_crush/domain/fsm/game_phase.dart';

class GameGridView extends ConsumerStatefulWidget {
  const GameGridView({super.key});

  @override
  ConsumerState<GameGridView> createState() => _GameGridViewState();
}

class _GameGridViewState extends ConsumerState<GameGridView> {
  Offset? _lastPointerPos;
  Offset? _velocity;

  Position? _hitTest(Offset localPos, double cellSize, int rows, int cols, String currentWord) {
     int c = (localPos.dx / cellSize).floor();
     int r = (localPos.dy / cellSize).floor();
     
     if (r < 0 || r >= rows || c < 0 || c >= cols) return null;
     
     final cellCenter = Offset(c * cellSize + cellSize / 2, r * cellSize + cellSize / 2);
     final dist = (localPos - cellCenter).distance;
     
     double threshold = cellSize * 0.4;
     
     if (_velocity != null && _velocity!.distance > 0) {
        final projected = localPos + _velocity! * 0.1; 
        final pc = (projected.dx / cellSize).floor();
        final pr = (projected.dy / cellSize).floor();
        
        if (pc == c && pr == r) {
            final state = ref.read(gameProvider);
            if (state != null) {
              final letter = state.grid.at(Position(r,c))?.letter;
              if (letter != null) {
                 final trie = ref.read(trieProvider).value;
                 if (trie != null && trie.hasPrefix(currentWord + letter)) {
                    threshold = cellSize * 0.55;
                 }
              }
            }
        }
     }
     
     if (dist <= threshold) {
       return Position(r, c);
     }
     return null;
  }

  void _onPanStart(DragStartDetails details, double cellSize) {
     final state = ref.read(gameProvider);
     if (state == null) return;
     
     final pos = _hitTest(details.localPosition, cellSize, state.grid.rows, state.grid.cols, '');
     if (pos != null) {
       if (state.phase == GamePhase.selectingJokerTarget) {
         if (state.grid.at(pos) != null) {
            ref.read(gameProvider.notifier).onJokerTargetSelected(pos);
         }
         return;
       }
       if (state.phase == GamePhase.animatingJoker) return;
       ref.read(gameProvider.notifier).onTileTouchStart(pos);
     }
     _lastPointerPos = details.localPosition;
     _velocity = Offset.zero;
  }
  
  void _onPanUpdate(DragUpdateDetails details, double cellSize) {
     final state = ref.read(gameProvider);
     if (state == null) return;

     final newPos = details.localPosition;

     if (_lastPointerPos != null) {
       _velocity = newPos - _lastPointerPos!;

       final dist = _velocity!.distance;
       final steps = (dist / (cellSize * 0.3)).ceil().clamp(1, 16);
       for (int s = 1; s <= steps; s++) {
         final t = s / steps;
         final sample = Offset.lerp(_lastPointerPos!, newPos, t)!;
         final liveState = ref.read(gameProvider);
         if (liveState == null) break;
         final pos = _hitTest(sample, cellSize, liveState.grid.rows, liveState.grid.cols, liveState.currentWord);
         if (pos != null) {
           ref.read(gameProvider.notifier).onTileDrag(pos);
         }
       }
     } else {
       final pos = _hitTest(newPos, cellSize, state.grid.rows, state.grid.cols, state.currentWord);
       if (pos != null) {
         ref.read(gameProvider.notifier).onTileDrag(pos);
       }
     }

     _lastPointerPos = newPos;
  }

  void _onPanEnd(DragEndDetails details) {
     _lastPointerPos = null;
     _velocity = null;
     ref.read(gameProvider.notifier).onTileTouchEnd();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gameProvider);
    if (state == null) return const CircularProgressIndicator();

    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;
        final double cellSize = width / state.grid.cols;
        final double height = cellSize * state.grid.rows;

        List<Widget> tiles = [];
        for (int r = 0; r < state.grid.rows; r++) {
          for (int c = 0; c < state.grid.cols; c++) {
            final pos = Position(r, c);
            final tile = state.grid.at(pos);
            
            final isSelected = state.currentSelection.contains(pos);
            
            tiles.add(
              AnimatedPositioned(
                key: ValueKey(tile?.id ?? 'empty_$r\_$c'),
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutQuad,
                left: c * cellSize,
                top: r * cellSize,
                width: cellSize,
                height: cellSize,
                child: Padding(
                  padding: const EdgeInsets.all(2.0),
                  child: TileWidget(
                    tile: tile,
                    isSelected: isSelected,
                    size: cellSize - 4,
                  ),
                ),
              ),
            );
          }
        }

        return GestureDetector(
          onPanStart: (det) => _onPanStart(det, cellSize),
          onPanUpdate: (det) => _onPanUpdate(det, cellSize),
          onPanEnd: _onPanEnd,
          child: Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.5),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Stack(
              children: [
                ...tiles,
                if (state.phase == GamePhase.waitingForInput || state.phase == GamePhase.animatingSwipe || state.phase == GamePhase.processingMatches)
                  LineSelectionOverlay(selection: state.currentSelection, cellSize: cellSize),
                if (state.phase == GamePhase.selectingJokerTarget && state.jokerTargets.isNotEmpty)
                  Positioned(
                    left: state.jokerTargets.first.col * cellSize,
                    top: state.jokerTargets.first.row * cellSize,
                    width: cellSize,
                    height: cellSize,
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.white, width: 4),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: const [BoxShadow(color: Colors.white54, blurRadius: 10)],
                      ),
                    ),
                  ),
                if (state.phase == GamePhase.animatingJoker)
                  ...state.jokerTargets.map((p) => Positioned(
                      left: p.col * cellSize,
                      top: p.row * cellSize,
                      width: cellSize,
                      height: cellSize,
                      child: Center(
                         child: const Icon(Icons.flash_on, color: Colors.yellowAccent, size: 50)
                               .animate()
                               .scale(duration: 400.ms, begin: const Offset(0.5, 0.5), end: const Offset(2.5, 2.5), curve: Curves.easeOutBack)
                               .fadeOut(duration: 300.ms, delay: 100.ms)
                      )
                  )),
              ],
            ),
          ),
        );
      },
    );
  }
}
