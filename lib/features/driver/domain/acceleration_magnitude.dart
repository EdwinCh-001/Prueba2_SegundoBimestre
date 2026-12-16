import 'dart:math' as math;

double accelerationMagnitude(double x, double y, double z) {
  return math.sqrt(x * x + y * y + z * z);
}

class LinearAccelerationFilter {
  LinearAccelerationFilter({this.gravitySmoothing = 0.8});

  final double gravitySmoothing;
  double? _gravityX;
  double? _gravityY;
  double? _gravityZ;

  double addSample(double x, double y, double z) {
    if (_gravityX == null || _gravityY == null || _gravityZ == null) {
      _gravityX = x;
      _gravityY = y;
      _gravityZ = z;
      return 0;
    }

    _gravityX = gravitySmoothing * _gravityX! + (1 - gravitySmoothing) * x;
    _gravityY = gravitySmoothing * _gravityY! + (1 - gravitySmoothing) * y;
    _gravityZ = gravitySmoothing * _gravityZ! + (1 - gravitySmoothing) * z;

    return accelerationMagnitude(
      x - _gravityX!,
      y - _gravityY!,
      z - _gravityZ!,
    );
  }

  void reset() {
    _gravityX = null;
    _gravityY = null;
    _gravityZ = null;
  }
}
