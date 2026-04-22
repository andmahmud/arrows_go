import 'package:flutter/material.dart';
import '../models/game_model.dart';

class ArrowDisplay extends StatelessWidget {
  final ArrowDirection direction;
  final AnimationController animController;
  final AnimationController feedbackController;
  final bool? lastCorrect;

  const ArrowDisplay({
    super.key,
    required this.direction,
    required this.animController,
    required this.feedbackController,
    this.lastCorrect,
  });

  @override
  Widget build(BuildContext context) {
    final scaleAnim = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: animController, curve: Curves.elasticOut),
    );

    Color arrowColor = Colors.white;
    if (lastCorrect == true) arrowColor = const Color(0xFF00FF88);
    if (lastCorrect == false) arrowColor = const Color(0xFFFF3355);

    return AnimatedBuilder(
      animation: Listenable.merge([animController, feedbackController]),
      builder: (context, child) {
        double scale = scaleAnim.value;
        if (lastCorrect != null) {
          // Pulse on feedback
          double pulse = feedbackController.value < 0.5
              ? 1.0 + feedbackController.value * 0.3
              : 1.3 - (feedbackController.value - 0.5) * 0.3;
          scale *= pulse;
        }

        return Center(
          child: Transform.scale(
            scale: scale,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Feedback icon
                AnimatedOpacity(
                  opacity: lastCorrect != null ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 150),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Icon(
                      lastCorrect == true ? Icons.check_circle : Icons.cancel,
                      color: lastCorrect == true
                          ? const Color(0xFF00FF88)
                          : const Color(0xFFFF3355),
                      size: 40,
                    ),
                  ),
                ),

                // Main arrow
                Container(
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: arrowColor.withOpacity(0.6),
                      width: 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: arrowColor.withOpacity(0.3),
                        blurRadius: 40,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      direction.symbol,
                      style: TextStyle(
                        fontSize: 90,
                        color: arrowColor,
                        shadows: [
                          Shadow(
                            color: arrowColor.withOpacity(0.8),
                            blurRadius: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Direction label
                Text(
                  direction.label,
                  style: TextStyle(
                    fontFamily: 'Orbitron',
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: arrowColor.withOpacity(0.9),
                    letterSpacing: 6,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
