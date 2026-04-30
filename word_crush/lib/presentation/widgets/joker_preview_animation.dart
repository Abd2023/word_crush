import 'dart:async';
import 'package:flutter/material.dart';
import 'package:word_crush/core/constants/joker_catalog.dart';


class JokerPreviewAnimation extends StatefulWidget {
  final JokerType type;
  
  const JokerPreviewAnimation({super.key, required this.type});

  @override
  State<JokerPreviewAnimation> createState() => _JokerPreviewAnimationState();
}

class _CellState {
  String letter;
  bool isHighlighted;
  bool isVisible;
  double topOffset;
  double leftOffset;

  _CellState({
    required this.letter,
    this.isHighlighted = false,
    this.isVisible = true,
    this.topOffset = 0,
    this.leftOffset = 0,
  });

  _CellState clone() {
    return _CellState(
      letter: letter,
      isHighlighted: isHighlighted,
      isVisible: isVisible,
      topOffset: topOffset,
      leftOffset: leftOffset,
    );
  }
}

class _JokerPreviewAnimationState extends State<JokerPreviewAnimation> {
  late List<_CellState> cells;
  Timer? _timer;
  int _step = 0;

  final List<String> initialLetters = ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I'];

  @override
  void initState() {
    super.initState();
    _initCells();
    _startAnimationLoop();
  }

  void _initCells() {
    cells = List.generate(9, (index) => _CellState(letter: initialLetters[index]));
  }

  void _startAnimationLoop() {
    _timer = Timer.periodic(const Duration(milliseconds: 1000), (timer) {
      if (!mounted) return;
      setState(() {
        _step++;
        _applyStep();
      });
    });
  }

  void _applyStep() {
    switch (widget.type) {
      case JokerType.tekerlek:
        _handleTekerlek();
        break;
      case JokerType.balik:
        _handleBalik();
        break;
      case JokerType.lolipop:
        _handleLolipop();
        break;
      case JokerType.serbestDegistirme:
        _handleSerbestDegistirme();
        break;
      case JokerType.harfKaristirma:
        _handleHarfKaristirma();
        break;
      case JokerType.partiGuclendiricisi:
        _handlePartiGuclendiricisi();
        break;
    }
  }

  void _handleTekerlek() {
    // Step 0: Normal
    // Step 1: Highlight center row/col (1, 3, 4, 5, 7)
    // Step 2: Hide them
    // Step 3: Gravity (0 falls to 3, 2 falls to 5)
    // Step 4: Reset
    int s = _step % 5;
    if (s == 0) _initCells();
    else if (s == 1) {
      for (int i in [1, 3, 4, 5, 7]) cells[i].isHighlighted = true;
    } else if (s == 2) {
      for (int i in [1, 3, 4, 5, 7]) {
        cells[i].isHighlighted = false;
        cells[i].isVisible = false;
      }
    } else if (s == 3) {
      // 0 goes down to 3
      cells[0].topOffset = 1;
      // 2 goes down to 5
      cells[2].topOffset = 1;
    } else if (s == 4) {
      _initCells();
    }
  }

  void _handleBalik() {
    // Step 0: Normal
    // Step 1: Highlight random (say 0, 4, 8)
    // Step 2: Hide them
    // Step 3: Gravity
    int s = _step % 5;
    if (s == 0) _initCells();
    else if (s == 1) {
      for (int i in [0, 4, 8]) cells[i].isHighlighted = true;
    } else if (s == 2) {
      for (int i in [0, 4, 8]) {
        cells[i].isHighlighted = false;
        cells[i].isVisible = false;
      }
    } else if (s == 3) {
      cells[1].topOffset = 1; // 1 falls to 4
      cells[2].topOffset = 1; // doesn't matter much just show gravity
      cells[5].topOffset = 1; // 5 falls to 8
    } else if (s == 4) {
      _initCells();
    }
  }

  void _handleLolipop() {
    int s = _step % 5;
    if (s == 0) _initCells();
    else if (s == 1) {
      cells[4].isHighlighted = true; // center
    } else if (s == 2) {
      cells[4].isHighlighted = false;
      cells[4].isVisible = false;
    } else if (s == 3) {
      cells[1].topOffset = 1; // falls to 4
    } else if (s == 4) {
      _initCells();
    }
  }

  void _handleSerbestDegistirme() {
    int s = _step % 4;
    if (s == 0) _initCells();
    else if (s == 1) {
      cells[4].isHighlighted = true;
      cells[5].isHighlighted = true;
    } else if (s == 2) {
      cells[4].leftOffset = 1;
      cells[5].leftOffset = -1;
    } else if (s == 3) {
      _initCells();
    }
  }

  void _handleHarfKaristirma() {
    int s = _step % 3;
    if (s == 0) _initCells();
    else if (s == 1) {
      cells[0].letter = 'I';
      cells[1].letter = 'F';
      cells[2].letter = 'D';
      cells[3].letter = 'G';
      cells[4].letter = 'H';
      cells[5].letter = 'A';
      cells[6].letter = 'E';
      cells[7].letter = 'C';
      cells[8].letter = 'B';
    } else if (s == 2) {
      _initCells();
    }
  }

  void _handlePartiGuclendiricisi() {
    int s = _step % 4;
    if (s == 0) _initCells();
    else if (s == 1) {
      for (var c in cells) c.isHighlighted = true;
    } else if (s == 2) {
      for (var c in cells) {
        c.isHighlighted = false;
        c.isVisible = false;
      }
    } else if (s == 3) {
      _initCells();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const double cellSize = 40.0;
    const double spacing = 4.0;
    const double boardSize = (cellSize * 3) + (spacing * 2);

    return Container(
      width: boardSize + 16,
      height: boardSize + 16,
      padding: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2C), // Dark blue background like the image
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white24),
      ),
      child: Center(
        child: SizedBox(
          width: boardSize,
          height: boardSize,
          child: Stack(
            children: List.generate(9, (index) {
              final cell = cells[index];
              if (!cell.isVisible) return const SizedBox.shrink();

              int row = index ~/ 3;
              int col = index % 3;

              double targetTop = (row + cell.topOffset) * (cellSize + spacing);
              double targetLeft = (col + cell.leftOffset) * (cellSize + spacing);

              return AnimatedPositioned(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                top: targetTop,
                left: targetLeft,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: cellSize,
                  height: cellSize,
                  decoration: BoxDecoration(
                    color: cell.isHighlighted ? Colors.orange : const Color(0xFFFFF5ED),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.black12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 2,
                        offset: const Offset(0, 2),
                      )
                    ]
                  ),
                  child: Center(
                    child: Text(
                      cell.letter,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: cell.isHighlighted ? Colors.white : const Color(0xFF2045A5), // Dark blue text
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
