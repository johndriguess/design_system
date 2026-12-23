import 'package:flutter/material.dart';

import '../components/icon_button.dart';
import '../tokens/ds_metrics.dart';
import 'screen_frame.dart';

/// Moldura de toda tela: "Voltar", título, conteúdo que rola e área segura.
/// Spec: `docs/components/screen.md`. Para lista longa, `DsListScreen`.
class DsScreen extends StatelessWidget {
  const DsScreen({
    super.key,
    required this.title,
    this.description,
    this.step,
    this.actions = const [],
    this.onBack,
    required this.children,
  }) : assert(title != '', 'Toda tela tem título (NBR 17060, 5.1.1.23).');

  /// Título de nível 1, também dito pelo leitor ao abrir a tela.
  final String title;
  final String? description;

  /// Posição num fluxo: "Etapa 2 de 4" (5.1.1.16).
  final ({int current, int total})? step;

  /// Ações da tela inteira, à direita da barra.
  final List<DsIconButton> actions;

  /// Só para tela sem outra embaixo na pilha, como a aberta por link. No resto
  /// "Voltar" aparece sozinho e respeita `PopScope`.
  final VoidCallback? onBack;

  /// Seções, com `s8` entre elas. Todas ficam montadas: formulário pode.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final step = this.step;
    assert(step == null || (step.current >= 1 && step.current <= step.total));
    final stepText = step == null
        ? null
        : 'Etapa ${step.current} de ${step.total}';
    return DsScreenFrame(
      title: title,
      stepText: stepText,
      actions: actions,
      onBack: onBack,
      body: SingleChildScrollView(
        primary: true,
        padding: const EdgeInsets.symmetric(
          horizontal: DsSpace.s4,
          vertical: DsSpace.s6,
        ),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: DsSize.formMaxWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: DsSpace.s8,
              children: [
                DsScreenTitle(
                  title: title,
                  description: description,
                  stepText: stepText,
                ),
                ...children,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
