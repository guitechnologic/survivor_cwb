import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/material.dart';
import 'survivor_game.dart';

enum PlayerState { normal, wind, sun }

class Player extends CircleComponent
    with CollisionCallbacks, HasGameRef<SurvivorGame> {
  static const double gravity = 900;
  static const double jumpForce = -380;

  double velocity = 0;
  double centerX = 0;

  PlayerState state = PlayerState.normal;
  double windForce = 0;

  Player()
      : super(
          radius: 18,
          paint: Paint()..color = Colors.white,
          anchor: Anchor.center,
        );

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(CircleHitbox());
  }

  @override
  void update(double dt) {
    super.update(dt);

    final g = state == PlayerState.sun ? gravity * 1.6 : gravity;
    velocity += g * dt;
    y += velocity * dt;

    if (state == PlayerState.wind) {
      x -= windForce * dt;
    } else {
      x += (centerX - x) * 2 * dt;
    }

    _handleScreenLimits();
  }

  void jump() {
    velocity = state == PlayerState.sun ? jumpForce * 0.6 : jumpForce;

    // ✅ 1 clique já liberta do vento
    if (state == PlayerState.wind) {
      clearEffects();
    }
  }

  void applyWind(double force) {
    state = PlayerState.wind;
    windForce = force;
  }

  void applySun() {
    state = PlayerState.sun;
    paint.color = Colors.orangeAccent;
  }

  void clearEffects() {
    state = PlayerState.normal;
    windForce = 0;
    paint.color = Colors.white;
  }

  void die() {
    gameRef.endGame();
  }

  void _handleScreenLimits() {
    // TOP → trava
    if (y - radius < 0) {
      y = radius;
      velocity = 0;
    }

    // RIGHT → trava
    if (x + radius > gameRef.size.x) {
      x = gameRef.size.x - radius;
    }

    // LEFT → morre
    if (x + radius < 0) {
      die();
    }

    // BOTTOM → morre
    if (y - radius > gameRef.size.y) {
      die();
    }
  }

  void reset(Vector2 size) {
    position = Vector2(size.x * 0.35, size.y / 2);
    centerX = x;
    velocity = 0;
    clearEffects();
  }
}
