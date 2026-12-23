import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/ds_theme.dart';
import '../tokens/ds_metrics.dart';

/// Texto visível que muda sem receber foco e é dito pelo leitor de tela
/// (NBR 17060, 5.1.1.20): "12 faturas encontradas". Spec:
/// `docs/components/loading.md`.
///
/// Deixe **sempre montado** e troque o [text]; `null` não ocupa espaço.
class DsLiveText extends StatelessWidget {
  const DsLiveText(this.text, {super.key}) : _spinning = false;

  const DsLiveText._spinning(this.text) : _spinning = true;

  final String? text;
  final bool _spinning;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    label: text,
    child: text == null
        ? null
        : ExcludeSemantics(
            child: _spinning
                ? DsSpinner(label: text!)
                : Text(
                    text!,
                    style: DsTheme.of(context).text.base.copyWith(
                      color: DsTheme.of(context).colors.textSecondary,
                    ),
                  ),
          ),
  );
}

/// Espera sem progresso conhecido, sempre com texto: "Gerando PDF".
class DsSpinner extends StatelessWidget {
  const DsSpinner({super.key, required this.label});

  /// Gerúndio + objeto.
  final String label;

  @override
  Widget build(BuildContext context) {
    final ds = DsTheme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: DsSpace.s2,
      children: [
        ExcludeSemantics(
          child: SizedBox.square(
            dimension: MediaQuery.textScalerOf(context).scale(DsSize.iconMd),
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: ds.colors.textSecondary,
            ),
          ),
        ),
        Flexible(
          child: Text(
            label,
            style: ds.text.base.copyWith(color: ds.colors.textSecondary),
          ),
        ),
      ],
    );
  }
}

/// Blocos parados no lugar do conteúdo que vai chegar. Fora da leitura.
class DsSkeleton extends StatelessWidget {
  const DsSkeleton({super.key, this.blocks = 3, this.blockHeight = 72});

  final int blocks;

  /// Altura do item real a 100%; cresce com o texto do aparelho.
  final double blockHeight;

  @override
  Widget build(BuildContext context) {
    final ds = DsTheme.of(context);
    final height = MediaQuery.textScalerOf(context).scale(blockHeight);
    return ExcludeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: DsSpace.s3,
        children: [
          for (var i = 0; i < blocks; i++)
            Container(
              height: height,
              decoration: BoxDecoration(
                color: ds.colors.bgMuted,
                borderRadius: ds.radiusContainer,
              ),
            ),
        ],
      ),
    );
  }
}

/// Conteúdo que vem de fora do aparelho.
///
/// Uma linha de status sempre montada passa de [loadingLabel] para [summary], e
/// o leitor diz as duas. Antes de 300 ms nada aparece, para não piscar.
class DsLoadable extends StatefulWidget {
  const DsLoadable({
    super.key,
    required this.loading,
    required this.loadingLabel,
    required this.summary,
    this.placeholder = const DsSkeleton(),
    required this.child,
  });

  final bool loading;

  /// "Carregando faturas".
  final String loadingLabel;

  /// O que chegou: "3 faturas". `null` enquanto não houver ou se falhou.
  final String? summary;

  /// Mostrado na primeira carga.
  final Widget placeholder;

  /// `null` até a primeira carga terminar. Ao recarregar, mantenha o conteúdo
  /// anterior aqui.
  final Widget? child;

  @override
  State<DsLoadable> createState() => _DsLoadableState();
}

class _DsLoadableState extends State<DsLoadable> {
  Timer? _timer;
  bool _show = false;

  @override
  void initState() {
    super.initState();
    _update();
  }

  @override
  void didUpdateWidget(DsLoadable old) {
    super.didUpdateWidget(old);
    if (old.loading != widget.loading) _update();
  }

  void _update() {
    _timer?.cancel();
    _show = false;
    if (widget.loading) {
      _timer = Timer(
        const Duration(milliseconds: 300),
        () => setState(() => _show = true),
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: DsSpace.s3,
    children: [
      _show
          ? DsLiveText._spinning(widget.loadingLabel)
          : DsLiveText(widget.summary),
      if (widget.child != null)
        widget.child!
      else if (_show)
        widget.placeholder,
    ],
  );
}
