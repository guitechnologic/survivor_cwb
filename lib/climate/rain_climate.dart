import 'dart:math';
import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/material.dart';

import '../obstacle.dart';
import '../player.dart';

class RainObstacle extends Obstacle {
  RainObstacle() {
    final rand = Random();

    final blockHeight = rand.nextDouble() * 140 + 80;
    final yPos = rand.nextDouble() * (420 - blockHeight) + 40;

    add(_RainBlock(yPos, blockHeight));
  }
}

/// ☠ BLOCO MORTAL DA CHUVA
class _RainBlock extends RectangleComponent with CollisionCallbacks {
  _RainBlock(double y, double h)
      : super(
          position: Vector2(0, y),
          size: Vector2(Obstacle.columnWidth, h),
          paint: Paint()..color = const Color.fromARGB(255, 40, 80, 140),
        );

  @override
  Future<void> onLoad() async {
    add(RectangleHitbox());

    add(
      TextComponent(
        text: '🌧',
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
