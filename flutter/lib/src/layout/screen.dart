import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../components/heading.dart';
import '../components/icon_button.dart';
import '../theme/ds_theme.dart';
import '../tokens/ds_metrics.dart';
import '../tokens/ds_typography.dart';
import 'navigation_shell.dart';

/// Moldura de toda tela: "Voltar", título, conteúdo que rola e área segura.
/// Spec: `docs/components/screen.md`.
class DsScreen extends StatefulWidget {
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
  State<DsScreen> createState() => _DsScreenState();
}

class _DsScreenState extends State<DsScreen> {
  // Um por tela: destinos mantidos vivos dividiriam o controlador da rota.
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ds = DsTheme.of(context);
    final route = ModalRoute.of(context);
    final canLeave =
        widget.onBack != null || (route?.impliesAppBarDismissal ?? false);
    final closes = route is PageRoute && route.fullscreenDialog;
    final hasBar = canLeave || widget.actions.isNotEmpty;

    // O ícone cresce com o texto do aparelho, então a barra também.
    final barItem = math.max(
      DsSize.controlLg,
      MediaQuery.textScalerOf(context).scale(DsSize.iconLg) + DsSpace.s4,
    );
    assert(widget.actions.length <= 2, 'No máximo 2 ações na barra.');
    final step = widget.step;
    assert(step == null || (step.current >= 1 && step.current <= step.total));
    final stepText = step == null
        ? null
        : 'Etapa ${step.current} de ${step.total}';

    final screen = PrimaryScrollController(
      controller: _scroll,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          // Sem botões sobra só o fundo da barra de status.
          toolbarHeight: hasBar ? barItem : 0,
          leadingWidth: barItem,
          leading: canLeave
              ? Center(
                  child: DsIconButton(
                    icon: closes ? Icons.close : Icons.arrow_back,
                    label: closes ? 'Fechar' : 'Voltar',
                    onPressed:
                        widget.onBack ?? () => Navigator.maybePop(context),
                  ),
                )
              : null,
          actions: [
            ...widget.actions,
            if (widget.actions.isNotEmpty) const SizedBox(width: DsSpace.s1),
          ],
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            primary: true,
            padding: const EdgeInsets.symmetric(
              horizontal: DsSpace.s4,
              vertical: DsSpace.s6,
            ),
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: DsSize.formMaxWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: DsSpace.s8,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: DsSpace.s1,
                      children: [
                        if (stepText != null)
                          Text(
                            stepText,
                            style: ds.text.sm.tabular.copyWith(
                              color: ds.colors.textSecondary,
                            ),
                          ),
                        DsHeading(widget.title, level: 1),
                        if (widget.description != null)
                          Text(
                            widget.description!,
                            style: ds.text.base.copyWith(
                              color: ds.colors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                    ...widget.children,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    // Direto na navegação inferior, quem dá o nome é ela: outro escopo faria o
    // leitor tratar a troca de destino como tela nova e perder o lugar.
    if (DsNavigationShell.namesScreensOf(context, route)) return screen;

    // O nome fica fora da rolagem: no título, sumiria com a tela rolada e a
    // volta para ela seria muda.
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: [widget.title, ?stepText].join(', '),
      child: screen,
    );
  }
}
