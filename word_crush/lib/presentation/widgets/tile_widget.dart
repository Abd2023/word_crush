import 'package:flutter/material.dart';
import 'package:word_crush/domain/models/tile.dart';
import 'package:word_crush/domain/models/special_power.dart';
import 'package:word_crush/core/constants/letter_scores.dart';

class TileWidget extends StatelessWidget {
  final Tile? tile;
  final bool isSelected;
  final double size;

  const TileWidget({super.key, required this.tile, required this.isSelected, required this.size});

  @override
  Widget build(BuildContext context) {
    if (tile == null) return SizedBox(width: size, height: size);

    final score = letterScores[tile!.letter] ?? 1;
    final hasPower = tile!.power != SpecialPower.none;
    
    final theme = Theme.of(context);

    return AnimatedScale(
      scale: isSelected ? 1.1 : 1.0,
      duration: const Duration(milliseconds: 150),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: isSelected ? theme.colorScheme.primaryContainer : theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
             BoxShadow(
               color: isSelected ? theme.colorScheme.primary.withOpacity(0.4) : Colors.black.withOpacity(0.05),
               blurRadius: isSelected ? 8 : 2,
               offset: const Offset(0, 3),
             )
          ]
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text(
              tile!.letter,
              style: TextStyle(
                fontSize: size * 0.45,
                fontWeight: FontWeight.w800,
                color: isSelected ? theme.colorScheme.onPrimaryContainer : theme.colorScheme.onSurface,
              ),
            ),
            Positioned(
              bottom: 4,
              right: 6,
              child: Text(
                '$score',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? theme.colorScheme.onPrimaryContainer.withOpacity(0.8) : theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            if (hasPower)
              Positioned(
                top: 2,
                left: 4,
                child: Text(
                  tile!.power.symbol(),
                  style: const TextStyle(fontSize: 14),
                ),
              )
          ],
        ),
      ),
    );
  }
}
