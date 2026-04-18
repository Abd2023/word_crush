import 'position.dart';
import 'tile.dart';

class Grid {
  final List<List<Tile?>> cells;
  final int rows;
  final int cols;

  Grid(this.cells)
      : rows = cells.length,
        cols = cells.isEmpty ? 0 : cells.first.length;

  Tile? at(Position p) {
    if (p.row >= 0 && p.row < rows && p.col >= 0 && p.col < cols) {
      return cells[p.row][p.col];
    }
    return null;
  }

  Grid copyWith({Map<Position, Tile?>? changes}) {
    List<List<Tile?>> newCells = List.generate(rows, (r) => List.from(cells[r]));
    
    if (changes != null) {
      changes.forEach((pos, tile) {
        if (pos.row >= 0 && pos.row < rows && pos.col >= 0 && pos.col < cols) {
          newCells[pos.row][pos.col] = tile;
        }
      });
    }
    
    return Grid(newCells);
  }

  Iterable<Position> allPositions() sync* {
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        yield Position(r, c);
      }
    }
  }
}
