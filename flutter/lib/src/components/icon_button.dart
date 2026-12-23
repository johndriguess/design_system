import 'package:flutter/material.dart';

import '../theme/ds_surface.dart';
import '../theme/ds_theme.dart';
import '../tokens/ds_metrics.dart';
import 'button_style.dart';
import 'pressable.dart';

/// Botão só com ícone. Spec: `docs/components/button.md`.
///
/// Use para ações recorrentes e reconhecíveis (voltar, fechar, buscar). Para o
/// resto, use `DsButton`.
class DsIconButton extends StatelessWidget {
  const DsIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.variant = DsButtonVariant.ghost,
    this.size = DsButtonSize.md,
    this.pressed,
    this.focusNode,
  }) : assert(label != '', 'O nome acessível é obrigatório (5.1.1.4).'),
       assert(
         variant == DsButtonVariant.ghost ||
             variant == DsButtonVariant.secondary,
         'Só ícone aceita ghost ou secondary.',
       );

  final IconData icon;

  /// Nome acessível e texto do tooltip (toque longo).
  final String label;
  final VoidCallback? onPressed;
  final DsButtonVariant variant;
  final DsButtonSize size;

  /// Não nulo: vira botão liga/desliga. O [label] não muda com o estado.
  final bool? pressed;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    assert(
      variant != DsButtonVariant.ghost || !DsInverseSurface.of(context),
      'ghost não tem contraste em DsInverseSurface (NBR 17060, 5.1.1.17). '
      'Use secondary.',
    );
    final ds = DsTheme.of(context);
    final (box, iconSize) = switch (size) {
      DsButtonSize.sm => (DsSize.controlSm, DsSize.iconMd),
      DsButtonSize.md => (DsSize.controlMd, DsSize.iconLg),
      DsButtonSize.lg => (DsSize.controlLg, DsSize.iconLg),
    };
    final on = pressed ?? false;

    return Semantics(
      container: true,
      button: true,
      enabled: onPressed != null,
      toggled: pressed,
      label: label,
      child: Tooltip(
        message: label,
        excludeFromSemantics: true,
        child: DsPressable(
          onPressed: onPressed,
          focusNode: focusNode,
          builder: (context, state) {
            final colors = dsButtonColors(ds, variant, state);
            return ExcludeSemantics(
              child: Opacity(
                opacity: onPressed == null ? 0.5 : 1,
                child: DsFocusRing(
                  visible: state.focused,
                  radius: ds.brand.radiusControl,
                  child: AnimatedContainer(
                    duration: DsMotion.of(context, DsMotion.fast),
                    curve: DsMotion.standard,
                    constraints: BoxConstraints(minWidth: box, minHeight: box),
                    padding: const EdgeInsets.all(DsSpace.s1),
                    decoration: BoxDecoration(
                      color: on ? ds.colors.accentSubtle : colors.background,
                      border: Border.all(
                        color: on ? ds.colors.borderStrong : colors.border,
                      ),
                      borderRadius: ds.radiusControl,
                    ),
                    child: Center(
                      widthFactor: 1,
                      heightFactor: 1,
                      child: Icon(
                        icon,
                        size: iconSize,
                        applyTextScaling: true,
                        color: on ? ds.colors.accentText : colors.foreground,
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
