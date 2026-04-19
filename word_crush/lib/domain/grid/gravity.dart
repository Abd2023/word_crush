import 'package:word_crush/domain/models/grid.dart';
import 'package:word_crush/domain/models/tile.dart';
import 'package:word_crush/domain/grid/letter_generator.dart';

class Gravity {
  static Grid applyGravity(Grid grid) {
    int rows = grid.rows;
    int cols = grid.cols;
    
    List<List<Tile?>> newCells = List.generate(rows, (_) => List<Tile?>.filled(cols, null));
    
    for (int c = 0; c < cols; c++) {
      List<Tile> columnTiles = [];
      for (int r = 0; r < rows; r++) {
        final tile = grid.cells[r][c];
        if (tile != null) {
          columnTiles.add(tile);
        }
      }
      
      int writeRow = rows - 1;
      for (int i = columnTiles.length - 1; i >= 0; i--) {
        newCells[writeRow][c] = columnTiles[i];
        writeRow--;
      }
    }
    
    return Grid(newCells);
  }

  static Grid refillTop(Grid grid, LetterGenerator gen) {
    int maxId = 0;
    for (int r = 0; r < grid.rows; r++) {
      for (int c = 0; c < grid.cols; c++) {
        final tile = grid.cells[r][c];
        if (tile != null && tile.id > maxId) {
          maxId = tile.id;
        }
      }
    }

    int nextId = maxId + 1;
    List<List<Tile?>> newCells = List.generate(grid.rows, (r) => List.from(grid.cells[r]));
    
    for (int r = 0; r < grid.rows; r++) {
      for (int c = 0; c < grid.cols; c++) {
        if (newCells[r][c] == null) {
          newCells[r][c] = Tile(
            letter: gen.pick(),
            id: nextId++,
          );
        }
      }
    }
    
    return Grid(newCells);
  }
}
