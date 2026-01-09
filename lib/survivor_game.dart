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
  // 🎮 CORE
  late final Player player;
  late TextComponent timeText;

  final Random random = Random();
  GameState state = GameState.menu;

  // ⏱️ TEMPO
  double timeAccumulator = 0;
  int elapsedSeconds = 0;

  // 🚧 SPAWN POR DISTÂNCIA
  double nextSpawnDistance = 0;

  // 🎚️ DIFICULDADE DINÂMICA
  double currentObstacleSpeed = 120;
  double spawnRate = 220;
  double nextDifficultyChange = 0;

  // 🏆 RANKING
  String currentPlayerName = '';
  final List<ScoreEntry> ranking = [];

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // 🌆 BACKGROUND
    add(
      CuritibaBackground(
        assets: [
          'background/cwb.png',
          'background/cwb.png',
          'background/cwb.png',
          'background/cwb.png',
          'background/cwb.png',
          'background/cwb.png',
          'background/cwb.png',
          'background/cwb.png',
          'background/cwb.png',
          'background/cwb.png',
        ],
        speed: 25,
        opacity: 0.18,
      )..priority = -100,
    );

    // 👤 PLAYER — criado UMA ÚNICA VEZ
    player = Player();
    add(player);

    // ⏱️ HUD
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
    pauseEngine();
  }

  // ▶️ START GAME
  void startGame(String name) {
    currentPlayerName = name;

    overlays.remove('menu');
    state = GameState.playing;

    // ⏱️ RESET TEMPO
    elapsedSeconds = 0;
    timeAccumulator = 0;
    timeText.text = '0 s';

    // 🚧 LIMPA OBSTÁCULOS
    children.whereType<Obstacle>().forEach((o) {
      o.removeFromParent();
    });

    // 👤 RESET PLAYER (SEM RECRIAR)
    player.reset(size);

    // 🎚️ RESET DIFICULDADE
    currentObstacleSpeed = 120;
    spawnRate = 220;
    nextSpawnDistance = spawnRate;
    nextDifficultyChange = 2 + random.nextDouble() * 3;

    resumeEngine();
  }

  // ☠️ GAME OVER
  void endGame() {
    if (state != GameState.playing) return;

    ranking.add(ScoreEntry(currentPlayerName, elapsedSeconds));
    ranking.sort((a, b) => b.time.compareTo(a.time));

    // 🚧 LIMPA OBSTÁCULOS
    children.whereType<Obstacle>().forEach((o) {
      o.removeFromParent();
    });

    state = GameState.menu;
    overlays.add('menu');
    pauseEngine();
  }

  // 🖱️ INPUT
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

    // ⏱️ CONTADOR
    timeAccumulator += dt;
    if (timeAccumulator >= 1) {
      elapsedSeconds++;
      timeAccumulator -= 1;
      timeText.text = '$elapsedSeconds s';
    }

    // 🎚️ DIFICULDADE
    _updateDifficulty(dt);

    // 🚧 SPAWN POR DISTÂNCIA
    nextSpawnDistance -= currentObstacleSpeed * dt;
    if (nextSpawnDistance <= 0) {
      _spawnObstacle();
      nextSpawnDistance =
          spawnRate + random.nextInt(120).toDouble();
    }
  }

  // 🎮 SISTEMA DE DIFICULDADE
  void _updateDifficulty(double dt) {
    nextDifficultyChange -= dt;

    if (nextDifficultyChange <= 0) {
      final roll = random.nextDouble();

      if (roll < 0.3) {
        currentObstacleSpeed = randomDouble(90, 120);
        spawnRate = randomDouble(240, 280);
      } else if (roll < 0.7) {
        currentObstacleSpeed = randomDouble(140, 190);
        spawnRate = randomDouble(180, 220);
      } else {
        currentObstacleSpeed = randomDouble(210, 280);
        spawnRate = randomDouble(120, 160);
      }

      nextDifficultyChange = 2 + random.nextDouble() * 4;
    }
  }

  // 🚧 SPAWN DE OBSTÁCULOS
  void _spawnObstacle() {
    final type = random.nextInt(3);
    late Obstacle obstacle;

    switch (type) {
      case 0:
        obstacle = SunObstacle();
        break;
      case 1:
        obstacle = WindObstacle();
        break;
      default:
        obstacle = RainObstacle();
    }

    obstacle.speed = currentObstacleSpeed;
    obstacle.x = size.x;
    add(obstacle);
  }

  // 🎲 UTIL
  double randomDouble(double min, double max) {
    return min + random.nextDouble() * (max - min);
  }
}
