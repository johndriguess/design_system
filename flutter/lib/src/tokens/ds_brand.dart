import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter/painting.dart' show Offset;

import 'oklch.dart';

/// Escala de um matiz: passo (50, 100, ... 950) → cor.
typedef DsScale = Map<int, Oklch>;

/// Camada 1: primitivos. É a única camada que a marca altera.
///
/// Componentes NUNCA leem daqui; leem `DsTheme.of(context).colors`.
/// Os padrões são os de `tokens/primitives.css`; o teste de paridade falha se
/// os dois divergirem. Toda marca nova DEVE passar em `DsContrast.failures`.
@immutable
class DsBrand {
  const DsBrand({
    this.neutral = defaultNeutral,
    this.brand = defaultBrand,
    this.red = defaultRed,
    this.amber = defaultAmber,
    this.green = defaultGreen,
    this.blue = defaultBlue,
    this.fontFamily,
    String? displayFamily,
    this.monoFamily = 'monospace',
    this.trackingUi = 0.06,
    this.trackingBody = 0.06,
    this.trackingHeading = 0.06,
    this.wordSpacing = 0.08,
    this.radiusIndicator = 4,
    this.radiusControl = 6,
    this.radiusContainer = 8,
    this.shadowRaisedOffset = const Offset(2, 2),
    this.shadowOverlayOffset = const Offset(6, 6),
  }) : displayFamily = displayFamily ?? fontFamily,
       assert(radiusIndicator >= 0 && radiusIndicator <= 4, 'Teto: 4'),
       assert(radiusControl >= 0 && radiusControl <= 6, 'Teto: 6'),
       assert(radiusContainer >= 0 && radiusContainer <= 8, 'Teto: 8');

  final DsScale neutral;
  final DsScale brand;
  final DsScale red;
  final DsScale amber;
  final DsScale green;
  final DsScale blue;

  /// Fonte de texto. `null` usa a do sistema.
  final String? fontFamily;

  /// Fonte dos títulos 2xl e maiores. Padrão: a mesma do texto.
  final String? displayFamily;
  final String monoFamily;

  /// Espaçamentos em `em`: proporção do tamanho da fonte, não pixels.
  final double trackingUi;
  final double trackingBody;
  final double trackingHeading;
  final double wordSpacing;

  /// Raios. A marca pode diminuir, nunca passar do teto (4 / 6 / 8).
  final double radiusIndicator;
  final double radiusControl;
  final double radiusContainer;

  /// Deslocamento da sombra dura. A cor vem de `borderFloating`; não há blur.
  final Offset shadowRaisedOffset;
  final Offset shadowOverlayOffset;

  static const DsScale defaultNeutral = {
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
  };

  static const DsScale defaultBrand = {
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
  };

  static const DsScale defaultRed = {
    50: Oklch(0.955, 0.022, 27),
    300: Oklch(0.800, 0.110, 25),
    400: Oklch(0.700, 0.170, 25),
    600: Oklch(0.530, 0.200, 27),
    700: Oklch(0.460, 0.180, 27),
    950: Oklch(0.270, 0.045, 27),
  };

  static const DsScale defaultAmber = {
    50: Oklch(0.960, 0.035, 85),
    300: Oklch(0.870, 0.110, 90),
    400: Oklch(0.800, 0.150, 80),
    600: Oklch(0.600, 0.140, 70),
    700: Oklch(0.500, 0.120, 60),
    950: Oklch(0.280, 0.040, 65),
  };

  static const DsScale defaultGreen = {
    50: Oklch(0.955, 0.025, 150),
    300: Oklch(0.840, 0.110, 150),
    400: Oklch(0.740, 0.150, 150),
    600: Oklch(0.530, 0.130, 150),
    700: Oklch(0.450, 0.110, 152),
    950: Oklch(0.270, 0.035, 152),
  };

  static const DsScale defaultBlue = {
    50: Oklch(0.955, 0.022, 240),
    300: Oklch(0.800, 0.090, 240),
    400: Oklch(0.700, 0.140, 240),
    600: Oklch(0.520, 0.170, 240),
    700: Oklch(0.450, 0.150, 240),
    950: Oklch(0.270, 0.040, 240),
  };
}
