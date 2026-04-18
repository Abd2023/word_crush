enum SpecialPower {
  none,
  rowClear,
  areaBomb,
  colClear,
  mega;

  String symbol() {
    switch (this) {
      case SpecialPower.none: return '';
      case SpecialPower.rowClear: return '↔';
      case SpecialPower.areaBomb: return '💥';
      case SpecialPower.colClear: return '↕';
      case SpecialPower.mega: return '⭐';
    }
  }

  static SpecialPower fromWordLength(int length) {
    if (length == 4) return SpecialPower.rowClear;
    if (length == 5) return SpecialPower.areaBomb;
    if (length == 6) return SpecialPower.colClear;
    if (length >= 7) return SpecialPower.mega;
    return SpecialPower.none;
  }
}
