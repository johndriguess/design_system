// O CSS da web é a fonte dos tokens. Estes testes falham se o Dart divergir.
//
// - Estrutura: lê tokens/*.css e refaz a resolução primitivo → semântico.
// - Cor final: fixtures/web_colors.json foi capturado do Chromium com o CSS real.
import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';

import 'brand_b.dart';

/// Declarações `--nome: valor`, sem comentários (eles também citam tokens).
Map<String, String> declarations(String css) => {
  for (final m in RegExp(
    r'--([a-z0-9-]+):\s*([^;]+);',
  ).allMatches(css.replaceAll(RegExp(r'/\*[\s\S]*?\*/'), '')))
    m[1]!: m[2]!.trim(),
};

String read(String path) => File('../$path').readAsStringSync();

Color? parseColor(String value, Map<String, String> vars) {
  final ref = RegExp(r'^var\(--([a-z0-9-]+)\)$').firstMatch(value);
  if (ref != null) {
    final target = vars[ref[1]];
    return target == null ? null : parseColor(target, vars);
  }
  if (value.startsWith('#')) {
    return Color(0xFF000000 | int.parse(value.substring(1), radix: 16));
  }
  if (value.startsWith('oklch(')) {
    final n = RegExp(
      r'[\d.]+',
    ).allMatches(value).map((m) => double.parse(m[0]!)).toList();
    return Oklch(n[0], n[1], n[2], n.length > 3 ? n[3] : 1).toColor();
  }
  return null;
}

void main() {
  final primitives = declarations(read('tokens/primitives.css'));
  final semantic = read('tokens/semantic.css');
  final light = declarations(
    semantic.substring(0, semantic.indexOf('@media (pointer')),
  );
  final dark = declarations(
    semantic.substring(semantic.indexOf('[data-theme="dark"] {')),
  );
  final brandBVars = declarations(read('kitchen-sink/src/brand-b.css'));

  for (final (name, brand, overrides) in [
    ('padrão', const DsBrand(), <String, String>{}),
    ('B', brandB, brandBVars),
  ]) {
    for (final brightness in Brightness.values) {
      test('semânticos iguais ao CSS: marca $name, ${brightness.name}', () {
        final vars = {
          ...primitives,
          ...overrides,
          ...light,
          if (brightness == Brightness.dark) ...dark,
        };
        final expected = {
          for (final k in light.keys) k: ?parseColor(vars[k]!, vars),
        };
        final actual = DsColors.resolve(brand, brightness).tokens;
        expect(expected.length, greaterThan(45));
        expect(actual.keys.toSet(), expected.keys.toSet());
        for (final k in expected.keys) {
          expect(actual[k], expected[k], reason: k);
        }
      });

      test(
        'cor final igual à do navegador: marca $name, ${brightness.name}',
        () {
          final web =
              (jsonDecode(
                        File(
                          'test/fixtures/web_colors.json',
                        ).readAsStringSync(),
                      )
                      as Map<
                        String,
                        dynamic
                      >)['${name == 'B' ? 'b' : 'default'}-'
                      '${brightness.name}']
                  as Map<String, dynamic>;
          final actual = DsColors.resolve(brand, brightness).tokens;
          for (final MapEntry(:key, value: color) in actual.entries) {
            final hex = int.parse((web[key] as String).substring(1), radix: 16);
            // Com transparência, o canvas perde precisão ao guardar o RGB.
            final tolerance = color.a < 1 ? 3 : 1;
            final channels = {
              'r': ((color.r * 255).round(), hex >> 24 & 0xFF),
              'g': ((color.g * 255).round(), hex >> 16 & 0xFF),
              'b': ((color.b * 255).round(), hex >> 8 & 0xFF),
              'a': ((color.a * 255).round(), hex & 0xFF),
            };
            channels.forEach((c, v) {
              expect(v.$1, closeTo(v.$2, tolerance), reason: '$key.$c');
            });
          }
        },
      );
    }
  }

  test('escala de texto igual à do theme.css', () {
    final theme = declarations(read('tokens/theme.css'));
    final t = DsTypography(const DsBrand());
    final styles = {
      'xs': t.xs,
      'sm': t.sm,
      'base': t.base,
      'lg': t.lg,
      'xl': t.xl,
      '2xl': t.xl2,
      '3xl': t.xl3,
      '4xl': t.xl4,
    };
    styles.forEach((name, style) {
      final rem = double.parse(theme['text-$name']!.replaceAll('rem', ''));
      final height = double.parse(theme['text-$name--line-height']!);
      expect(style.fontSize, rem * 16, reason: name);
      expect(style.height, height, reason: name);
      expect(style.letterSpacing, closeTo(rem * 16 * 0.06, 1e-9));
    });
  });

  test('raios, espaçamento de texto e durações iguais aos do CSS', () {
    double rem(String k) =>
        double.parse(primitives[k]!.replaceAll('rem', '')) * 16;
    double em(String k) => double.parse(primitives[k]!.replaceAll('em', ''));
    const b = DsBrand();
    expect(b.radiusIndicator, rem('radius-indicator-value'));
    expect(b.radiusControl, rem('radius-control-value'));
    expect(b.radiusContainer, rem('radius-container-value'));
    expect(b.trackingUi, em('tracking-ui'));
    expect(b.trackingBody, em('tracking-body'));
    expect(b.trackingHeading, em('tracking-heading'));
    expect(b.wordSpacing, em('word-spacing'));
    expect('${DsMotion.fast.inMilliseconds}ms', light['duration-fast']);
    expect('${DsMotion.base.inMilliseconds}ms', light['duration-base']);
    expect('${DsMotion.slow.inMilliseconds}ms', light['duration-slow']);
  });
}
