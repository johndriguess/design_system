import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../components/alert.dart';
import '../components/button.dart';
import '../components/icon_button.dart';
import '../components/loading.dart';
import '../components/tone.dart';
import '../theme/ds_surface.dart';
import '../theme/ds_theme.dart';
import '../tokens/ds_metrics.dart';
import '../tokens/ds_typography.dart';
import 'screen_frame.dart';

/// Tela de uma lista longa: os itens são montados aos poucos. Spec:
/// `docs/components/list.md`.
///
/// Sem rolagem infinita: "Carregar mais" mantém o fim da lista alcançável e o
/// leitor de tela no lugar.
class DsListScreen extends StatefulWidget {
  const DsListScreen({
    super.key,
    required this.title,
    this.description,
    this.actions = const [],
    this.onBack,
    this.header = const [],
    required this.unit,
    required this.itemCount,
    required this.itemBuilder,
    this.total,
    this.onLoadMore,
    this.loading = false,
    this.error,
    required this.empty,
  }) : assert(title != '', 'Toda tela tem título (NBR 17060, 5.1.1.23).');

  final String title;
  final String? description;
  final List<DsIconButton> actions;

  /// Como em `DsScreen`: só para tela sem outra embaixo.
  final VoidCallback? onBack;

  /// Busca, ordenação e filtros. Ficam sempre montados.
  final List<Widget> header;

  /// O que a lista tem: `(one: 'fatura', many: 'faturas')`.
  final ({String one, String many}) unit;

  /// Itens já carregados.
  final int itemCount;

  /// `DsListItem`, de preferência.
  final IndexedWidgetBuilder itemBuilder;

  /// Quantos existem no servidor, se ele disser.
  final int? total;

  /// Traz a próxima página. `null` quando não há mais. Se lançar erro, a lista
  /// avisa e deixa tentar de novo.
  final Future<void> Function()? onLoadMore;

  /// Primeira carga, busca ou atualização. A lista anterior continua à vista.
  final bool loading;

  /// `DsAlert` com "Tentar de novo", quando a carga falha.
  final Widget? error;

  /// `DsEmptyState`. Só aparece sem itens, sem carga e sem [error].
  final Widget empty;

  @override
  State<DsListScreen> createState() => _DsListScreenState();
}

class _DsListScreenState extends State<DsListScreen> {
  /// Índice do primeiro item de cada página, da segunda em diante.
  final _starts = <int>[];
  final _newPageKey = GlobalKey<_PageLineState>();
  bool _loadingMore = false;
  bool _failed = false;

  /// Troca a cada página: a contagem nova não é dita por cima do foco.
  int _loads = 0;

  @override
  void didUpdateWidget(DsListScreen old) {
    super.didUpdateWidget(old);
    _starts.removeWhere((s) => s >= widget.itemCount);
    if (widget.loading && !old.loading) _failed = false;
    if (_loadingMore && widget.itemCount > old.itemCount) _loads++;
  }

  Future<void> _loadMore() async {
    if (_loadingMore) return;
    final before = widget.itemCount;
    setState(() {
      _loadingMore = true;
      _failed = false;
    });
    var failed = false;
    try {
      await widget.onLoadMore!();
    } on Object {
      failed = true;
    }
    if (!mounted) return;
    // O app acabou de pedir o rebuild com os itens novos.
    WidgetsBinding.instance.ensureVisualUpdate();
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    final grew = widget.itemCount > before;
    setState(() {
      _loadingMore = false;
      _failed = failed;
      if (grew) _starts.add(before);
    });
    if (grew) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _newPageKey.currentState?.focus(),
      );
    }
  }

  String _range(int start) {
    final next = _starts.where((s) => s > start).firstOrNull;
    final end = next ?? widget.itemCount;
    final total = widget.total;
    return '${start + 1} a $end${total == null ? '' : ' de $total'}';
  }

  @override
  Widget build(BuildContext context) {
    final ds = DsTheme.of(context);
    final (:one, :many) = widget.unit;
    final count = widget.itemCount;
    final all = widget.total ?? count;
    final partial = widget.total == null && widget.onLoadMore != null;
    final isEmpty = count == 0;

    return DsScreenFrame(
      title: widget.title,
      actions: widget.actions,
      onBack: widget.onBack,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final side = math.max(
            DsSpace.s4,
            (constraints.maxWidth - DsSize.formMaxWidth) / 2,
          );
          Widget box(List<Widget> children, {double top = 0}) => SliverPadding(
            padding: EdgeInsets.fromLTRB(side, top, side, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: DsSpace.s4,
                children: children,
              ),
            ),
          );

          return CustomScrollView(
            primary: true,
            semanticChildCount: count,
            slivers: [
              box(top: DsSpace.s6, [
                DsScreenTitle(
                  title: widget.title,
                  description: widget.description,
                ),
                ...widget.header,
                DsLoadable(
                  key: ValueKey(_loads),
                  loading: widget.loading,
                  loadingLabel: 'Carregando $many',
                  summary: widget.error != null
                      ? null
                      : partial
                      ? 'Mostrando $count ${count == 1 ? one : many}'
                      : '$all ${all == 1 ? one : many}',
                  child: isEmpty ? null : const SizedBox.shrink(),
                ),
                ?widget.error,
                if (isEmpty && !widget.loading && widget.error == null)
                  widget.empty,
              ]),
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: side),
                sliver: SliverList.builder(
                  itemCount: count,
                  itemBuilder: (context, i) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_starts.contains(i))
                        _PageLine(
                          key: i == _starts.last ? _newPageKey : ValueKey(i),
                          _range(i),
                        ),
                      if (i > 0)
                        Divider(height: 1, color: ds.colors.borderSubtle),
                      widget.itemBuilder(context, i),
                    ],
                  ),
                ),
              ),
              if (!isEmpty && widget.onLoadMore != null)
                box(top: DsSpace.s4, [
                  if (widget.total != null)
                    Text(
                      '1 a $count de ${widget.total}',
                      style: ds.text.sm.tabular.copyWith(
                        color: ds.colors.textSecondary,
                      ),
                    ),
                  if (_failed)
                    DsAlert(
                      tone: DsTone.danger,
                      message:
                          'Não foi possível carregar mais $many. Verifique a '
                          'conexão e tente de novo.',
                      announce: true,
                    ),
                  DsButton(
                    label: 'Carregar mais $many',
                    fullWidth: true,
                    loading: _loadingMore,
                    loadingLabel: 'Carregando mais $many',
                    onPressed: _loadMore,
                  ),
                ]),
              const SliverToBoxAdapter(child: SizedBox(height: DsSpace.s6)),
            ],
          );
        },
      ),
    );
  }
}

/// "21 a 40 de 134", no começo da página nova. Recebe o foco: o botão que a
/// pessoa tocou desceu ou sumiu.
class _PageLine extends StatefulWidget {
  const _PageLine(this.text, {super.key});

  final String text;

  @override
  State<_PageLine> createState() => _PageLineState();
}

class _PageLineState extends State<_PageLine> {
  final _focus = FocusNode(skipTraversal: true);
  bool _visible = false;

  void focus() {
    _focus.requestFocus();
    context.findRenderObject()?.sendSemanticsEvent(const FocusSemanticEvent());
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ds = DsTheme.of(context);
    return Semantics(
      container: true,
      label: widget.text,
      child: ExcludeSemantics(
        child: FocusableActionDetector(
          focusNode: _focus,
          onShowFocusHighlight: (v) => setState(() => _visible = v),
          child: DsFocusRing(
            visible: _visible,
            radius: ds.brand.radiusControl,
            child: Padding(
              padding: const EdgeInsets.only(
                top: DsSpace.s6,
                bottom: DsSpace.s2,
              ),
              child: Text(
                widget.text,
                style: ds.text.sm.medium.tabular.copyWith(
                  color: ds.colors.textSecondary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
