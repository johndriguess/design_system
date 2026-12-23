import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../components/heading.dart';
import '../components/icon_button.dart';
import '../theme/ds_theme.dart';
import '../tokens/ds_metrics.dart';
import '../tokens/ds_typography.dart';
import 'navigation_shell.dart';

/// Interno. Barra, nome da tela e área segura, comuns a `DsScreen` e
/// `DsListScreen`. O [body] rola pelo controlador primário.
class DsScreenFrame extends StatefulWidget {
  const DsScreenFrame({
    super.key,
    required this.title,
    this.stepText,
    required this.actions,
    required this.onBack,
    required this.body,
  });

  final String title;
  final String? stepText;
  final List<DsIconButton> actions;
  final VoidCallback? onBack;
  final Widget body;

  @override
  State<DsScreenFrame> createState() => _DsScreenFrameState();
}

class _DsScreenFrameState extends State<DsScreenFrame> {
  // Um por tela: destinos mantidos vivos dividiriam o controlador da rota.
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
        body: SafeArea(child: widget.body),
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
      label: [widget.title, ?widget.stepText].join(', '),
      child: screen,
    );
  }
}

/// Interno. Etapa, título de nível 1 e descrição.
class DsScreenTitle extends StatelessWidget {
  const DsScreenTitle({
    super.key,
    required this.title,
    this.description,
    this.stepText,
  });

  final String title;
  final String? description;
  final String? stepText;

  @override
  Widget build(BuildContext context) {
    final ds = DsTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: DsSpace.s1,
      children: [
        if (stepText != null)
          Text(
            stepText!,
            style: ds.text.sm.tabular.copyWith(color: ds.colors.textSecondary),
          ),
        DsHeading(title, level: 1),
        if (description != null)
          Text(
            description!,
            style: ds.text.base.copyWith(color: ds.colors.textSecondary),
          ),
      ],
    );
  }
}
