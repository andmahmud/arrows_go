import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/game_model.dart';
import '../services/score_service.dart';
import '../services/sound_service.dart';
import 'game_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  Difficulty _selectedDifficulty = Difficulty.medium;
  Map<Difficulty, int> _highScores = {};
  final SoundService _sound = SoundService();
  bool _soundOn = true;

  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _loadHighScores();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  Future<void> _loadHighScores() async {
    final scores = await ScoreService.getAllHighScores();
    if (mounted) setState(() => _highScores = scores);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      body: SafeArea(
        child: Column(
          children: [
            // Top bar
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SizedBox(width: 44),
                  // Title
                  AnimatedBuilder(
                    animation: _pulseController,
                    builder: (_, __) => Text(
                      'ARROWS GO!',
                      style: GoogleFonts.orbitron(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 3,
                        shadows: [
                          Shadow(
                            color: Color.lerp(
                                  const Color(0xFF00CCFF),
                                  const Color(0xFFFF00AA),
                                  _pulseController.value,
                                )!
                                .withOpacity(0.8),
                            blurRadius: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Sound toggle
                  GestureDetector(
                    onTap: () {
                      setState(() => _soundOn = !_soundOn);
                      _sound.toggleSound();
                    },
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.07),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: Icon(
                        _soundOn ? Icons.volume_up : Icons.volume_off,
                        color: _soundOn ? Colors.white : Colors.white30,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Arrow animation
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: AnimatedBuilder(
                animation: _pulseController,
                builder: (_, __) {
                  final colors = [
                    const Color(0xFF00FF88),
                    const Color(0xFF00CCFF),
                    const Color(0xFFFF00AA),
                    const Color(0xFFFFCC00),
                  ];
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(4, (i) {
                      final symbols = ['←', '↑', '↓', '→'];
                      final delay = i * 0.25;
                      final t = (_pulseController.value + delay) % 1.0;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Opacity(
                          opacity: 0.3 + t * 0.7,
                          child: Text(
                            symbols[i],
                            style: TextStyle(
                              fontSize: 40 + t * 10,
                              color: colors[i],
                            ),
                          ),
                        ),
                      );
                    }),
                  );
                },
              ),
            ),

            // HOW TO PLAY
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.04),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white10),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline,
                        color: Colors.white38, size: 18),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Arrow দেখাবে — সেই দিকে button চাপো! সময়ের আগে tap করো।',
                        style: GoogleFonts.nunito(
                          color: Colors.white60,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Difficulty selection
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'SELECT DIFFICULTY',
                style: GoogleFonts.orbitron(
                  color: Colors.white38,
                  fontSize: 11,
                  letterSpacing: 3,
                ),
              ),
            ),

            const SizedBox(height: 12),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: Difficulty.values.map((d) {
                  final cfg = difficultyConfigs[d]!;
                  final isSelected = _selectedDifficulty == d;
                  final hs = _highScores[d] ?? 0;

                  Color color;
                  switch (d) {
                    case Difficulty.easy:
                      color = const Color(0xFF00FF88);
                      break;
                    case Difficulty.medium:
                      color = const Color(0xFFFFCC00);
                      break;
                    case Difficulty.hard:
                      color = const Color(0xFFFF6600);
                      break;
                    case Difficulty.insane:
                      color = const Color(0xFFFF0055);
                      break;
                  }

                  return GestureDetector(
                    onTap: () =>
                        setState(() => _selectedDifficulty = d),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 14),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? color.withOpacity(0.12)
                            : Colors.white.withOpacity(0.03),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isSelected ? color : Colors.white10,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(cfg.emoji,
                              style: const TextStyle(fontSize: 22)),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  cfg.label,
                                  style: GoogleFonts.orbitron(
                                    color: isSelected ? color : Colors.white60,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1,
                                  ),
                                ),
                                Text(
                                  '${cfg.arrowCount} arrows • ${cfg.timeLimit}ms each',
                                  style: GoogleFonts.nunito(
                                    color: Colors.white30,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (hs > 0)
                            Row(
                              children: [
                                const Icon(Icons.emoji_events,
                                    color: Color(0xFFFFD700), size: 14),
                                const SizedBox(width: 4),
                                Text(
                                  '$hs',
                                  style: GoogleFonts.orbitron(
                                    color: const Color(0xFFFFD700),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          if (isSelected) ...[
                            const SizedBox(width: 12),
                            Icon(Icons.check_circle, color: color, size: 22),
                          ]
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            const Spacer(),

            // Play button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: GestureDetector(
                onTap: () {
                  Navigator.of(context).push(
                    PageRouteBuilder(
                      pageBuilder: (_, __, ___) =>
                          GameScreen(difficulty: _selectedDifficulty),
                      transitionsBuilder: (_, anim, __, child) =>
                          FadeTransition(opacity: anim, child: child),
                      transitionDuration: const Duration(milliseconds: 400),
                    ),
                  );
                },
                child: AnimatedBuilder(
                  animation: _pulseController,
                  builder: (_, __) {
                    final glow = _pulseController.value;
                    return Container(
                      height: 64,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF00CCFF), Color(0xFF0066FF)],
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF00CCFF)
                                .withOpacity(0.3 + glow * 0.3),
                            blurRadius: 20 + glow * 15,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          '▶  PLAY NOW',
                          style: GoogleFonts.orbitron(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 3,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
