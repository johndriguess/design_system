import 'package:flutter/material.dart';

import '../theme/ds_surface.dart';
import '../theme/ds_theme.dart';
import '../tokens/ds_metrics.dart';
import 'ds_form_field.dart';

/// Linha interna de checkbox, rádio e switch: marcador à esquerda, rótulo à
/// direita (NBR 17060, 5.1.1.11). A linha inteira é a área de toque.
class DsOptionRow extends StatelessWidget {
  const DsOptionRow({
    super.key,
    required this.indicator,
    required this.label,
    this.description,
    this.required = false,
    this.enabled = true,
    required this.focused,
    required this.pressed,
  });

  final Widget indicator;
  final String label;
  final String? description;
  final bool required;
  final bool enabled;
  final bool focused;
  final bool pressed;

  @override
  Widget build(BuildContext context) {
    final ds = DsTheme.of(context);
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: DsFocusRing(
        visible: focused,
        radius: ds.brand.radiusControl,
        child: Container(
          constraints: const BoxConstraints(minHeight: DsSize.touchTarget),
          padding: const EdgeInsets.symmetric(vertical: DsSpace.s3),
          decoration: BoxDecoration(
            // Cor transparente: mantém a linha toda sensível ao toque.
            color: pressed ? ds.colors.bgMuted : const Color(0x00000000),
            borderRadius: ds.radiusControl,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: DsSpace.s3,
            children: [
              indicator,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: DsSpace.s1,
                  children: [
                    DsLabelText(label, required: required, style: ds.text.base),
                    if (description != null)
                      Text(
                        description!,
                        style: ds.text.sm.copyWith(
                          color: ds.colors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Caixa do checkbox ou círculo do rádio. Cresce com o texto do aparelho.
class DsCheckMark extends StatelessWidget {
  const DsCheckMark({
    super.key,
    required this.checked,
    required this.round,
    required this.error,
  });

  final bool checked;
  final bool round;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final ds = DsTheme.of(context);
    final c = ds.colors;
    final size = MediaQuery.textScalerOf(context).scale(DsSize.iconLg);
    return AnimatedContainer(
      duration: DsMotion.of(context, DsMotion.fast),
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: checked ? c.accent : c.bgSurface,
        border: Border.all(
          width: 2,
          color: error
              ? c.statusDanger
              : checked
              ? c.accent
              : c.borderControl,
        ),
        shape: round ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: round ? null : ds.radiusIndicator,
      ),
      child: !checked
          ? null
          : round
          ? Container(
              width: size * 0.4,
              height: size * 0.4,
              decoration: BoxDecoration(
                color: c.onAccent,
                shape: BoxShape.circle,
              ),
            )
          : Icon(Icons.check, size: size * 0.75, color: c.onAccent),
    );
  }
}
