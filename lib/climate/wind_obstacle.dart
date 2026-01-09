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

class _WindZone extends RectangleComponent
    with CollisionCallbacks, HasGameRef {
  _WindZone()
      : super(
          size: Vector2(Obstacle.columnWidth, 0),
          paint: Paint()
            ..color = Colors.blue.withOpacity(0.25),
        );

  @override
  Future<void> onLoad() async {
    size.y = gameRef.size.y;
    add(RectangleHitbox(isSolid: false));
  }

  @override
  void onCollisionStart(Set<Vector2> _, PositionComponent other) {
    if (other is Player) {
      other.applyWind(260);
    }
  }

  @override
  void onCollisionEnd(PositionComponent other) {
    if (other is Player) {
      other.clearWind();
    }
  }
}

class _WindBlock extends RectangleComponent
    with CollisionCallbacks {
  _WindBlock(double y, double h)
      : super(
          position: Vector2(0, y),
          size: Vector2(Obstacle.columnWidth, h),
          paint: Paint()..color = Colors.blueAccent,
        );

  @override
  Future<void> onLoad() async {
    add(RectangleHitbox());
  }

  @override
  void onCollision(Set<Vector2> _, PositionComponent other) {
    if (other is Player) {
      other.die();
    }
  }
}
