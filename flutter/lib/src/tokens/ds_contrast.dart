import 'dart:math' as math;
import 'dart:ui' show Brightness;

import 'package:flutter/painting.dart';

import 'ds_brand.dart';
import 'ds_colors.dart';

/// Um par de tokens e o contraste mínimo entre eles.
class DsContrastPair {
  const DsContrastPair(this.fg, this.bg, this.min);

  final String fg;
  final String bg;
  final double min;
}

/// Resultado medido de um [DsContrastPair].
class DsContrastResult {
  const DsContrastResult(this.pair, this.ratio);

  final DsContrastPair pair;

  /// Arredondado para baixo em 2 casas: 4,499 não passa como 4,5.
  final double ratio;

  bool get pass => ratio >= pair.min;

  @override
  String toString() =>
      '${pair.fg} sobre ${pair.bg}: $ratio (mínimo ${pair.min})';
}

/// Contratos de contraste (NBR 17060, 5.1.1.17).
///
/// A norma remete ao nível AA da WCAG 2.1: 4,5:1 para texto e 3:1 para
/// elementos gráficos. O texto principal usa 7:1 por decisão do DS.
/// Espelha `kitchen-sink/src/contrast.ts`: mudou lá, mude aqui.
abstract final class DsContrast {
  static const _status = ['info', 'success', 'warning', 'danger'];
  static const _base = ['bg-canvas', 'bg-surface', 'bg-raised'];

  static final List<DsContrastPair> pairs = _build();

  static List<DsContrastPair> _build() {
    final out = <DsContrastPair>[];
    void add(List<String> fgs, List<String> bgs, double min) {
      for (final fg in fgs) {
        for (final bg in bgs) {
          out.add(DsContrastPair(fg, bg, min));
        }
      }
    }

    final solid = [for (final s in _status) 'status-$s'];
    final textBg = [
      ..._base,
      'bg-muted',
      'accent-subtle',
      for (final s in _status) 'status-$s-subtle',
    ];

    add(['text-primary'], textBg, 7);
    add(['text-secondary', 'text-placeholder'], textBg, 4.5);
    add(['text-link', 'accent-text'], [..._base, 'bg-muted'], 4.5);
    add(['accent-text', 'status-danger-text'], ['accent-subtle'], 4.5);
    add(['accent', 'border-strong', 'focus-ring'], ['accent-subtle'], 3);
    add(['border-strong'], ['bg-canvas', 'bg-surface'], 3);
    for (final s in _status) {
      add(['status-$s-text'], [..._base, 'status-$s-subtle'], 4.5);
      add(['on-status-$s'], ['status-$s'], 4.5);
      add(['status-$s'], ['status-$s-subtle'], 3);
    }
    add(['on-accent'], ['accent', 'accent-hover', 'accent-active'], 4.5);
    add(['on-status-danger'], ['status-danger-hover'], 4.5);
    add(['text-inverse'], ['bg-inverse'], 4.5);
    add(['border-control'], _base, 3);
    add(['accent', ...solid], _base, 3);
    add([for (var i = 1; i <= 8; i++) 'chart-$i'], ['bg-surface'], 3);
    add(['accent'], ['bg-muted'], 3);
    add(['focus-ring'], [..._base, 'bg-muted'], 3);
    add(['focus-ring-inverse'], ['bg-inverse', 'accent', ...solid], 3);
    return List.unmodifiable(out);
  }

  /// Razão de contraste da WCAG entre duas cores opacas.
  static double ratio(Color a, Color b) {
    final la = a.computeLuminance();
    final lb = b.computeLuminance();
    return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
  }

  static List<DsContrastResult> measure(DsColors colors) => [
    for (final p in pairs)
      DsContrastResult(
        p,
        (ratio(colors.tokens[p.fg]!, colors.tokens[p.bg]!) * 100).floor() / 100,
      ),
  ];

  /// Pares reprovados nos dois temas, com e sem alto contraste.
  /// Todo app DEVE ter um teste: `expect(DsContrast.failures(marca), isEmpty)`.
  static List<String> failures(DsBrand brand) => [
    for (final brightness in Brightness.values)
      for (final high in [false, true])
        for (final r in measure(
          DsColors.resolve(brand, brightness, highContrast: high),
        ))
          if (!r.pass)
            '[${brightness.name}${high ? ', alto contraste' : ''}] $r',
  ];
}
