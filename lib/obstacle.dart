import 'package:flame/components.dart';

abstract class Obstacle extends PositionComponent {
  static const double columnWidth = 70;

  /// Velocidade dinâmica (definida pelo SurvivorGame)
  double speed = 150;

  Obstacle() {
    size = Vector2(columnWidth, 0);
  }

  @override
  void update(double dt) {
    super.update(dt);

    x -= speed * dt;

    if (x + size.x < 0) {
      removeFromParent();
    }
  }
}
