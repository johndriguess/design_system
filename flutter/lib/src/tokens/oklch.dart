import 'dart:math' as math;
import 'dart:ui' show Color;

import 'package:flutter/foundation.dart' show immutable;

/// Cor em OKLCH, a mesma notação de `tokens/primitives.css`.
///
/// Cores fora do sRGB são cortadas canal a canal, como o navegador faz em tela
/// sRGB. `test/web_parity_test.dart` compara o resultado com o da web.
@immutable
class Oklch {
  const Oklch(this.l, this.c, this.h, [this.alpha = 1]);

  /// Luminosidade, de 0 a 1.
  final double l;

  /// Croma.
  final double c;

  /// Matiz, em graus.
  final double h;

  final double alpha;

  Color toColor() {
    final hr = h * math.pi / 180;
    final a = c * math.cos(hr);
    final b = c * math.sin(hr);

    final l1 = _cube(l + 0.3963377774 * a + 0.2158037573 * b);
    final m1 = _cube(l - 0.1055613458 * a - 0.0638541728 * b);
    final s1 = _cube(l - 0.0894841775 * a - 1.2914855480 * b);

    return Color.fromARGB(
      (alpha * 255).round(),
      _channel(4.0767416621 * l1 - 3.3077115913 * m1 + 0.2309699292 * s1),
      _channel(-1.2684380046 * l1 + 2.6097574011 * m1 - 0.3413193965 * s1),
      _channel(-0.0041960863 * l1 - 0.7034186147 * m1 + 1.7076147010 * s1),
    );
  }

  static double _cube(double v) => v * v * v;

  static int _channel(double linear) {
    final v = linear.clamp(0.0, 1.0);
    final s = v <= 0.0031308 ? 12.92 * v : 1.055 * math.pow(v, 1 / 2.4) - 0.055;
    return (s * 255).round();
  }

  @override
  bool operator ==(Object other) =>
      other is Oklch &&
      other.l == l &&
      other.c == c &&
      other.h == h &&
      other.alpha == alpha;

  @override
  int get hashCode => Object.hash(l, c, h, alpha);

  @override
  String toString() => 'oklch($l $c $h / $alpha)';
}
