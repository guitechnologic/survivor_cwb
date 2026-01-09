import 'package:flame/components.dart';

abstract class Obstacle extends PositionComponent {
  double speed = 200;
  static const double columnWidth = 70;

  Obstacle({double? customSpeed}) {
    if (customSpeed != null) speed = customSpeed;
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
