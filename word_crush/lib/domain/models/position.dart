class Position {
  final int row;
  final int col;

  const Position(this.row, this.col);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Position &&
          runtimeType == other.runtimeType &&
          row == other.row &&
          col == other.col;

  @override
  int get hashCode => row.hashCode ^ col.hashCode;

  Iterable<Position> neighbors8(int rows, int cols) sync* {
    for (int r = row - 1; r <= row + 1; r++) {
      for (int c = col - 1; c <= col + 1; c++) {
        if (r == row && c == col) continue;
        if (r >= 0 && r < rows && c >= 0 && c < cols) {
          yield Position(r, c);
        }
      }
    }
  }

  @override
  String toString() => '($row, $col)';
}
