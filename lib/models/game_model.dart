enum Difficulty { easy, medium, hard, insane }

enum ArrowDirection { up, down, left, right }

class DifficultyConfig {
  final String label;
  final int timeLimit; // milliseconds per arrow
  final int arrowCount; // arrows per round
  final double speedMultiplier;
  final String emoji;

  const DifficultyConfig({
    required this.label,
    required this.timeLimit,
    required this.arrowCount,
    required this.speedMultiplier,
    required this.emoji,
  });
}

const Map<Difficulty, DifficultyConfig> difficultyConfigs = {
  Difficulty.easy: DifficultyConfig(
    label: 'EASY',
    timeLimit: 2000,
    arrowCount: 10,
    speedMultiplier: 1.0,
    emoji: '😊',
  ),
  Difficulty.medium: DifficultyConfig(
    label: 'MEDIUM',
    timeLimit: 1400,
    arrowCount: 15,
    speedMultiplier: 1.3,
    emoji: '😤',
  ),
  Difficulty.hard: DifficultyConfig(
    label: 'HARD',
    timeLimit: 900,
    arrowCount: 20,
    speedMultiplier: 1.8,
    emoji: '😰',
  ),
  Difficulty.insane: DifficultyConfig(
    label: 'INSANE',
    timeLimit: 550,
    arrowCount: 25,
    speedMultiplier: 2.5,
    emoji: '💀',
  ),
};

class GameResult {
  final int score;
  final int correctCount;
  final int totalCount;
  final int streak;
  final Difficulty difficulty;

  const GameResult({
    required this.score,
    required this.correctCount,
    required this.totalCount,
    required this.streak,
    required this.difficulty,
  });

  double get accuracy =>
      totalCount == 0 ? 0.0 : (correctCount / totalCount) * 100;
}

extension ArrowDirectionExtension on ArrowDirection {
  String get symbol {
    switch (this) {
      case ArrowDirection.up:
        return '↑';
      case ArrowDirection.down:
        return '↓';
      case ArrowDirection.left:
        return '←';
      case ArrowDirection.right:
        return '→';
    }
  }

  String get label {
    switch (this) {
      case ArrowDirection.up:
        return 'UP';
      case ArrowDirection.down:
        return 'DOWN';
      case ArrowDirection.left:
        return 'LEFT';
      case ArrowDirection.right:
        return 'RIGHT';
    }
  }
}
