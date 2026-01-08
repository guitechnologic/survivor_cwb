import 'dart:math';
import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/material.dart';

import '../obstacle.dart';
import '../player.dart';

class WindObstacle extends Obstacle {
  WindObstacle() {
    final rand = Random();
    final blockHeight = rand.nextDouble() * 40 + 60;
    final yPos = rand.nextDouble() * 300 + 80;

    add(_WindZone(0, yPos));
    add(_WindBlock(yPos, blockHeight));
    add(_WindZone(yPos + blockHeight, 600));
  }
}

class _WindZone extends RectangleComponent
    with CollisionCallbacks {
  _WindZone(double y, double height)
      : super(
          position: Vector2.zero(),
          size: Vector2(Obstacle.columnWidth, height),
          paint: Paint()
            ..color = Colors.blue.withOpacity(0.18),
        ) {
    this.y = y;
  }

  @override
  Future<void> onLoad() async {
    add(RectangleHitbox(isSolid: false));
  }

  @override
  void onCollisionStart(
      Set<Vector2> _, PositionComponent other) {
    if (other is Player) {
      other.applyWind(180);
    }
  }

  @override
  void onCollisionEnd(
      PositionComponent other) {
    if (other is Player) {
      other.clearEffects();
    }
  }
}

class _WindBlock extends RectangleComponent
    with CollisionCallbacks {
  _WindBlock(double y, double h)
      : super(
          position: Vector2.zero(),
          size: Vector2(Obstacle.columnWidth, h),
          paint: Paint()..color = Colors.blue,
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
