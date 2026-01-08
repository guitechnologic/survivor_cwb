import 'package:flutter/material.dart';
import 'package:flame/game.dart';

import 'survivor_game.dart';
import 'menu_overlay.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: GameWidget(
          game: SurvivorGame(),
          overlayBuilderMap: {
            'menu': (context, game) =>
                MenuOverlay(game: game as SurvivorGame),
          },
        ),
      ),
    ),
  );
}
