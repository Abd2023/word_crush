enum Difficulty { easy, medium, hard }

const Map<Difficulty, int> gridSize = {
  Difficulty.easy: 10,
  Difficulty.medium: 8,
  Difficulty.hard: 6,
};

const Map<Difficulty, int> moveCount = {
  Difficulty.easy: 25,
  Difficulty.medium: 20,
  Difficulty.hard: 15,
};

const int minWordLength = 3;
const int startingGold = 10000;
