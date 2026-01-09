import 'dart:math';

import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/material.dart';

import 'survivor_game.dart';

class Player extends CircleComponent
    with CollisionCallbacks, HasGameRef<SurvivorGame> {
  // 🎮 FÍSICA BASE
  static const double baseRadius = 18;
  static const double jumpForce = -360;
  static const double baseGravity = 900;

  // 📍 POSIÇÃO BASE (linha segura)
  static const double baseX = 120;

  // 🧠 ESTADO
  double velocityY = 0;
  double gravity = baseGravity;
  bool isAlive = true;

  // 🌞 SOL
  bool sunActive = false;

  // 🌬️ VENTO
  bool windActive = false;
  double windForce = 0;

  // 🎨 VISUAL
  double colorPulseTime = 0;

  Player()
      : super(
          radius: baseRadius,
          paint: Paint()..color = Colors.white,
          priority: 10,
        );

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    add(CircleHitbox());
    anchor = Anchor.center;
    position = Vector2(baseX, gameRef.size.y / 2);
  }

  // 🔄 RESET TOTAL
  void reset(Vector2 gameSize) {
    isAlive = true;

    velocityY = 0;
    gravity = baseGravity;

    sunActive = false;
    windActive = false;
    windForce = 0;

    paint.color = Colors.white;
    colorPulseTime = 0;

    position = Vector2(baseX, gameSize.y / 2);
  }

  // 🕹️ INPUT
  void jump() {
    if (!isAlive) return;

    // 🌬️ SE ESTIVER NO VENTO → SOLTA COM ARCO NATURAL
    if (windActive) {
      clearWind();

      // impulso suave + salto normal
      velocityY = jumpForce * 0.75;
      return;
    }

    velocityY = jumpForce;
  }

  // 🌞 SOL — aumenta peso
  void applySun() {
    if (sunActive) return;
    sunActive = true;
    gravity = baseGravity * 1.8;
  }

  void clearSun() {
    if (!sunActive) return;
    sunActive = false;
    gravity = baseGravity;
  }

  // 🌬️ VENTO — puxa para esquerda
  void applyWind(double force) {
    windActive = true;
    windForce = force;
  }

  void clearWind() {
    windActive = false;
    windForce = 0;
  }

  // ☠️ MORTE
  void die() {
    if (!isAlive) return;
    isAlive = false;
    gameRef.endGame();
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!isAlive) return;

    // 🌬️ VENTO — arrasta para esquerda
    if (windActive) {
      x -= windForce * dt;

      // limite da tela
      if (x < radius) {
        x = radius;
      }
    } else {
      // retorno suave à linha base
      x += (baseX - x) * 4 * dt;
    }

    // ⬇️ GRAVIDADE
    velocityY += gravity * dt;
    y += velocityY * dt;

    // ⛔ TETO
    if (y - radius < 0) {
      y = radius;
      velocityY = 0;
    }

    // ☠️ CAIU DA TELA
    if (y - radius > gameRef.size.y) {
      die();
    }

    // 🎨 FEEDBACK VISUAL
    _updateVisualEffect(dt);
  }

  // 🎨 EFEITOS VISUAIS (pulsação suave)
  void _updateVisualEffect(double dt) {
    colorPulseTime += dt * 6;

    if (sunActive) {
      final t = (sin(colorPulseTime) + 1) / 2;
      paint.color =
          Color.lerp(Colors.white, Colors.orange, t)!;
    } else if (windActive) {
      final t = (sin(colorPulseTime) + 1) / 2;
      paint.color =
          Color.lerp(Colors.white, Colors.lightBlueAccent, t)!;
    } else {
      paint.color = Colors.white;
    }
  }
}
