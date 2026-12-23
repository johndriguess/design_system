import 'package:flutter/material.dart';

import '../theme/ds_surface.dart';
import '../theme/ds_theme.dart';
import '../tokens/ds_metrics.dart';
import '../tokens/ds_typography.dart';
import 'button_style.dart';
import 'pressable.dart';

export 'button_style.dart' show DsButtonSize, DsButtonVariant;

/// Botão com rótulo. Spec: `docs/components/button.md`.
///
/// ```dart
/// DsButton(
///   label: 'Salvar alterações',
///   variant: DsButtonVariant.primary,
///   loading: salvando,
///   loadingLabel: 'Salvando alterações',
///   onPressed: salvar,
/// )
/// ```
class DsButton extends StatelessWidget {
  const DsButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = DsButtonVariant.secondary,
    this.size = DsButtonSize.md,
    this.icon,
    this.semanticContext,
    this.loading = false,
    this.loadingLabel = 'Carregando',
    this.fullWidth = false,
    this.opensExternally = false,
    this.focusNode,
    this.autofocus = false,
  });

  /// Verbo no infinitivo + objeto: "Criar fatura".
  final String label;

  /// `null` desabilita. PREFIRA manter habilitado e explicar o erro ao acionar.
  final VoidCallback? onPressed;

  final DsButtonVariant variant;
  final DsButtonSize size;

  /// Ícone inicial. Reforça o rótulo, nunca o substitui.
  final IconData? icon;

  /// Lido depois do rótulo, para diferenciar botões repetidos numa lista:
  /// rótulo "Excluir", contexto "fatura 1234" (NBR 17060, 5.1.1.8).
  final String? semanticContext;

  /// Mostra o spinner, preserva a largura e ignora novos toques.
  final bool loading;

  /// Anunciado pelo leitor de tela quando [loading] começa (5.1.1.20).
  final String loadingLabel;

  /// Ocupa a largura disponível. Padrão nas ações de fim de tela.
  final bool fullWidth;

  /// Sai do app (navegador, mapa, telefone): mostra o ícone, avisa e é lido
  /// como link.
  final bool opensExternally;

  final FocusNode? focusNode;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    assert(
      variant != DsButtonVariant.ghost || !DsInverseSurface.of(context),
      'ghost não tem contraste em DsInverseSurface (NBR 17060, 5.1.1.17). '
      'Use secondary.',
    );
    final ds = DsTheme.of(context);
    final (
      double height,
      double padding,
      TextStyle style,
      double iconSize,
    ) = switch (size) {
      DsButtonSize.sm => (
        DsSize.controlSm,
        DsSpace.s3,
        ds.text.sm,
        DsSize.iconSm,
      ),
      DsButtonSize.md => (
        DsSize.controlMd,
        DsSpace.s4,
        ds.text.base,
        DsSize.iconMd,
      ),
      DsButtonSize.lg => (
        DsSize.controlLg,
        DsSpace.s6,
        ds.text.lg,
        DsSize.iconMd,
      ),
    };

    // O rótulo visível vem sempre primeiro no nome acessível (5.1.1.7).
    final name = [
      semanticContext == null ? label : '$label $semanticContext',
      if (opensExternally) 'abre fora do aplicativo',
      if (loading) loadingLabel,
    ].join(', ');

    final button = Semantics(
      container: true,
      button: !opensExternally,
      link: opensExternally,
      enabled: onPressed != null && !loading,
      // Região viva só durante o loading: a troca do nome é anunciada.
      liveRegion: loading,
      label: name,
      child: DsPressable(
        onPressed: onPressed,
        busy: loading,
        focusNode: focusNode,
        autofocus: autofocus,
        builder: (context, state) {
          final colors = dsButtonColors(ds, variant, state);
          final content = Row(
            mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: DsSpace.s2,
            children: [
              if (icon != null) Icon(icon),
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: style.medium.copyWith(color: colors.foreground),
                ),
              ),
              if (opensExternally) const Icon(Icons.open_in_new),
            ],
          );

          return ExcludeSemantics(
            child: Opacity(
              // No loading a cor fica cheia: o spinner precisa de 3:1.
              opacity: onPressed == null ? 0.5 : 1,
              child: DsFocusRing(
                visible: state.focused,
                radius: ds.brand.radiusControl,
                child: AnimatedContainer(
                  duration: DsMotion.of(context, DsMotion.fast),
                  curve: DsMotion.standard,
                  constraints: BoxConstraints(minHeight: height),
                  padding: EdgeInsets.symmetric(
                    horizontal: padding,
                    vertical: DsSpace.s1,
                  ),
                  decoration: BoxDecoration(
                    color: colors.background,
                    border: Border.all(color: colors.border),
                    borderRadius: ds.radiusControl,
                  ),
                  child: IconTheme.merge(
                    data: IconThemeData(
                      color: colors.foreground,
                      size: iconSize,
                      applyTextScaling: true,
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Visibility.maintain(visible: !loading, child: content),
                        if (loading)
                          SizedBox.square(
                            dimension: MediaQuery.textScalerOf(
                              context,
                            ).scale(iconSize),
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: colors.foreground,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
    if (fullWidth) return button;
    // Num pai que estica, fica do tamanho do rótulo e alinhado ao texto.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: button,
    );
  }
}
