import 'package:flutter/material.dart';
import 'survivor_game.dart';

class MenuOverlay extends StatelessWidget {
  final SurvivorGame game;
  const MenuOverlay({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    final controller = TextEditingController();

    return Container(
      color: const Color.fromARGB(255, 164, 175, 191),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'SURVIVOR CWB',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 16),

            SizedBox(
              width: 220,
              child: TextField(
                controller: controller,
                decoration: const InputDecoration(
                  hintText: 'Seu nome',
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
            ),

            const SizedBox(height: 20),

            if (game.ranking.isNotEmpty) ...[
              const Text(
                'Ranking',
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 8),
              for (final entry in game.ranking.take(5))
                Text(
                  '${entry.name} - ${entry.time}s',
                  style: const TextStyle(color: Colors.white),
                ),
            ],

            const SizedBox(height: 24),

            ElevatedButton(
              onPressed: () {
                if (controller.text.isNotEmpty) {
                  game.startGame(controller.text);
                }
              },
              child: const Text('INICIAR'),
            ),
          ],
        ),
      ),
    );
  }
}
