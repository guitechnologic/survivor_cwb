import 'dart:math';

import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/material.dart';

import 'survivor_game.dart';

enum DeathCause { obstacle, outOfBounds }

class Player extends SpriteComponent
    with CollisionCallbacks, HasGameRef<SurvivorGame> {
  // 🎮 CONFIG MOBILE-FIRST
  static const double gravityBase = 900;
  static const double jumpForce = -460;
  static const double baseX = 120;

  Vector2 velocity = Vector2.zero();
  double gravity = gravityBase;

  bool isAlive = true;
  DeathCause? deathCause;

  // 🌞 SOL
  bool sunActive = false;

  // 🌬 VENTO
  bool windActive = false;
  double windForce = 0;

  // 🎨 VISUAL
  double colorPulseTime = 0;

  Player()
      : super(
          anchor: Anchor.center,
          priority: 10,
        );

  // 🚀 LOAD
  @override
  Future<void> onLoad() async {
    await super.onLoad();

    sprite = await Sprite.load('player/capybara.png');

    size = Vector2.all(80);
    anchor = Anchor.center;

    // ☠ ZONA INTERNA DE MORTE (corpo real da capivara)
    add(
      RectangleHitbox(
        size: Vector2(
          size.x * 0.60, // largura real do corpo
          size.y * 0.42, // altura real do corpo
        ),
        position: Vector2(
          size.x * 0.10, // centraliza horizontalmente
          size.y * 0.30, // ignora cabeça e patas
        ),
      )..collisionType = CollisionType.active,
    );
  }

  // 🔄 RESET TOTAL
  void reset(Vector2 gameSize) {
    isAlive = true;
    deathCause = null;

    velocity.setZero();
    gravity = gravityBase;

    sunActive = false;
    windActive = false;
    windForce = 0;

    colorPulseTime = 0;
    angle = 0;
    opacity = 1;

    position = Vector2(baseX, gameSize.y / 2);
  }

  // 🕹 INPUT
  void jump() {
    if (!isAlive) return;

    if (windActive) {
      clearWind();
      velocity.y = jumpForce * 0.8;
      return;
    }

    velocity.y = jumpForce;
  }

  // 🌞 SOL
  void applySun() {
    if (sunActive) return;
    sunActive = true;
    gravity = gravityBase * 2.8;
  }

  void clearSun() {
    if (!sunActive) return;
    sunActive = false;
    gravity = gravityBase;
  }

  // 🌪️ VENTO
  void applyWind(double force) {
    windActive = true;
    windForce = force;
  }

  void clearWind() {
    windActive = false;
    windForce = 0;
  }

  // ☠ MORTE
  void die(DeathCause cause) {
    if (!isAlive) return;

    isAlive = false;
    deathCause = cause;

    gameRef.onPlayerDeath(deathCause!);
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!isAlive) return;

    // 🌬 VENTO
    if (windActive) {
      x -= windForce * dt;
    } else {
      x += (baseX - x) * 4 * dt;
    }

    // ⬇ GRAVIDADE
    velocity.y += gravity * dt;
    y += velocity.y * dt;

    // ⛔ TETO
    if (y - size.y / 2 < 0) {
      y = size.y / 2;
      velocity.y = 0;
    }

    // ☠ CAIU DA TELA
    if (y - size.y / 2 > gameRef.size.y) {
      die(DeathCause.outOfBounds);
    }

    // ☠ SAIU TOTALMENTE À ESQUERDA
    if (x + size.x / 2 < 0) {
      die(DeathCause.outOfBounds);
    }

    _updateVisualEffect(dt);
  }

  // 🎨 FEEDBACK VISUAL
  void _updateVisualEffect(double dt) {
    colorPulseTime += dt * 6;

    if (sunActive) {
      final t = (sin(colorPulseTime) + 1) / 2;
      paint = Paint()
        ..color = Color.lerp(Colors.white, Colors.orange, t)!;
    } else if (windActive) {
      final t = (sin(colorPulseTime) + 1) / 2;
      paint = Paint()
        ..color = Color.lerp(Colors.white, Colors.lightBlueAccent, t)!;
    } else {
      paint = Paint()..color = Colors.white;
    }
  }
}
