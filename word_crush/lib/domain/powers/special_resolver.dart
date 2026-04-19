import 'package:word_crush/domain/models/grid.dart';
import 'package:word_crush/domain/models/position.dart';
import 'package:word_crush/domain/models/special_power.dart';

class SpecialResolver {
  static List<Position> affectedTiles(Grid g, Position origin, SpecialPower p) {
    if (p == SpecialPower.none) return [];

    Set<Position> affected = {};
    
    if (p == SpecialPower.rowClear) {
      for (int c = 0; c < g.cols; c++) {
        affected.add(Position(origin.row, c));
      }
    } else if (p == SpecialPower.colClear) {
      for (int r = 0; r < g.rows; r++) {
        affected.add(Position(r, origin.col));
      }
    } else if (p == SpecialPower.areaBomb) {
      for (int r = origin.row - 1; r <= origin.row + 1; r++) {
        for (int c = origin.col - 1; c <= origin.col + 1; c++) {
          if (r >= 0 && r < g.rows && c >= 0 && c < g.cols) {
            affected.add(Position(r, c));
          }
        }
      }
    } else if (p == SpecialPower.mega) {
      for (int r = origin.row - 2; r <= origin.row + 2; r++) {
        for (int c = origin.col - 2; c <= origin.col + 2; c++) {
          if (r >= 0 && r < g.rows && c >= 0 && c < g.cols) {
            affected.add(Position(r, c));
          }
        }
      }
    }
    
    return affected.toList();
  }
}
