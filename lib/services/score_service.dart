import 'package:shared_preferences/shared_preferences.dart';
import '../models/game_model.dart';

class ScoreService {
  static const String _prefix = 'arrows_go_highscore_';

  static Future<int> getHighScore(Difficulty difficulty) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('$_prefix${difficulty.name}') ?? 0;
  }

  static Future<bool> saveHighScore(Difficulty difficulty, int score) async {
    final current = await getHighScore(difficulty);
    if (score > current) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('$_prefix${difficulty.name}', score);
      return true; // new high score!
    }
    return false;
  }

  static Future<Map<Difficulty, int>> getAllHighScores() async {
    final Map<Difficulty, int> scores = {};
    for (final d in Difficulty.values) {
      scores[d] = await getHighScore(d);
    }
    return scores;
  }

  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    for (final d in Difficulty.values) {
      await prefs.remove('$_prefix${d.name}');
    }
  }
}
