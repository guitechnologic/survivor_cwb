import 'package:flame/components.dart';
import 'package:flame/game.dart';

class CuritibaBackground extends PositionComponent
    with HasGameRef<FlameGame> {
  final List<String> assets;
  final double speed;
  final double opacity;

  final List<SpriteComponent> _sprites = [];

  CuritibaBackground({
    required this.assets,
    required this.speed,
    this.opacity = 0.2,
  });

  @override
  Future<void> onLoad() async {
    size = gameRef.size;

    double xOffset = 0;

    for (final asset in assets) {
      final sprite = await gameRef.loadSprite(asset);

      final spriteComponent = SpriteComponent(
        sprite: sprite,
        size: size,
        position: Vector2(xOffset, 0),
      );

      spriteComponent.paint.color =
          spriteComponent.paint.color.withOpacity(opacity);

      _sprites.add(spriteComponent);
      add(spriteComponent);

      xOffset += size.x;
    }
  }

  @override
  void update(double dt) {
    super.update(dt);

    for (final sprite in _sprites) {
      sprite.x -= speed * dt;
    }

    for (final sprite in _sprites) {
      if (sprite.x <= -size.x) {
        final maxX = _sprites
            .map((s) => s.x)
            .reduce((a, b) => a > b ? a : b);

        sprite.x = maxX + size.x;
      }
    }
  }
}
