import 'package:flutter/widgets.dart';

import '../theme/ds_theme.dart';

/// Tamanho visual do título, independente do nível.
enum DsHeadingSize { lg, xl, xl2, xl3, xl4 }

/// Título de tela ou de seção, anunciado como cabeçalho (NBR 17060, 5.1.1.5).
///
/// [level] é semântico (1 = título da tela, um por tela); [size] é visual.
/// O leitor de tela navega entre cabeçalhos: NUNCA use só `Text` em negrito.
class DsHeading extends StatelessWidget {
  const DsHeading(this.text, {super.key, required this.level, this.size})
    : assert(level >= 1 && level <= 6);

  final String text;
  final int level;

  /// Padrão: xl2 no nível 1, xl no nível 2, lg nos demais. Um passo abaixo da
  /// web, para o título caber em 320 de largura com texto a 200%.
  final DsHeadingSize? size;

  @override
  Widget build(BuildContext context) {
    final ds = DsTheme.of(context);
    final resolved =
        size ??
        switch (level) {
          1 => DsHeadingSize.xl2,
          2 => DsHeadingSize.xl,
          _ => DsHeadingSize.lg,
        };
    final style = switch (resolved) {
      DsHeadingSize.lg => ds.text.lg,
      DsHeadingSize.xl => ds.text.xl,
      DsHeadingSize.xl2 => ds.text.xl2,
      DsHeadingSize.xl3 => ds.text.xl3,
      DsHeadingSize.xl4 => ds.text.xl4,
    };
    return Semantics(
      header: true,
      headingLevel: level,
      child: Text(
        text,
        style: style.copyWith(
          color: ds.colors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
