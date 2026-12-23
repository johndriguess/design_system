import 'package:flutter/material.dart';

import '../theme/ds_theme.dart';
import '../tokens/ds_metrics.dart';
import '../tokens/ds_typography.dart';

/// Andamento que dá para medir: envio, importação. Spec:
/// `docs/components/progress-bar.md`.
///
/// Sem progresso conhecido, use `DsSpinner`: não há modo indeterminado.
class DsProgressBar extends StatelessWidget {
  const DsProgressBar({
    super.key,
    required this.label,
    required this.value,
    this.max = 1,
    this.valueText,
  }) : assert(max > 0);

  /// Gerúndio + objeto: "Importando clientes".
  final String label;
  final double value;
  final double max;

  /// "48 de 120". Sem ele, a porcentagem.
  final String? valueText;

  @override
  Widget build(BuildContext context) {
    final ds = DsTheme.of(context);
    final c = ds.colors;
    final ratio = (value / max).clamp(0.0, 1.0);
    // Para baixo: "100%" só quando acabou.
    final text = valueText ?? '${(ratio * 100).floor()}%';
    return Semantics(
      container: true,
      label: label,
      value: text,
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: DsSpace.s2,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: DsSpace.s4,
              children: [
                Text(
                  label,
                  style: ds.text.sm.medium.copyWith(color: c.textPrimary),
                ),
                Text(
                  text,
                  style: ds.text.sm.tabular.copyWith(color: c.textSecondary),
                ),
              ],
            ),
            ClipRRect(
              borderRadius: ds.radiusIndicator,
              child: ColoredBox(
                color: c.bgMuted,
                child: AnimatedFractionallySizedBox(
                  duration: DsMotion.of(context, DsMotion.base),
                  curve: DsMotion.standard,
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: ratio,
                  child: SizedBox(
                    height: DsSpace.s2,
                    child: ColoredBox(color: c.accent),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
