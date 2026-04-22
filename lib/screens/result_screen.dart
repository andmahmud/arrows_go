import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/game_model.dart';
import '../services/score_service.dart';
import 'home_screen.dart';
import 'game_screen.dart';

class ResultScreen extends StatefulWidget {
  final GameResult result;
  final bool isNewHighScore;

  const ResultScreen({
    super.key,
    required this.result,
    required this.isNewHighScore,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen>
    with TickerProviderStateMixin {
  late AnimationController _enterController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;
  int _highScore = 0;

  @override
  void initState() {
    super.initState();
    _enterController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnim =
        CurvedAnimation(parent: _enterController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _enterController, curve: Curves.easeOut));

    _enterController.forward();
    _loadHighScore();
  }

  Future<void> _loadHighScore() async {
    final hs = await ScoreService.getHighScore(widget.result.difficulty);
    if (mounted) setState(() => _highScore = hs);
  }

  @override
  void dispose() {
    _enterController.dispose();
    super.dispose();
  }

  String get _grade {
    final acc = widget.result.accuracy;
    if (acc >= 95) return 'S';
    if (acc >= 85) return 'A';
    if (acc >= 70) return 'B';
    if (acc >= 55) return 'C';
    return 'D';
  }

  Color get _gradeColor {
    switch (_grade) {
      case 'S':
        return const Color(0xFFFFD700);
      case 'A':
        return const Color(0xFF00FF88);
      case 'B':
        return const Color(0xFF00CCFF);
      case 'C':
        return const Color(0xFFFFCC00);
      default:
        return const Color(0xFFFF6655);
    }
  }

  @override
  Widget build(BuildContext context) {
    final config = difficultyConfigs[widget.result.difficulty]!;

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: SlideTransition(
            position: _slideAnim,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 40),

                  // Title
                  Text(
                    widget.isNewHighScore ? '🏆 NEW RECORD!' : 'GAME OVER',
                    style: GoogleFonts.orbitron(
                      fontSize: widget.isNewHighScore ? 28 : 32,
                      fontWeight: FontWeight.w900,
                      color: widget.isNewHighScore
                          ? const Color(0xFFFFD700)
                          : Colors.white,
                      letterSpacing: 3,
                    ),
                  ),

                  const SizedBox(height: 8),
                  Text(
                    config.emoji + ' ' + config.label,
                    style: GoogleFonts.orbitron(
                      color: Colors.white38,
                      fontSize: 13,
                      letterSpacing: 2,
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Grade circle
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: _gradeColor, width: 4),
                      boxShadow: [
                        BoxShadow(
                          color: _gradeColor.withOpacity(0.4),
                          blurRadius: 30,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        _grade,
                        style: GoogleFonts.orbitron(
                          fontSize: 60,
                          fontWeight: FontWeight.w900,
                          color: _gradeColor,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Score big
                  Text(
                    '${widget.result.score}',
                    style: GoogleFonts.orbitron(
                      fontSize: 72,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      height: 1,
                    ),
                  ),
                  Text(
                    'POINTS',
                    style: GoogleFonts.orbitron(
                      color: Colors.white38,
                      fontSize: 13,
                      letterSpacing: 4,
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Stats row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _statBox(
                        '${widget.result.accuracy.toStringAsFixed(0)}%',
                        'ACCURACY',
                        const Color(0xFF00CCFF),
                      ),
                      _statBox(
                        '${widget.result.correctCount}/${widget.result.totalCount}',
                        'CORRECT',
                        const Color(0xFF00FF88),
                      ),
                      _statBox(
                        '${widget.result.streak}',
                        'BEST STREAK',
                        const Color(0xFFFF9900),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // High score
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.white12),
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.white.withOpacity(0.04),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.emoji_events,
                            color: Color(0xFFFFD700), size: 20),
                        const SizedBox(width: 10),
                        Text(
                          'HIGH SCORE: $_highScore',
                          style: GoogleFonts.orbitron(
                            color: const Color(0xFFFFD700),
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Spacer(),

                  // Buttons
                  Row(
                    children: [
                      Expanded(
                        child: _buildButton(
                          'PLAY AGAIN',
                          const Color(0xFF00FF88),
                          () {
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute(
                                builder: (_) => GameScreen(
                                    difficulty: widget.result.difficulty),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildButton(
                          'HOME',
                          Colors.white24,
                          () {
                            Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(
                                  builder: (_) => const HomeScreen()),
                              (_) => false,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _statBox(String value, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border.all(color: color.withOpacity(0.4)),
        borderRadius: BorderRadius.circular(12),
        color: color.withOpacity(0.06),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.orbitron(
              color: color,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.orbitron(
              color: Colors.white38,
              fontSize: 9,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildButton(String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.orbitron(
              color: color == Colors.white24 ? Colors.white70 : Colors.black,
              fontWeight: FontWeight.w800,
              fontSize: 14,
              letterSpacing: 1.5,
            ),
          ),
        ),
      ),
    );
  }
}
