import 'package:flutter/widgets.dart';

import '../components/heading.dart';
import '../theme/ds_theme.dart';
import '../tokens/ds_metrics.dart';

/// Parte de uma tela, com título. Spec: `docs/components/screen.md`.
class DsSection extends StatelessWidget {
  const DsSection({
    super.key,
    required this.title,
    this.description,
    this.level = 2,
    required this.children,
  }) : assert(level > 1, 'O nível 1 é o título da tela, do DsScreen.');

  final String title;
  final String? description;

  /// 2 direto na tela; 3 dentro de outra seção.
  final int level;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final ds = DsTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: DsSpace.s4,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: DsSpace.s1,
          children: [
            DsHeading(title, level: level),
            if (description != null)
              Text(
                description!,
                style: ds.text.base.copyWith(color: ds.colors.textSecondary),
              ),
          ],
        ),
        ...children,
      ],
    );
  }
}
