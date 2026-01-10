import 'dart:math';
import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/material.dart';

import '../obstacle.dart';
import '../player.dart';

class SunObstacle extends Obstacle {
  SunObstacle() {
    final rand = Random();

    final blockHeight = rand.nextDouble() * 140 + 80;
    final yPos = rand.nextDouble() * (420 - blockHeight) + 40;

    add(_SunZone());
    add(_SunBlock(yPos, blockHeight));
  }
}

/// 🌞 ZONA DE CALOR — aumenta gravidade
class _SunZone extends RectangleComponent
    with CollisionCallbacks, HasGameRef {
  _SunZone()
      : super(
          size: Vector2(Obstacle.columnWidth, 0),
          paint: Paint()
            ..color =
                const Color.fromARGB(255, 255, 180, 60).withOpacity(0.25),
        );

  @override
  Future<void> onLoad() async {
    size.y = gameRef.size.y;
    add(RectangleHitbox(isSolid: false));
  }

  @override
  void onCollisionStart(Set<Vector2> _, PositionComponent other) {
    if (other is Player) {
      other.applySun();
    }
  }

  @override
  void onCollisionEnd(PositionComponent other) {
    if (other is Player) {
      other.clearSun();
    }
  }
}

/// ☠ BLOCO MORTAL DO SOL
class _SunBlock extends RectangleComponent with CollisionCallbacks {
  _SunBlock(double y, double h)
      : super(
          position: Vector2(0, y),
          size: Vector2(Obstacle.columnWidth, h),
          paint: Paint()..color = const Color.fromARGB(255, 180, 90, 20),
        );

  @override
  Future<void> onLoad() async {
    add(RectangleHitbox());

    add(
      TextComponent(
        text: '🌞',
        anchor: Anchor.center,
        position: size / 2,
        textRenderer: TextPaint(
          style: const TextStyle(fontSize: 32),
        ),
      ),
    );
  }

  @override
  void onCollision(Set<Vector2> _, PositionComponent other) {
    if (other is Player) {
      other.die(DeathCause.obstacle); // ✅ CORRETO
    }
  }
}
