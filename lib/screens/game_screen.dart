import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/game_model.dart';
import '../services/sound_service.dart';
import '../services/score_service.dart';
import '../widgets/arrow_display.dart';
import '../widgets/timer_bar.dart';
import 'result_screen.dart';

class GameScreen extends StatefulWidget {
  final Difficulty difficulty;
  const GameScreen({super.key, required this.difficulty});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  late DifficultyConfig config;
  final SoundService _sound = SoundService();
  final Random _random = Random();

  // Game State
  List<ArrowDirection> _arrows = [];
  int _currentIndex = 0;
  int _score = 0;
  int _correctCount = 0;
  int _streak = 0;
  int _maxStreak = 0;
  bool _isGameActive = false;
  bool _showCountdown = true;
  int _countdownValue = 3;

  // Feedback
  bool? _lastCorrect;
  Timer? _feedbackTimer;
  Timer? _arrowTimer;

  // Timer bar animation
  late AnimationController _timerController;
  late AnimationController _arrowAnimController;
  late AnimationController _feedbackController;

  @override
  void initState() {
    super.initState();
    config = difficultyConfigs[widget.difficulty]!;

    _timerController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: config.timeLimit),
    );

    _arrowAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _feedbackController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _generateArrows();
    _startCountdown();
  }

  void _generateArrows() {
    _arrows = List.generate(
      config.arrowCount,
      (_) => ArrowDirection.values[_random.nextInt(4)],
    );
  }

  void _startCountdown() async {
    for (int i = 3; i >= 1; i--) {
      if (!mounted) return;
      setState(() => _countdownValue = i);
      _sound.playCountdown();
      await Future.delayed(const Duration(seconds: 1));
    }
    if (!mounted) return;
    setState(() => _showCountdown = false);
    _startGame();
  }

  void _startGame() {
    setState(() {
      _isGameActive = true;
      _currentIndex = 0;
    });
    _showNextArrow();
  }

  void _showNextArrow() {
    if (!mounted || _currentIndex >= _arrows.length) {
      _endGame();
      return;
    }

    _arrowAnimController.reset();
    _arrowAnimController.forward();

    _timerController.reset();
    _timerController.forward();

    _arrowTimer?.cancel();
    _arrowTimer = Timer(Duration(milliseconds: config.timeLimit), () {
      if (mounted && _isGameActive) {
        _onTimeout();
      }
    });
  }

  void _onDirectionPressed(ArrowDirection direction) {
    if (!_isGameActive || _currentIndex >= _arrows.length) return;

    _arrowTimer?.cancel();
    _timerController.stop();

    final isCorrect = direction == _arrows[_currentIndex];
    _handleAnswer(isCorrect);
  }

  void _handleAnswer(bool isCorrect) {
    setState(() {
      _lastCorrect = isCorrect;
      if (isCorrect) {
        _streak++;
        if (_streak > _maxStreak) _maxStreak = _streak;
        // Score: base 10 pts + streak bonus
        int bonus = (_streak > 1) ? (_streak * 2) : 0;
        _score += 10 + bonus;
        _correctCount++;
        _sound.playCorrect();
        HapticFeedback.lightImpact();
      } else {
        _streak = 0;
        _score = max(0, _score - 3);
        _sound.playWrong();
        HapticFeedback.heavyImpact();
      }
      _currentIndex++;
    });

    _feedbackController.reset();
    _feedbackController.forward();

    _feedbackTimer?.cancel();
    _feedbackTimer = Timer(const Duration(milliseconds: 350), () {
      if (mounted) {
        setState(() => _lastCorrect = null);
        _showNextArrow();
      }
    });
  }

  void _onTimeout() {
    setState(() {
      _lastCorrect = false;
      _streak = 0;
      _currentIndex++;
    });
    _sound.playTimeout();
    HapticFeedback.heavyImpact();

    _feedbackTimer?.cancel();
    _feedbackTimer = Timer(const Duration(milliseconds: 350), () {
      if (mounted) {
        setState(() => _lastCorrect = null);
        _showNextArrow();
      }
    });
  }

  void _endGame() async {
    setState(() => _isGameActive = false);
    _arrowTimer?.cancel();

    final isNewHighScore =
        await ScoreService.saveHighScore(widget.difficulty, _score);

    if (!mounted) return;
    _sound.playGameOver();

    final result = GameResult(
      score: _score,
      correctCount: _correctCount,
      totalCount: config.arrowCount,
      streak: _maxStreak,
      difficulty: widget.difficulty,
    );

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => ResultScreen(
          result: result,
          isNewHighScore: isNewHighScore,
        ),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  Color get _bgColor {
    if (_lastCorrect == true) return const Color(0xFF0A2A1A);
    if (_lastCorrect == false) return const Color(0xFF2A0A0A);
    return const Color(0xFF0D0D1A);
  }

  @override
  void dispose() {
    _arrowTimer?.cancel();
    _feedbackTimer?.cancel();
    _timerController.dispose();
    _arrowAnimController.dispose();
    _feedbackController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        color: _bgColor,
        child: SafeArea(
          child: _showCountdown ? _buildCountdown() : _buildGame(),
        ),
      ),
    );
  }

  Widget _buildCountdown() {
    return Center(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: Text(
          '$_countdownValue',
          key: ValueKey(_countdownValue),
          style: GoogleFonts.orbitron(
            fontSize: 120,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            shadows: [
              Shadow(
                  color: Colors.cyanAccent.withOpacity(0.8),
                  blurRadius: 30,
                  offset: const Offset(0, 0)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGame() {
    final current =
        _currentIndex < _arrows.length ? _arrows[_currentIndex] : null;
    final progress = _currentIndex / _arrows.length;

    return Column(
      children: [
        // Top bar
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Difficulty badge
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  border: Border.all(color: _difficultyColor, width: 1.5),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  config.emoji + ' ' + config.label,
                  style: GoogleFonts.orbitron(
                    color: _difficultyColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                  ),
                ),
              ),

              // Score
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$_score',
                    style: GoogleFonts.orbitron(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    'SCORE',
                    style: GoogleFonts.orbitron(
                      color: Colors.white38,
                      fontSize: 10,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Progress bar
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${_currentIndex}/${config.arrowCount}',
                    style: GoogleFonts.orbitron(
                        color: Colors.white38, fontSize: 11),
                  ),
                  if (_streak > 1)
                    Row(
                      children: [
                        const Icon(Icons.local_fire_department,
                            color: Colors.orangeAccent, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          'x$_streak STREAK',
                          style: GoogleFonts.orbitron(
                            color: Colors.orangeAccent,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  backgroundColor: Colors.white10,
                  valueColor:
                      AlwaysStoppedAnimation<Color>(_difficultyColor),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 8),

        // Timer bar
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: TimerBar(controller: _timerController),
        ),

        // Main arrow display
        Expanded(
          child: current != null
              ? ArrowDisplay(
                  direction: current,
                  animController: _arrowAnimController,
                  feedbackController: _feedbackController,
                  lastCorrect: _lastCorrect,
                )
              : const SizedBox(),
        ),

        // Direction buttons
        Padding(
          padding: const EdgeInsets.only(bottom: 32, left: 16, right: 16),
          child: _buildDirectionButtons(),
        ),
      ],
    );
  }

  Color get _difficultyColor {
    switch (widget.difficulty) {
      case Difficulty.easy:
        return const Color(0xFF00FF88);
      case Difficulty.medium:
        return const Color(0xFFFFCC00);
      case Difficulty.hard:
        return const Color(0xFFFF6600);
      case Difficulty.insane:
        return const Color(0xFFFF0055);
    }
  }

  Widget _buildDirectionButtons() {
    return SizedBox(
      width: 240,
      height: 240,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // UP
          Positioned(
            top: 0,
            left: 80,
            child: _arrowButton(ArrowDirection.up, '↑'),
          ),
          // DOWN
          Positioned(
            bottom: 0,
            left: 80,
            child: _arrowButton(ArrowDirection.down, '↓'),
          ),
          // LEFT
          Positioned(
            left: 0,
            top: 80,
            child: _arrowButton(ArrowDirection.left, '←'),
          ),
          // RIGHT
          Positioned(
            right: 0,
            top: 80,
            child: _arrowButton(ArrowDirection.right, '→'),
          ),
        ],
      ),
    );
  }

  Widget _arrowButton(ArrowDirection dir, String symbol) {
    return GestureDetector(
      onTap: () => _onDirectionPressed(dir),
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withOpacity(0.07),
          border: Border.all(
            color: Colors.white.withOpacity(0.2),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: _difficultyColor.withOpacity(0.15),
              blurRadius: 12,
            ),
          ],
        ),
        child: Center(
          child: Text(
            symbol,
            style: TextStyle(
              fontSize: 36,
              color: Colors.white.withOpacity(0.9),
            ),
          ),
        ),
      ),
    );
  }
}
