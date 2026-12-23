import 'package:flutter/material.dart';

import '../form/ds_form_field.dart';
import '../theme/ds_theme.dart';
import '../tokens/ds_metrics.dart';
import '../tokens/ds_typography.dart';
import 'icon_button.dart';
import 'tone.dart';

/// Aviso dentro da tela, que continua visível. Spec: `docs/components/alert.md`.
class DsAlert extends StatelessWidget {
  const DsAlert({
    super.key,
    this.tone = DsTone.info,
    this.title,
    required this.message,
    this.actions = const [],
    this.onDismiss,
    this.announce = false,
  });

  final DsTone tone;
  final String? title;

  /// O que houve e o que fazer.
  final String message;

  /// Até 2 botões `secondary`.
  final List<Widget> actions;

  /// Mostra "Fechar aviso".
  final VoidCallback? onDismiss;

  /// `true` só quando o aviso **surge** depois de uma ação, para o leitor
  /// falar (NBR 17060, 5.1.1.20). Num aviso que já abre com a tela, ele
  /// atropelaria o nome da tela.
  final bool announce;

  @override
  Widget build(BuildContext context) {
    assert(actions.length <= 2, 'No máximo 2 ações num aviso.');
    final ds = DsTheme.of(context);
    final c = ds.colors;
    return Container(
      padding: const EdgeInsets.all(DsSpace.s3),
      decoration: BoxDecoration(
        color: tone.subtle(c),
        borderRadius: ds.radiusContainer,
        border: Border.all(color: tone.solid(c)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: DsSpace.s3,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: DsSpace.s2,
            children: [
              Expanded(
                child: Semantics(
                  container: true,
                  liveRegion: announce,
                  label: '${tone.spoken}: ${dsSentences([title, message])}',
                  child: ExcludeSemantics(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: DsSpace.s2,
                      children: [
                        Icon(
                          tone.icon,
                          size: DsSize.iconLg,
                          applyTextScaling: true,
                          color: tone.solid(c),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (title != null)
                                Text(
                                  title!,
                                  style: ds.text.base.semibold.copyWith(
                                    color: c.textPrimary,
                                  ),
                                ),
                              Text(
                                message,
                                style: ds.text.base.copyWith(
                                  color: c.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (onDismiss != null)
                DsIconButton(
                  icon: Icons.close,
                  label: 'Fechar aviso',
                  onPressed: onDismiss,
                ),
            ],
          ),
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
}
