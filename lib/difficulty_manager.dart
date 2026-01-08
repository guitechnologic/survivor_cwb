class DifficultyManager {
  double time = 0;

  double speed = 180;
  double spawnInterval = 2.0;

  void update(double dt) {
    time += dt;

    if (time > 15) {
      speed = 220;
      spawnInterval = 1.7;
    }
    if (time > 30) {
      speed = 260;
      spawnInterval = 1.4;
    }
    if (time > 45) {
      speed = 310;
      spawnInterval = 1.2;
    }
  }
}
