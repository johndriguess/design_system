import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/ds_theme.dart';
import '../tokens/ds_colors.dart';
import '../tokens/ds_metrics.dart';
import '../tokens/ds_typography.dart';
import 'button.dart';
import 'card.dart';

/// Uma série, com cor fixa. A cor segue a série, nunca a posição: um filtro
/// não pode trocar a cor das outras.
@immutable
class DsChartSeries {
  const DsChartSeries(this.label, {this.slot = 1})
    : assert(slot >= 1 && slot <= 8, 'Até 8 séries. Agrupe em "Outros".');

  final String label;

  /// 1 a 8: `chart1` a `chart8`.
  final int slot;

  Color color(DsColors colors) => colors.tokens['chart-$slot']!;
}

/// Uma categoria ou período, com um valor por série.
@immutable
class DsChartRow {
  const DsChartRow(this.label, this.values);

  final String label;
  final List<double> values;
}

/// Gráfico com título, conclusão e números em texto. Spec:
/// `docs/components/chart.md`.
///
/// Sem [child], desenha barras horizontais com o valor em cada uma. Linha e
/// área vêm de uma biblioteca do app, em [child].
class DsChart extends StatefulWidget {
  const DsChart({
    super.key,
    required this.title,
    required this.description,
    this.level = 2,
    required this.series,
    required this.rows,
    required this.format,
    this.sort = true,
    this.child,
  });

  final String title;

  /// O que o gráfico mostra **e a conclusão**: "O Pix responde por 58% das
  /// vendas de novembro".
  final String description;
  final int level;
  final List<DsChartSeries> series;
  final List<DsChartRow> rows;
  final String Function(double value) format;

  /// Do maior para o menor, só com uma série. `false` para meses e outras
  /// ordens naturais.
  final bool sort;

  /// Desenho do app, com os mesmos dados. Sai da leitura: no lugar dele entram
  /// a legenda e "Ver dados".
  final Widget? child;

  @override
  State<DsChart> createState() => _DsChartState();
}

class _DsChartState extends State<DsChart> {
  bool _showData = false;

  @override
  Widget build(BuildContext context) {
    final w = widget;
    assert(w.series.isNotEmpty && w.series.length <= 8, 'De 1 a 8 séries.');
    assert(
      w.series.map((s) => s.slot).toSet().length == w.series.length,
      'Cada série tem um slot próprio.',
    );
    assert(
      w.rows.every((r) => r.values.length == w.series.length),
      'Um valor por série em cada linha.',
    );
    assert(
      w.child != null || w.rows.every((r) => r.values.every((v) => v >= 0)),
      'Barra não mostra valor negativo.',
    );
    final rows = w.sort && w.child == null && w.series.length == 1
        ? ([...w.rows]..sort((a, b) => b.values[0].compareTo(a.values[0])))
        : w.rows;

    return DsCard(
      title: w.title,
      description: w.description,
      level: w.level,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: DsSpace.s3,
        children: [
          if (w.child != null) ...[
            if (w.series.length > 1) _Legend(w.series),
            Semantics(
              container: true,
              image: true,
              label: 'Gráfico: ${w.title}',
              child: ExcludeSemantics(child: w.child),
            ),
            DsButton(
              label: _showData ? 'Ocultar dados' : 'Ver dados',
              semanticContext: 'de ${w.title}',
              size: DsButtonSize.sm,
              onPressed: () => setState(() => _showData = !_showData),
            ),
          ],
          if (w.child == null || _showData)
            _Rows(
              rows: rows,
              series: w.series,
              format: w.format,
              bars: w.child == null,
            ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend(this.series);

  final List<DsChartSeries> series;

  @override
  Widget build(BuildContext context) {
    final ds = DsTheme.of(context);
    return Wrap(
      spacing: DsSpace.s4,
      runSpacing: DsSpace.s2,
      children: [
        for (final s in series)
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: DsSpace.s2,
            children: [
              Container(
                width: DsSpace.s3,
                height: DsSpace.s3,
                decoration: BoxDecoration(
                  color: s.color(ds.colors),
                  borderRadius: ds.radiusIndicator,
                ),
              ),
              Flexible(
                child: Text(
                  s.label,
                  style: ds.text.sm.copyWith(color: ds.colors.textSecondary),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

/// Os números em texto, com ou sem barra. Linhas em vez de tabela: a 200%, em
/// 320 de largura, colunas não caberiam.
class _Rows extends StatelessWidget {
  const _Rows({
    required this.rows,
    required this.series,
    required this.format,
    required this.bars,
  });

  final List<DsChartRow> rows;
  final List<DsChartSeries> series;
  final String Function(double value) format;
  final bool bars;

  @override
  Widget build(BuildContext context) {
    final ds = DsTheme.of(context);
    final c = ds.colors;
    final single = series.length == 1;
    final max = rows.expand((r) => r.values).fold(0.0, math.max);

    Widget value(String label, double v, DsChartSeries s) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: DsSpace.s1,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: DsSpace.s4,
          children: [
            Text(label, style: ds.text.sm.copyWith(color: c.textPrimary)),
            Text(
              format(v),
              style: ds.text.sm.medium.tabular.copyWith(color: c.textPrimary),
            ),
          ],
        ),
        if (bars)
          SizedBox(
            height: DsSpace.s4,
            child: FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: max == 0 ? 0 : v / max,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: s.color(c),
                  borderRadius: BorderRadiusDirectional.horizontal(
                    end: Radius.circular(ds.brand.radiusIndicator),
                  ),
                ),
              ),
            ),
          ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: DsSpace.s3,
      children: [
        for (final r in rows)
          Semantics(
            container: true,
            label: single
                ? '${r.label}: ${format(r.values[0])}'
                : '${r.label}: ${[for (final (i, s) in series.indexed) '${s.label} ${format(r.values[i])}'].join('; ')}',
            child: ExcludeSemantics(
              child: single
                  ? value(r.label, r.values[0], series[0])
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: DsSpace.s1,
                      children: [
                        Text(
                          r.label,
                          style: ds.text.sm.semibold.copyWith(
                            color: c.textPrimary,
                          ),
                        ),
                        for (final (i, s) in series.indexed)
                          value(s.label, r.values[i], s),
                      ],
                    ),
            ),
          ),
      ],
    );
  }
}
