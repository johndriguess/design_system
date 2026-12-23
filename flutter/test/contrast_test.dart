import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';

import 'brand_b.dart';

void main() {
  test('contratos de contraste da marca padrão', () {
    expect(DsContrast.failures(const DsBrand()), isEmpty);
  });

  test('contratos de contraste da marca B', () {
    expect(DsContrast.failures(brandB), isEmpty);
  });

  test('uma marca clara demais é reprovada', () {
    final clara = DsBrand(
      brand: {...DsBrand.defaultBrand, 600: const Oklch(0.80, 0.09, 255)},
    );
    expect(
      DsContrast.failures(clara),
      contains(startsWith('[light] on-accent sobre accent:')),
    );
  });

  test('raio acima do teto não é aceito', () {
    expect(
      () => DsBrand(radiusControl: double.parse('12')),
      throwsAssertionError,
    );
  });
}
