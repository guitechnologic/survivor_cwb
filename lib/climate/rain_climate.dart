import 'dart:math';
import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/material.dart';

import '../obstacle.dart';
import '../player.dart';

class RainObstacle extends Obstacle {
  RainObstacle() : super(customSpeed: 240) {
    final rand = Random();
    final height = 90.0;
    final yPos = rand.nextDouble() * 350 + 40;

    add(_RainBlock(yPos, height));
  }
}

class _RainBlock extends RectangleComponent
    with CollisionCallbacks {
  _RainBlock(double y, double h)
      : super(
          position: Vector2.zero(),
          size: Vector2(Obstacle.columnWidth, h),
          paint: Paint()..color = Colors.grey,
        ) {
    this.y = y;
  }

  @override
  Future<void> onLoad() async {
    add(RectangleHitbox());
  }

  @override
  void onCollision(
      Set<Vector2> _, PositionComponent other) {
    if (other is Player) {
      other.die();
    }
  }
}
