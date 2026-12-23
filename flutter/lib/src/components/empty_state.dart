import 'package:flutter/widgets.dart';

import '../theme/ds_theme.dart';
import '../tokens/ds_metrics.dart';
import 'heading.dart';

/// No lugar de uma lista vazia: o que falta, por quê e o que fazer. Spec:
/// `docs/components/empty-state.md`.
class DsEmptyState extends StatelessWidget {
  const DsEmptyState({
    super.key,
    required this.title,
    required this.description,
    this.level = 2,
    this.action,
  });

  /// "Nenhuma fatura encontrada".
  final String title;
  final String description;

  /// 2 direto na tela, 3 em `DsSection`.
  final int level;

  /// Um `DsButton`.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final ds = DsTheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: DsSpace.s6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: DsSpace.s4,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: DsSpace.s1,
            children: [
              DsHeading(title, level: level, size: DsHeadingSize.lg),
              Text(
                description,
                style: ds.text.base.copyWith(color: ds.colors.textSecondary),
              ),
            ],
          ),
          ?action,
        ],
      ),
    );
  }
}
