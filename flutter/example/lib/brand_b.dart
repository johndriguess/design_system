import 'package:design_system/design_system.dart';

DsScale _scale(Map<int, (double, double)> steps) => {
  for (final MapEntry(:key, :value) in steps.entries)
    key: Oklch(value.$1, value.$2, 160),
};

/// Marca B de demonstração, igual a `kitchen-sink/src/brand-b.css`.
/// Para testar a marca de um produto, cole os primitivos dele aqui.
final brandB = DsBrand(
  brand: _scale({
    50: (0.970, 0.020),
    100: (0.930, 0.040),
    200: (0.870, 0.070),
    300: (0.800, 0.090),
    400: (0.700, 0.120),
    500: (0.600, 0.130),
    600: (0.520, 0.120),
    700: (0.450, 0.105),
    800: (0.380, 0.090),
    900: (0.300, 0.070),
    950: (0.220, 0.050),
  }),
  neutral: _scale({
    for (final MapEntry(:key, :value) in DsBrand.defaultNeutral.entries)
      key: (value.l, 0.008),
  }),
  displayFamily: 'serif',
  radiusIndicator: 2,
  radiusControl: 2,
  radiusContainer: 4,
);
