import 'package:flutter/painting.dart';

import '../theme/ds_theme.dart';
import 'pressable.dart';

enum DsButtonVariant {
  /// A ação principal. No máximo uma por região da tela.
  primary,

  /// Ações alternativas.
  secondary,

  /// Ações terciárias e barras de ferramentas.
  ghost,

  /// Ação destrutiva dentro da confirmação.
  danger,
}

/// `md` é o padrão. `sm` é menor só no visual: a área de toque continua 48x48.
enum DsButtonSize { sm, md, lg }

/// Cores de um botão num estado. Interno, compartilhado com o DsIconButton.
({Color background, Color border, Color foreground}) dsButtonColors(
  DsTheme ds,
  DsButtonVariant variant,
  DsPressState s,
) {
  final c = ds.colors;
  const none = Color(0x00000000);
  switch (variant) {
    case DsButtonVariant.primary:
      return (
        background: s.pressed
            ? c.accentActive
            : s.hovered
            ? c.accentHover
            : c.accent,
        border: none,
        foreground: c.onAccent,
      );
    case DsButtonVariant.secondary:
      return (
        background: s.pressed || s.hovered ? c.bgMuted : c.bgSurface,
        border: s.pressed ? c.borderStrong : c.borderControl,
        foreground: c.textPrimary,
      );
    case DsButtonVariant.ghost:
      return (
        background: s.pressed || s.hovered ? c.bgMuted : none,
        // Sem isto o toque some quando o fundo já é bgMuted.
        border: s.pressed ? c.borderControl : none,
        foreground: c.textPrimary,
      );
    case DsButtonVariant.danger:
      return (
        background: s.pressed || s.hovered
            ? c.statusDangerHover
            : c.statusDanger,
        border: none,
        foreground: c.onStatusDanger,
      );
  }
}
