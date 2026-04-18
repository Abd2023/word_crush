import 'special_power.dart';

class Tile {
  final String letter;
  final SpecialPower power;
  final int id;

  const Tile({
    required this.letter,
    required this.id,
    this.power = SpecialPower.none,
  });

  Tile copyWith({
    String? letter,
    SpecialPower? power,
    int? id,
  }) {
    return Tile(
      letter: letter ?? this.letter,
      power: power ?? this.power,
      id: id ?? this.id,
    );
  }
}
