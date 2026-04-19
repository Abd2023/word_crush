import 'dart:collection';
import 'package:word_crush/domain/models/grid.dart';
import 'package:word_crush/domain/models/position.dart';
import 'package:word_crush/domain/models/tile.dart';
import 'package:word_crush/domain/commands/game_command.dart';
import 'package:word_crush/domain/grid/gravity.dart';
import 'package:word_crush/domain/grid/letter_generator.dart';

abstract class GameState {
  void addScore(int delta);
  LetterGenerator get generator;
}

class ActionManager {
  final Queue<GameCommand> _q = Queue<GameCommand>();
  bool _isProcessing = false;
  
  // Public exposure for testing logs if needed
  final List<String> logs = [];

  bool get isProcessing => _isProcessing;
  int get queueLength => _q.length;

  void enqueue(GameCommand cmd) {
    if (_isProcessing) {
      logs.add('Enqueue ignored: isProcessing');
      return;
    }
    _q.addLast(cmd);
    logs.add('Enqueued ${cmd.runtimeType}');
  }

  void enqueueInternal(GameCommand cmd) {
    _q.addLast(cmd);
    logs.add('EnqueuedInternal ${cmd.runtimeType}');
  }

  Future<Grid> run(Grid initial, GameState state) async {
    if (_isProcessing && _q.isEmpty) return initial;
    _isProcessing = true;
    Grid current = initial;

    try {
      while (_q.isNotEmpty) {
        final cmd = _q.removeFirst();
        logs.add('Executing ${cmd.runtimeType}');
        
        if (cmd is MatchTilesCommand) {
          final changes = <Position, Tile?>{};
          for (var p in cmd.path) {
            changes[p] = null;
          }
          current = current.copyWith(changes: changes);
          state.addScore(cmd.combo.totalScore);
        } 
        else if (cmd is DetonateCommand) {
          final changes = <Position, Tile?>{};
          changes[cmd.origin] = null; // Basic detonation for now
          current = current.copyWith(changes: changes);
        }
        else if (cmd is GravityCommand) {
          current = Gravity.applyGravity(current);
        }
        else if (cmd is SpawnCommand) {
          current = Gravity.refillTop(current, state.generator);
        }

        // Let the event loop run to simulate animation yields
        await Future.delayed(const Duration(milliseconds: 2));
      }
    } finally {
      _isProcessing = false;
      logs.add('Run finished');
    }
    
    return current;
  }
}
