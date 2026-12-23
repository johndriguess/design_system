import 'package:flutter/widgets.dart';

import '../theme/ds_theme.dart';
import '../tokens/ds_metrics.dart';
import '../tokens/ds_typography.dart';
import 'tone.dart';

/// Classificação curta de um item: "Paga", "Vencida", "Recorrente". Não é
/// acionável. Spec: `docs/components/badge.md`.
class DsBadge extends StatelessWidget {
  /// O texto diz o status sozinho; [tone] nulo é neutro.
  const DsBadge(String this.label, {super.key, this.tone})
    : count = null,
      countLabel = null;

  /// Contagem. [countLabel] diz o que é contado: "faturas em atraso".
  const DsBadge.count(int this.count, {super.key, required this.countLabel})
    : label = null,
      tone = null;

  final String? label;
  final DsTone? tone;
  final int? count;
  final String? countLabel;

  @override
  Widget build(BuildContext context) {
    final ds = DsTheme.of(context);
    final c = ds.colors;
    final n = count;
    return Container(
      constraints: const BoxConstraints(minHeight: DsSize.iconLg),
      padding: const EdgeInsets.symmetric(
        horizontal: DsSpace.s2,
        vertical: DsSpace.s1 / 2,
      ),
      decoration: BoxDecoration(
        color: tone?.solid(c) ?? c.bgMuted,
        borderRadius: ds.radiusIndicator,
      ),
      child: Text(
        n == null
            ? label!
            : n > 99
            ? '99+'
            : '$n',
        semanticsLabel: n == null ? null : '$n $countLabel',
        style: ds.text.xs.medium.tabular.copyWith(
          color: tone?.onSolid(c) ?? c.textPrimary,
        ),
      ),
    );
  }
}
