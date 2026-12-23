import 'package:flutter/widgets.dart';

/// Espaçamento em passos de 4. Só estes valores: não existem 5, 7, 9 nem 10.
abstract final class DsSpace {
  static const double s1 = 4;
  static const double s2 = 8;
  static const double s3 = 12;
  static const double s4 = 16;
  static const double s6 = 24;
  static const double s8 = 32;
  static const double s12 = 48;
  static const double s16 = 64;
  static const double s24 = 96;
}

/// Dimensões de toque e de foco.
abstract final class DsSize {
  /// Área de toque mínima de todo controle (NBR 17060, 5.1.2.13).
  /// 48 atende ao Android (48dp) e ao iOS (44pt).
  static const double touchTarget = 48;

  static const double controlSm = 40;
  static const double controlMd = 48;
  static const double controlLg = 56;

  static const double iconSm = 16;
  static const double iconMd = 20;
  static const double iconLg = 24;

  static const double focusRingWidth = 2;
  static const double focusRingOffset = 2;

  /// Largura máxima de formulário e de texto corrido em tablet.
  static const double formMaxWidth = 640;

  /// Largura máxima de confirmação.
  static const double dialogMaxWidth = 448;
}

/// Durações e curvas.
abstract final class DsMotion {
  static const Duration fast = Duration(milliseconds: 120);
  static const Duration base = Duration(milliseconds: 200);
  static const Duration slow = Duration(milliseconds: 280);

  static const Curve standard = Cubic(0.2, 0, 0, 1);
  static const Curve easeOut = Cubic(0, 0, 0.2, 1);
  static const Curve easeIn = Cubic(0.4, 0, 1, 1);

  /// Duração que respeita "remover animações" do aparelho (NBR 17060, 5.1.2.1).
  /// Toda animação do app DEVE passar por aqui.
  static Duration of(BuildContext context, Duration duration) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
}
