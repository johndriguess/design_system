// Marca do app. Copie para lib/, renomeie e preencha.
//
// - Altere só croma e matiz (2º e 3º números); mantenha a luminosidade (1º).
// - Depois, rode o teste: expect(DsContrast.failures(appBrand), isEmpty).
import 'package:design_system/design_system.dart';

const appBrand = DsBrand(
  brand: {
    50: Oklch(0.970, 0.020, 255),
    100: Oklch(0.930, 0.040, 255),
    200: Oklch(0.870, 0.070, 255),
    300: Oklch(0.800, 0.090, 255),
    400: Oklch(0.700, 0.140, 255),
    500: Oklch(0.600, 0.170, 255),
    600: Oklch(0.520, 0.170, 255),
    700: Oklch(0.450, 0.150, 255),
    800: Oklch(0.380, 0.120, 255),
    900: Oklch(0.300, 0.090, 255),
    950: Oklch(0.220, 0.060, 255),
  },

  // Neutros: mesma luminosidade, croma 0.004 a 0.012, matiz da marca.
  neutral: {
    0: Oklch(0.995, 0.006, 255),
    50: Oklch(0.985, 0.006, 255),
    100: Oklch(0.960, 0.006, 255),
    150: Oklch(0.945, 0.006, 255),
    200: Oklch(0.925, 0.006, 255),
    300: Oklch(0.870, 0.006, 255),
    400: Oklch(0.710, 0.006, 255),
    500: Oklch(0.560, 0.006, 255),
    600: Oklch(0.450, 0.006, 255),
    700: Oklch(0.370, 0.006, 255),
    800: Oklch(0.280, 0.006, 255),
    900: Oklch(0.210, 0.006, 255),
    950: Oklch(0.155, 0.006, 255),
  },

  // Declare a fonte em assets no pubspec.yaml do app.
  // fontFamily: 'Nome da Fonte',

  // Raios: podem diminuir, nunca passar de 4 / 6 / 8.
  radiusIndicator: 4,
  radiusControl: 6,
  radiusContainer: 8,
);
