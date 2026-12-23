import 'package:flutter/material.dart';

import '../theme/ds_surface.dart';
import '../theme/ds_theme.dart';
import '../tokens/ds_metrics.dart';
import '../tokens/ds_typography.dart';
import 'heading.dart';
import 'pressable.dart';

/// Informação sobre um objeto (uma fatura, um cliente). Spec:
/// `docs/components/card.md`.
class DsCard extends StatelessWidget {
  /// Card parado. Pode ter ações.
  const DsCard({
    super.key,
    required this.title,
    this.description,
    this.level = 2,
    this.actions = const [],
    this.child,
  }) : onPressed = null;

  /// Card que leva ao detalhe: inteiro, é um botão só, com uma seta. Nada
  /// dentro dele pode ser acionável.
  const DsCard.tappable({
    super.key,
    required this.title,
    this.description,
    required VoidCallback this.onPressed,
    this.child,
  }) : level = null,
       actions = const [];

  final String title;
  final String? description;

  /// Nível do título: 2 direto na tela, 3 dentro de `DsSection`.
  final int? level;

  /// Botões no fim do card. Com o objeto em `semanticContext` se houver vários
  /// cards iguais.
  final List<Widget> actions;
  final VoidCallback? onPressed;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    assert(
      context.getElementForInheritedWidgetOfExactType<_InsideCard>() == null,
      'Card dentro de card. Separe com espaço ou DsSection.',
    );
    final ds = DsTheme.of(context);
    final c = ds.colors;

    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: DsSpace.s1,
      children: [
        if (level != null)
          DsHeading(title, level: level!, size: DsHeadingSize.lg)
        else
          Text(
            title,
            style: ds.text.base.semibold.copyWith(color: c.textPrimary),
          ),
        if (description != null)
          Text(
            description!,
            style: ds.text.sm.copyWith(color: c.textSecondary),
          ),
      ],
    );

    Widget surface({required Widget child, Color? color, Color? border}) =>
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(DsSpace.s4),
          decoration: BoxDecoration(
            color: color ?? c.bgSurface,
            borderRadius: ds.radiusContainer,
            border: Border.all(color: border ?? c.borderSubtle),
          ),
          child: _InsideCard(child: child),
        );

    if (onPressed == null) {
      return surface(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: DsSpace.s4,
          children: [
            heading,
            ?child,
            if (actions.isNotEmpty)
              Wrap(
                spacing: DsSpace.s2,
                runSpacing: DsSpace.s2,
                children: actions,
              ),
          ],
        ),
      );
    }

    return MergeSemantics(
      child: Semantics(
        button: true,
        child: DsPressable(
          onPressed: onPressed,
          builder: (context, state) => DsFocusRing(
            visible: state.focused,
            radius: ds.brand.radiusContainer,
            child: surface(
              color: state.pressed ? c.bgMuted : null,
              // Controle: a borda sutil não atinge 3:1.
              border: c.borderControl,
              child: Row(
                spacing: DsSpace.s2,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: DsSpace.s2,
                      children: [heading, ?child],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    size: DsSize.iconLg,
                    applyTextScaling: true,
                    color: c.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InsideCard extends InheritedWidget {
  const _InsideCard({required super.child});

  @override
  bool updateShouldNotify(_InsideCard oldWidget) => false;
}
