import 'package:word_crush/domain/models/position.dart';
import 'package:word_crush/domain/models/special_power.dart';
import 'package:word_crush/domain/scoring/combo_detector.dart';

sealed class GameCommand {
  const GameCommand();
}

class MatchTilesCommand extends GameCommand {
  final List<Position> path;
  final ComboResult combo;
  const MatchTilesCommand(this.path, this.combo);
}

class DetonateCommand extends GameCommand {
  final Position origin;
  final SpecialPower power;
  const DetonateCommand(this.origin, this.power);
}

class GravityCommand extends GameCommand {
  const GravityCommand();
}

class SpawnCommand extends GameCommand {
  const SpawnCommand();
}
