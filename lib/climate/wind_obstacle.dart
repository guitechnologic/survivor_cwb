import 'dart:math';
import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/material.dart';

import '../obstacle.dart';
import '../player.dart';

class WindObstacle extends Obstacle {
  WindObstacle() {
    final rand = Random();

    final blockHeight = rand.nextDouble() * 160 + 60;
    final yPos = rand.nextDouble() * (420 - blockHeight) + 40;

    add(_WindZone());
    add(_WindBlock(yPos, blockHeight));
  }
}

/// 🌬 ZONA DE VENTO — apenas empurra
class _WindZone extends RectangleComponent
    with CollisionCallbacks, HasGameRef {
  _WindZone()
      : super(
          size: Vector2(Obstacle.columnWidth, 0),
          paint: Paint()
            ..color =
                const Color.fromARGB(255, 179, 182, 184).withOpacity(0.25),
        );

  @override
  Future<void> onLoad() async {
    size.y = gameRef.size.y;
    add(RectangleHitbox(isSolid: false));
  }

  @override
  void onCollisionStart(Set<Vector2> _, PositionComponent other) {
    if (other is Player) {
      other.applyWind(340);
    }
  }

  @override
  void onCollisionEnd(PositionComponent other) {
    if (other is Player) {
      other.clearWind();
    }
  }
}

/// ☠ BLOCO MORTAL DO VENTO
class _WindBlock extends RectangleComponent with CollisionCallbacks {
  _WindBlock(double y, double h)
      : super(
          position: Vector2(0, y),
          size: Vector2(Obstacle.columnWidth, h),
          paint: Paint()..color = const Color.fromARGB(255, 80, 86, 91),
        );

  @override
  Future<void> onLoad() async {
    add(RectangleHitbox());

    add(
      TextComponent(
        text: '🌪️',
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
      other.die(DeathCause.obstacle); // ✅ correto
    }
  }
}
