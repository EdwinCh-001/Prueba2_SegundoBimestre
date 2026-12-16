import 'package:flutter_test/flutter_test.dart';
import 'package:prueba2/core/theme/app_theme.dart';

void main() {
  test('El tema principal usa el azul definido por diseño', () {
    final theme = buildAppTheme();
    expect(theme.colorScheme.primary, AppColors.primary);
  });
}
