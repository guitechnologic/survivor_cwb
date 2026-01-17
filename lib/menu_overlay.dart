import 'package:flutter/material.dart';
import 'survivor_game.dart';

class MenuOverlay extends StatelessWidget {
  final SurvivorGame game;
  const MenuOverlay({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => game.startGame(),
      child: Container(
        color: const Color.fromARGB(255, 0, 0, 0).withOpacity(0.45),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'SURVIVOR CWB',
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: Color.fromARGB(255, 255, 255, 255),
                ),
              ),

              const SizedBox(height: 20),

              Image.asset(
                'assets/images/player/capybara.png',
                width: 120,
              ),

              const SizedBox(height: 20),

              if (game.bestScore != null) ...[
                Text(
                  'BEST SCORE\n${game.bestScore}s',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 40,
                  ),
                ),
                const SizedBox(height: 12),
              ],

              if (game.lastScore != null) ...[
                Text(
                  'LAST SCORE\n${game.lastScore}s',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 38,
                  ),
                ),
                const SizedBox(height: 20),
              ],

              const Text(
                'TAP TO PLAY',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Colors.yellowAccent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
