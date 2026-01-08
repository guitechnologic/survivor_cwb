import 'dart:math';
import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/material.dart';

import '../obstacle.dart';
import '../player.dart';

class SunObstacle extends Obstacle {
  SunObstacle() {
    final rand = Random();
    final blockHeight = rand.nextDouble() * 40 + 60;
    final yPos = rand.nextDouble() * 300 + 80;

    add(_SunZone(0, yPos));
    add(_SunBlock(yPos, blockHeight));
    add(_SunZone(yPos + blockHeight, 600));
  }
}

class _SunZone extends RectangleComponent
    with CollisionCallbacks {
  _SunZone(double y, double height)
      : super(
          position: Vector2.zero(),
          size: Vector2(Obstacle.columnWidth, height),
          paint: Paint()
            ..color = Colors.orange.withOpacity(0.18),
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
      other.applySun();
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

class _SunBlock extends RectangleComponent
    with CollisionCallbacks {
  _SunBlock(double y, double h)
      : super(
          position: Vector2.zero(),
          size: Vector2(Obstacle.columnWidth, h),
          paint: Paint()..color = Colors.orange,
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
