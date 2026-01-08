import 'dart:math';

import 'package:flame/game.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';

import 'background/curitiba_background.dart';
import 'player.dart';
import 'obstacle.dart';
import 'climate/sun_obstacle.dart';
import 'climate/wind_obstacle.dart';
import 'climate/rain_climate.dart';

enum GameState { menu, playing }

class ScoreEntry {
  final String name;
  final int time;
  ScoreEntry(this.name, this.time);
}

class SurvivorGame extends FlameGame
    with TapCallbacks, HasCollisionDetection {
  late Player player;
  late TextComponent timeText;

  final Random random = Random();

  GameState state = GameState.menu;

  // ⏱️ Tempo
  double timeAccumulator = 0;
  int elapsedSeconds = 0;

  // 🚧 Spawn
  double nextSpawnDistance = 0;

  // 🎮 Dificuldade dinâmica
  double currentObstacleSpeed = 120;
  double spawnRate = 200;
  double nextDifficultyChange = 0;

  String currentPlayerName = '';
  final List<ScoreEntry> ranking = [];

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // 🌆 FUNDO — imagens passando uma após a outra
    add(
      CuritibaBackground(
        assets: [
          'background/botanico.png',
          'background/catedral.png',
          'background/museu_olho.png',
          'background/opera.png',
          'background/parque_tangua.png',
          'background/rua_xv.png',
          'background/torre_panorama.png',
          'background/ufpr.png',
        ],
        speed: 25,
        opacity: 0.18,
      )..priority = -50,
    );

    // 👤 PLAYER
    player = Player();
    add(player);

    // ⏱️ TIMER
    timeText = TextComponent(
      text: '0 s',
      position: Vector2(12, 12),
      anchor: Anchor.topLeft,
      priority: 100,
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
    add(timeText);

    overlays.add('menu');
  }

  void startGame(String name) {
    currentPlayerName = name;
    overlays.remove('menu');
    state = GameState.playing;

    elapsedSeconds = 0;
    timeAccumulator = 0;
    timeText.text = '0 s';

    // Remove obstáculos antigos
    children.whereType<Obstacle>().forEach((o) {
      o.removeFromParent();
    });

    player.reset(size);

    // Reset dificuldade
    currentObstacleSpeed = 120;
    spawnRate = 220;
    nextSpawnDistance = spawnRate;
    nextDifficultyChange = 3 + random.nextDouble() * 3;
  }

  void endGame() {
    ranking.add(ScoreEntry(currentPlayerName, elapsedSeconds));
    ranking.sort((a, b) => b.time.compareTo(a.time));

    state = GameState.menu;
    overlays.add('menu');
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (state == GameState.playing) {
      player.jump();
    }
  }

  @override
  void update(double dt) {
    if (state != GameState.playing) return;
    super.update(dt);

    // ⏱️ Tempo
    timeAccumulator += dt;
    if (timeAccumulator >= 1) {
      elapsedSeconds++;
      timeAccumulator -= 1;
      timeText.text = '$elapsedSeconds s';
    }

    // 🎚️ Atualiza dificuldade de forma imprevisível
    _updateDifficulty(dt);

    // 🚧 Controle de spawn
    nextSpawnDistance -= currentObstacleSpeed * dt;

    if (nextSpawnDistance <= 0) {
      _spawnObstacle();
      nextSpawnDistance =
          spawnRate + random.nextInt(80).toDouble(); // jitter imprevisível
    }
  }

  void _updateDifficulty(double dt) {
    nextDifficultyChange -= dt;

    if (nextDifficultyChange <= 0) {
      // Nova "onda" aleatória
      final difficultyFactor = random.nextDouble();

      if (difficultyFactor < 0.3) {
        // Respiro
        currentObstacleSpeed = randomDouble(90, 120);
        spawnRate = randomDouble(220, 260);
      } else if (difficultyFactor < 0.7) {
        // Normal
        currentObstacleSpeed = randomDouble(140, 180);
        spawnRate = randomDouble(180, 220);
      } else {
        // Spike de dificuldade
        currentObstacleSpeed = randomDouble(200, 260);
        spawnRate = randomDouble(120, 160);
      }

      // Próxima mudança imprevisível
      nextDifficultyChange = 2 + random.nextDouble() * 4;
    }
  }

  void _spawnObstacle() {
    final type = random.nextInt(3);
    Obstacle obstacle;

    if (type == 0) {
      obstacle = SunObstacle();
    } else if (type == 1) {
      obstacle = WindObstacle();
    } else {
      obstacle = RainObstacle();
    }

    // 🚀 Passa velocidade dinâmica (vamos usar depois)
    obstacle.speed = currentObstacleSpeed;

    obstacle.x = size.x;
    add(obstacle);
  }

  double randomDouble(double min, double max) {
    return min + random.nextDouble() * (max - min);
  }
}
