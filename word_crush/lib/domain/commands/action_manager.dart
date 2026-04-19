import 'dart:collection';
import 'package:word_crush/domain/models/grid.dart';
import 'package:word_crush/domain/models/position.dart';
import 'package:word_crush/domain/models/tile.dart';
import 'package:word_crush/domain/models/special_power.dart';
import 'package:word_crush/domain/commands/game_command.dart';
import 'package:word_crush/domain/grid/gravity.dart';
import 'package:word_crush/domain/grid/letter_generator.dart';
import 'package:word_crush/domain/powers/special_resolver.dart';

abstract class GameState {
  void addScore(int delta);
  LetterGenerator get generator;
}

class ActionManager {
  final Queue<GameCommand> _q = Queue<GameCommand>();
  bool _isProcessing = false;
  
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
    _q.addFirst(cmd);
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
          final wordLen = cmd.path.length;
          final earnedPower = SpecialPower.fromWordLength(wordLen);
          
          for (int i = 0; i < cmd.path.length; i++) {
            final pos = cmd.path[i];
            final existingTile = current.at(pos);
            
            if (existingTile != null && existingTile.power != SpecialPower.none) {
               enqueueInternal(DetonateCommand(pos, existingTile.power));
               changes[pos] = null;
            } 
            else if (i == cmd.path.length - 1 && earnedPower != SpecialPower.none) {
               changes[pos] = Tile(
                 letter: existingTile?.letter ?? 'A', 
                 id: existingTile?.id ?? 0, 
                 power: earnedPower
               );
            } 
            else {
               changes[pos] = null;
            }
          }
          current = current.copyWith(changes: changes);
          state.addScore(cmd.combo.totalScore);
        } 
        else if (cmd is DetonateCommand) {
          final Set<Position> blowup = SpecialResolver.affectedTiles(current, cmd.origin, cmd.power).toSet();
          blowup.add(cmd.origin); // Ensure origin is always destroyed exactly
          final changes = <Position, Tile?>{};
          
          for (final pos in blowup) {
            final existingTile = current.at(pos);
            
            if (existingTile != null && existingTile.power != SpecialPower.none && pos != cmd.origin) {
               enqueueInternal(DetonateCommand(pos, existingTile.power));
            }
            changes[pos] = null;
          }
          current = current.copyWith(changes: changes);
        }
        else if (cmd is GravityCommand) {
          current = Gravity.applyGravity(current);
        }
        else if (cmd is SpawnCommand) {
          current = Gravity.refillTop(current, state.generator);
        }

        await Future.delayed(const Duration(milliseconds: 2));
      }
    } finally {
      _isProcessing = false;
      logs.add('Run finished');
    }
    
    return current;
  }
}
