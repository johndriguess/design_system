import 'package:flutter/material.dart';

import '../theme/ds_surface.dart';
import '../theme/ds_theme.dart';
import '../tokens/ds_metrics.dart';
import '../tokens/ds_typography.dart';
import 'badge.dart';
import 'icon_button.dart';
import 'modal.dart';
import 'option_tile.dart';
import 'pressable.dart';

/// Ação de um item, no menu "Ações de…".
@immutable
class DsItemAction {
  const DsItemAction({
    required this.label,
    required this.onPressed,
    this.destructive = false,
  });

  /// Verbo + objeto: "Excluir fatura".
  final String label;
  final VoidCallback onPressed;
  final bool destructive;
}

/// Linha de uma lista. Spec: `docs/components/list.md`.
class DsListItem extends StatelessWidget {
  const DsListItem({
    super.key,
    required this.title,
    this.description,
    this.value,
    this.badge,
    this.onPressed,
    this.actions = const [],
  });

  /// O que identifica o item: "Fatura 1048".
  final String title;
  final String? description;

  /// Valor ou data, à direita se couber: "R$ 1.250,00".
  final String? value;
  final DsBadge? badge;

  /// Abre o detalhe. A linha inteira é um botão só.
  final VoidCallback? onPressed;

  /// Outras ações, num botão ao lado que abre uma lista. Não há gesto de
  /// deslizar nem toque longo (NBR 17060, 5.1.2.12).
  final List<DsItemAction> actions;

  Future<void> _openActions(BuildContext context) async {
    final chosen = await showDsSheet<DsItemAction>(
      context,
      title: title,
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final a in actions)
            DsOptionTile(
              label: a.label,
              destructive: a.destructive,
              onPressed: () => Navigator.pop(context, a),
            ),
        ],
      ),
    );
    // Só com a lista fechada: a ação pode abrir uma confirmação.
    chosen?.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    final ds = DsTheme.of(context);
    final c = ds.colors;

    final content = Padding(
      padding: const EdgeInsets.symmetric(vertical: DsSpace.s3),
      child: Row(
        spacing: DsSpace.s2,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: DsSpace.s1,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: DsSpace.s4,
                  children: [
                    Text(
                      title,
                      style: ds.text.base.medium.copyWith(color: c.textPrimary),
                    ),
                    if (value != null)
                      Text(
                        value!,
                        style: ds.text.base.tabular.copyWith(
                          color: c.textPrimary,
                        ),
                      ),
                  ],
                ),
                if (description != null)
                  Text(
                    description!,
                    style: ds.text.sm.copyWith(color: c.textSecondary),
                  ),
                if (badge != null)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: badge,
                  ),
              ],
            ),
          ),
          if (onPressed != null)
            Icon(
              Icons.chevron_right,
              size: DsSize.iconLg,
              applyTextScaling: true,
              color: c.textSecondary,
            ),
        ],
      ),
    );

    final main = MergeSemantics(
      child: onPressed == null
          ? Semantics(container: true, child: content)
          : Semantics(
              button: true,
              child: DsPressable(
                onPressed: onPressed,
                builder: (context, state) => DsFocusRing(
                  visible: state.focused,
                  radius: ds.brand.radiusControl,
                  inner: true,
                  child: ColoredBox(
                    color: state.pressed ? c.bgMuted : const Color(0x00000000),
                    child: content,
                  ),
                ),
              ),
            ),
    );
    if (actions.isEmpty) return main;
    return Row(
      children: [
        Expanded(child: main),
        DsIconButton(
          icon: Icons.more_vert,
          label: 'Ações de $title',
          onPressed: () => _openActions(context),
        ),
      ],
    );
  }
}
