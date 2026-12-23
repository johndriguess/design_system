import 'package:flutter/painting.dart';

import 'ds_brand.dart';

/// Escala fechada de texto, a mesma da web (o `text-5xl`, só de marketing,
/// ficou de fora).
///
/// Os tamanhos são lógicos: o `Text` multiplica pelo tamanho de fonte escolhido
/// no aparelho. NUNCA desligue isso com `TextScaler.noScaling`.
class DsTypography {
  DsTypography(this._brand);

  final DsBrand _brand;

  /// Metadados. Nunca corpo, rótulo de campo ou botão.
  late final TextStyle xs = _style(12, 1.5, _brand.trackingUi);
  late final TextStyle sm = _style(14, 1.5, _brand.trackingUi);

  /// Corpo padrão, campos e botões.
  late final TextStyle base = _style(16, 1.5, _brand.trackingBody);
  late final TextStyle lg = _style(18, 1.5, _brand.trackingBody);
  late final TextStyle xl = _style(20, 1.4, _brand.trackingBody);
  late final TextStyle xl2 = _style(24, 1.3, _brand.trackingHeading, true);
  late final TextStyle xl3 = _style(30, 1.25, _brand.trackingHeading, true);
  late final TextStyle xl4 = _style(36, 1.2, _brand.trackingHeading, true);

  TextStyle _style(
    double size,
    double height,
    double tracking, [
    bool display = false,
  ]) => TextStyle(
    fontSize: size,
    height: height,
    leadingDistribution: TextLeadingDistribution.even,
    // `em` no CSS é proporcional à fonte; no Flutter o valor é em pixels.
    letterSpacing: size * tracking,
    wordSpacing: size * _brand.wordSpacing,
    fontFamily: display ? _brand.displayFamily : _brand.fontFamily,
    fontWeight: display ? FontWeight.w600 : FontWeight.w400,
  );
}

extension DsTextStyle on TextStyle {
  TextStyle get medium => copyWith(fontWeight: FontWeight.w500);
  TextStyle get semibold => copyWith(fontWeight: FontWeight.w600);

  /// Algarismos de mesma largura: preços, métricas, contadores, datas.
  TextStyle get tabular =>
      copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}
