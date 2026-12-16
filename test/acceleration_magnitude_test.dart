import 'package:flutter_test/flutter_test.dart';
import 'package:prueba2/features/driver/domain/acceleration_magnitude.dart';

void main() {
  test('calcula la magnitud de aceleración de los tres ejes', () {
    expect(accelerationMagnitude(3, 4, 0), 5);
  });

  test('permanece en cero cuando el teléfono no tiene aceleración lineal', () {
    expect(accelerationMagnitude(0, 0, 0), 0);
  });

  test('elimina la gravedad en reposo y detecta movimiento del teléfono', () {
    final filter = LinearAccelerationFilter();

    expect(filter.addSample(0, 0, 9.81), 0);
    expect(filter.addSample(0, 0, 9.81), closeTo(0, 0.001));
    expect(filter.addSample(3, 0, 9.81), greaterThan(2));
  });
}
