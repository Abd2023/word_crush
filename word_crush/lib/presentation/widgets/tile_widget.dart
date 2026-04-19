import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:word_crush/domain/models/tile.dart';
import 'package:word_crush/domain/models/special_power.dart';
import 'package:word_crush/core/constants/letter_scores.dart';

/// Possible visual states for animated feedback.
enum TileState { idle, selected, validWord, invalidWord }

class TileWidget extends StatelessWidget {
  final Tile? tile;
  final bool isSelected;
  final double size;
  final TileState feedbackState;

  const TileWidget({
    super.key,
    required this.tile,
    required this.isSelected,
    required this.size,
    this.feedbackState = TileState.idle,
  });

  @override
  Widget build(BuildContext context) {
    if (tile == null) return SizedBox(width: size, height: size);

    final score = letterScores[tile!.letter] ?? 1;
    final hasPower = tile!.power != SpecialPower.none;
    final cs = Theme.of(context).colorScheme;

    final Color bg = switch (feedbackState) {
      TileState.validWord   => cs.primaryContainer,
      TileState.invalidWord => cs.errorContainer,
      TileState.selected    => cs.primaryContainer,
      TileState.idle        => isSelected ? cs.primaryContainer : cs.surfaceContainerHighest,
    };

    final Color fg = switch (feedbackState) {
      TileState.validWord   => cs.onPrimaryContainer,
      TileState.invalidWord => cs.onError,
      TileState.selected    => cs.onPrimaryContainer,
      TileState.idle        => isSelected ? cs.onPrimaryContainer : cs.onSurface,
    };

    final double elevation = isSelected ? 8 : 2;

    Widget tileBody = AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOutQuad,
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(size * 0.2),
        boxShadow: [
          BoxShadow(
            color: isSelected
                ? cs.primary.withAlpha(80)
                : cs.shadow.withAlpha(18),
            blurRadius: elevation * 2,
            offset: Offset(0, elevation / 2),
          )
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Letter
          Text(
            tile!.letter,
            style: TextStyle(
              fontSize: size * 0.44,
              fontWeight: FontWeight.w900,
              color: fg,
              height: 1,
            ),
          ),
          // Score subscript
          Positioned(
            bottom: size * 0.06,
            right: size * 0.1,
            child: Text(
              '$score',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: fg.withAlpha(180),
              ),
            ),
          ),
          // Power indicator
          if (hasPower)
            Positioned(
              top: 3,
              left: 5,
              child: Text(
                tile!.power.symbol(),
                style: const TextStyle(fontSize: 13),
              ),
            ),
        ],
      ),
    );

    // Scale up when selected
    if (isSelected) {
      tileBody = tileBody
          .animate()
          .scale(begin: const Offset(0.95, 0.95), end: const Offset(1.1, 1.1), duration: 150.ms, curve: Curves.easeOut);
    }

    // Pop animation on valid word
    if (feedbackState == TileState.validWord) {
      tileBody = tileBody
          .animate()
          .scale(begin: const Offset(1.0, 1.0), end: const Offset(0.0, 0.0), duration: 250.ms, curve: Curves.easeIn);
    }

    // Red flash + shake on invalid
    if (feedbackState == TileState.invalidWord) {
      tileBody = tileBody
          .animate()
          .shake(hz: 4, duration: 350.ms)
          .then()
          .fadeIn(duration: 150.ms);
    }

    return SizedBox(width: size, height: size, child: tileBody);
  }
}
