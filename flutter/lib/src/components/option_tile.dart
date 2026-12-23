import 'package:flutter/material.dart';

import '../form/ds_form_field.dart';
import '../theme/ds_surface.dart';
import '../theme/ds_theme.dart';
import '../tokens/ds_metrics.dart';
import '../tokens/ds_typography.dart';
import 'pressable.dart';

/// Interno. Linha acionável de uma lista de escolhas ou de ações.
class DsOptionTile extends StatelessWidget {
  const DsOptionTile({
    super.key,
    required this.label,
    this.description,
    this.selected,
    this.destructive = false,
    required this.onPressed,
  });

  final String label;
  final String? description;

  /// `null` em ação: não há o que selecionar.
  final bool? selected;
  final bool destructive;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final ds = DsTheme.of(context);
    final c = ds.colors;
    final on = selected ?? false;
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: dsSentences([label, description]),
      child: DsPressable(
        onPressed: onPressed,
        builder: (context, state) => ExcludeSemantics(
          child: DsFocusRing(
            visible: state.focused,
            radius: ds.brand.radiusControl,
            child: Container(
              constraints: const BoxConstraints(minHeight: DsSize.touchTarget),
              padding: const EdgeInsets.symmetric(
                horizontal: DsSpace.s2,
                vertical: DsSpace.s3,
              ),
              decoration: BoxDecoration(
                color: state.pressed ? c.bgMuted : const Color(0x00000000),
                borderRadius: ds.radiusControl,
              ),
              child: Row(
                spacing: DsSpace.s2,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: (on ? ds.text.base.semibold : ds.text.base)
                              .copyWith(
                                color: destructive
                                    ? c.statusDangerText
                                    : c.textPrimary,
                              ),
                        ),
                        if (description != null)
                          Text(
                            description!,
                            style: ds.text.sm.copyWith(color: c.textSecondary),
                          ),
                      ],
                    ),
                  ),
                  if (on)
                    Icon(
                      Icons.check,
                      size: DsSize.iconLg,
                      applyTextScaling: true,
                      color: c.textPrimary,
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
