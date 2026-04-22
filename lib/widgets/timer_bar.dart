import 'package:flutter/material.dart';

class TimerBar extends StatelessWidget {
  final AnimationController controller;

  const TimerBar({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final value = 1.0 - controller.value;
        Color barColor;
        if (value > 0.5) {
          barColor = const Color(0xFF00FF88);
        } else if (value > 0.25) {
          barColor = const Color(0xFFFFCC00);
        } else {
          barColor = const Color(0xFFFF3355);
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'TIME',
                  style: TextStyle(
                    fontFamily: 'Orbitron',
                    color: barColor,
                    fontSize: 10,
                    letterSpacing: 2,
                  ),
                ),
                Text(
                  '${(value * 100).toInt()}%',
                  style: TextStyle(
                    fontFamily: 'Orbitron',
                    color: barColor,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: value,
                minHeight: 10,
                backgroundColor: Colors.white10,
                valueColor: AlwaysStoppedAnimation<Color>(barColor),
              ),
            ),
          ],
        );
      },
    );
  }
}
