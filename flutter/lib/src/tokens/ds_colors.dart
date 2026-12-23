import 'dart:ui' show Brightness;

import 'package:flutter/foundation.dart' show immutable, mapEquals;
import 'package:flutter/painting.dart' show Color;

import 'ds_brand.dart';
import 'oklch.dart';

/// Camada 2: cores por intenção de uso. É a única que componentes consomem.
///
/// Os nomes são os de `tokens/semantic.css` em camelCase
/// (`--text-primary` → `textPrimary`).
@immutable
class DsColors {
  const DsColors._(this.tokens);

  /// Resolve os semânticos a partir da marca e do tema.
  ///
  /// [highContrast] atende ao "Aumentar contraste" do iOS: texto secundário e
  /// bordas passam para a cor de maior contraste.
  factory DsColors.resolve(
    DsBrand brand,
    Brightness brightness, {
    bool highContrast = false,
  }) {
    final t = brightness == Brightness.light ? _light(brand) : _dark(brand);
    if (highContrast) {
      t['text-secondary'] = t['text-placeholder'] = t['text-primary']!;
      t['border-subtle'] = t['border-default'] = t['border-control'] =
          t['border-floating'] = t['border-strong']!;
    }
    return DsColors._(Map.unmodifiable(t));
  }

  /// Todos os tokens, com o nome usado no CSS (sem `--`).
  final Map<String, Color> tokens;

  Color get bgCanvas => tokens['bg-canvas']!;
  Color get bgSurface => tokens['bg-surface']!;
  Color get bgRaised => tokens['bg-raised']!;
  Color get bgMuted => tokens['bg-muted']!;
  Color get bgInverse => tokens['bg-inverse']!;
  Color get bgScrim => tokens['bg-scrim']!;
  Color get textPrimary => tokens['text-primary']!;
  Color get textSecondary => tokens['text-secondary']!;
  Color get textPlaceholder => tokens['text-placeholder']!;
  Color get textDisabled => tokens['text-disabled']!;
  Color get textInverse => tokens['text-inverse']!;
  Color get textLink => tokens['text-link']!;
  Color get borderSubtle => tokens['border-subtle']!;
  Color get borderDefault => tokens['border-default']!;
  Color get borderControl => tokens['border-control']!;
  Color get borderStrong => tokens['border-strong']!;
  Color get borderFloating => tokens['border-floating']!;
  Color get accent => tokens['accent']!;
  Color get accentHover => tokens['accent-hover']!;
  Color get accentActive => tokens['accent-active']!;
  Color get accentSubtle => tokens['accent-subtle']!;
  Color get accentText => tokens['accent-text']!;
  Color get onAccent => tokens['on-accent']!;
  Color get statusDanger => tokens['status-danger']!;
  Color get statusDangerHover => tokens['status-danger-hover']!;
  Color get statusDangerSubtle => tokens['status-danger-subtle']!;
  Color get statusDangerText => tokens['status-danger-text']!;
  Color get onStatusDanger => tokens['on-status-danger']!;
  Color get statusWarning => tokens['status-warning']!;
  Color get statusWarningSubtle => tokens['status-warning-subtle']!;
  Color get statusWarningText => tokens['status-warning-text']!;
  Color get onStatusWarning => tokens['on-status-warning']!;
  Color get statusSuccess => tokens['status-success']!;
  Color get statusSuccessSubtle => tokens['status-success-subtle']!;
  Color get statusSuccessText => tokens['status-success-text']!;
  Color get onStatusSuccess => tokens['on-status-success']!;
  Color get statusInfo => tokens['status-info']!;
  Color get statusInfoSubtle => tokens['status-info-subtle']!;
  Color get statusInfoText => tokens['status-info-text']!;
  Color get onStatusInfo => tokens['on-status-info']!;
  Color get chart1 => tokens['chart-1']!;
  Color get chart2 => tokens['chart-2']!;
  Color get chart3 => tokens['chart-3']!;
  Color get chart4 => tokens['chart-4']!;
  Color get chart5 => tokens['chart-5']!;
  Color get chart6 => tokens['chart-6']!;
  Color get chart7 => tokens['chart-7']!;
  Color get chart8 => tokens['chart-8']!;
  Color get focusRing => tokens['focus-ring']!;
  Color get focusRingInverse => tokens['focus-ring-inverse']!;

  static DsColors lerp(DsColors a, DsColors b, double t) => DsColors._({
    for (final k in a.tokens.keys) k: Color.lerp(a.tokens[k], b.tokens[k], t)!,
  });

  static Map<String, Color> _light(DsBrand b) => {
    'bg-canvas': b.neutral[100]!.toColor(),
    'bg-surface': b.neutral[0]!.toColor(),
    'bg-raised': b.neutral[0]!.toColor(),
    'bg-muted': b.neutral[150]!.toColor(),
    'bg-inverse': b.neutral[900]!.toColor(),
    'bg-scrim': const Oklch(0.155, 0.006, 255, 0.5).toColor(),
    'text-primary': b.neutral[900]!.toColor(),
    'text-secondary': b.neutral[600]!.toColor(),
    'text-placeholder': b.neutral[600]!.toColor(),
    'text-disabled': b.neutral[400]!.toColor(),
    'text-inverse': b.neutral[50]!.toColor(),
    'text-link': b.brand[700]!.toColor(),
    'border-subtle': b.neutral[200]!.toColor(),
    'border-default': b.neutral[300]!.toColor(),
    'border-control': b.neutral[500]!.toColor(),
    'border-strong': b.neutral[900]!.toColor(),
    'border-floating': b.neutral[900]!.toColor(),
    'accent': b.brand[600]!.toColor(),
    'accent-hover': b.brand[700]!.toColor(),
    'accent-active': b.brand[800]!.toColor(),
    'accent-subtle': b.brand[50]!.toColor(),
    'accent-text': b.brand[700]!.toColor(),
    'on-accent': b.neutral[0]!.toColor(),
    'status-danger': b.red[600]!.toColor(),
    'status-danger-hover': b.red[700]!.toColor(),
    'status-danger-subtle': b.red[50]!.toColor(),
    'status-danger-text': b.red[700]!.toColor(),
    'on-status-danger': b.neutral[0]!.toColor(),
    'status-warning': b.amber[600]!.toColor(),
    'status-warning-subtle': b.amber[50]!.toColor(),
    'status-warning-text': b.amber[700]!.toColor(),
    'on-status-warning': b.neutral[950]!.toColor(),
    'status-success': b.green[600]!.toColor(),
    'status-success-subtle': b.green[50]!.toColor(),
    'status-success-text': b.green[700]!.toColor(),
    'on-status-success': b.neutral[0]!.toColor(),
    'status-info': b.blue[600]!.toColor(),
    'status-info-subtle': b.blue[50]!.toColor(),
    'status-info-text': b.blue[700]!.toColor(),
    'on-status-info': b.neutral[0]!.toColor(),
    'chart-1': const Color(0xFF2569C9),
    'chart-2': const Color(0xFFC2560F),
    'chart-3': const Color(0xFF00806A),
    'chart-4': const Color(0xFF9C6B00),
    'chart-5': const Color(0xFFC2407A),
    'chart-6': const Color(0xFF2F8A1F),
    'chart-7': const Color(0xFF6A4CE2),
    'chart-8': const Color(0xFFD13438),
    'focus-ring': b.neutral[900]!.toColor(),
    'focus-ring-inverse': b.neutral[50]!.toColor(),
  };

  static Map<String, Color> _dark(DsBrand b) => {
    'bg-canvas': b.neutral[950]!.toColor(),
    'bg-surface': b.neutral[900]!.toColor(),
    'bg-raised': b.neutral[800]!.toColor(),
    'bg-muted': b.neutral[800]!.toColor(),
    'bg-inverse': b.neutral[50]!.toColor(),
    'bg-scrim': const Oklch(0.1, 0.006, 255, 0.7).toColor(),
    'text-primary': b.neutral[50]!.toColor(),
    'text-secondary': b.neutral[400]!.toColor(),
    'text-placeholder': b.neutral[400]!.toColor(),
    'text-disabled': b.neutral[600]!.toColor(),
    'text-inverse': b.neutral[900]!.toColor(),
    'text-link': b.brand[300]!.toColor(),
    'border-subtle': b.neutral[800]!.toColor(),
    'border-default': b.neutral[700]!.toColor(),
    'border-control': b.neutral[500]!.toColor(),
    'border-strong': b.neutral[50]!.toColor(),
    'border-floating': b.neutral[500]!.toColor(),
    'accent': b.brand[400]!.toColor(),
    'accent-hover': b.brand[300]!.toColor(),
    'accent-active': b.brand[200]!.toColor(),
    'accent-subtle': b.brand[900]!.toColor(),
    'accent-text': b.brand[300]!.toColor(),
    'on-accent': b.neutral[950]!.toColor(),
    'status-danger': b.red[400]!.toColor(),
    'status-danger-hover': b.red[300]!.toColor(),
    'status-danger-subtle': b.red[950]!.toColor(),
    'status-danger-text': b.red[300]!.toColor(),
    'on-status-danger': b.neutral[950]!.toColor(),
    'status-warning': b.amber[400]!.toColor(),
    'status-warning-subtle': b.amber[950]!.toColor(),
    'status-warning-text': b.amber[300]!.toColor(),
    'on-status-warning': b.neutral[950]!.toColor(),
    'status-success': b.green[400]!.toColor(),
    'status-success-subtle': b.green[950]!.toColor(),
    'status-success-text': b.green[300]!.toColor(),
    'on-status-success': b.neutral[950]!.toColor(),
    'status-info': b.blue[400]!.toColor(),
    'status-info-subtle': b.blue[950]!.toColor(),
    'status-info-text': b.blue[300]!.toColor(),
    'on-status-info': b.neutral[950]!.toColor(),
    'chart-1': const Color(0xFF338CED),
    'chart-2': const Color(0xFFE76624),
    'chart-3': const Color(0xFF00A888),
    'chart-4': const Color(0xFFD28E05),
    'chart-5': const Color(0xFFE24D8B),
    'chart-6': const Color(0xFF0AAC23),
    'chart-7': const Color(0xFF9887EF),
    'chart-8': const Color(0xFFEB6263),
    'focus-ring': b.neutral[50]!.toColor(),
    'focus-ring-inverse': b.neutral[900]!.toColor(),
  };

  @override
  bool operator ==(Object other) =>
      other is DsColors && mapEquals(other.tokens, tokens);

  @override
  int get hashCode => Object.hashAll(tokens.values);
}
