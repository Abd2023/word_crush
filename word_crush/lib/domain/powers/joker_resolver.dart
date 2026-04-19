import 'package:word_crush/domain/models/grid.dart';
import 'package:word_crush/domain/models/position.dart';
import 'package:word_crush/domain/models/tile.dart';
import 'package:word_crush/domain/models/special_power.dart';
import 'package:word_crush/core/constants/joker_catalog.dart';

class JokerResolveResult {
  final Grid grid;
  final List<Position> affected;
  const JokerResolveResult(this.grid, this.affected);
}

class JokerResolver {
  static JokerResolveResult apply(Grid g, JokerType t, {Position? targetA, Position? targetB}) {
    List<Position> affected = [];
    Grid result = g;
    
    switch (t) {
      case JokerType.lolipop:
        if (targetA != null) {
          result = result.copyWith(changes: {targetA: null});
          affected.add(targetA);
        }
        break;
      case JokerType.serbestDegistirme:
        if (targetA != null && targetB != null) {
          final tA = result.at(targetA);
          final tB = result.at(targetB);
          result = result.copyWith(changes: {targetA: tB, targetB: tA});
          affected = [targetA, targetB];
        }
        break;
      case JokerType.harfKaristirma:
        List<Tile> normals = [];
        List<Position> pos = [];
        for (final p in result.allPositions()) {
           final tile = result.at(p);
           if (tile != null && tile.power == SpecialPower.none) {
             normals.add(tile);
             pos.add(p);
           }
        }
        normals.shuffle();
        final changes = <Position, Tile?>{};
        for (int i=0; i<pos.length; i++) {
           changes[pos[i]] = normals[i];
           affected.add(pos[i]);
        }
        result = result.copyWith(changes: changes);
        break;
      case JokerType.partiGuclendiricisi:
        List<Position> allFilled = [];
        for (final p in result.allPositions()) {
           if (result.at(p) != null) allFilled.add(p);
        }
        allFilled.shuffle();
        final targets = allFilled.take(10).toList();
        final changes = <Position, Tile?>{};
        for (final p in targets) {
           changes[p] = null;
        }
        result = result.copyWith(changes: changes);
        affected = targets;
        break;
      case JokerType.balik:
        List<Position> filled = [];
        for (final p in result.allPositions()) {
           if (result.at(p) != null) filled.add(p);
        }
        filled.shuffle();
        final targets = filled.take(3).toList();
        final changes = <Position, Tile?>{};
        for (final p in targets) { changes[p] = null; }
        result = result.copyWith(changes: changes);
        affected = targets;
        break;
      case JokerType.tekerlek:
        if (targetA != null) {
           final r = targetA.row;
           final c = targetA.col;
           final targets = <Position>[];
           for (int i=0; i<result.rows; i++) targets.add(Position(i, c));
           for (int i=0; i<result.cols; i++) targets.add(Position(r, i));
           final changes = <Position, Tile?>{};
           for (final p in targets) { changes[p] = null; }
           result = result.copyWith(changes: changes);
           affected = targets;
        }
        break;
    }
    
    return JokerResolveResult(result, affected);
  }
}
