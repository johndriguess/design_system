import 'dart:async';

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import 'invoices.dart' show money;

const _months = [
  DsChartRow('Setembro', [31200, 12800]),
  DsChartRow('Outubro', [40500, 11900]),
  DsChartRow('Novembro', [58200, 9600]),
];

class DataPage extends StatefulWidget {
  const DataPage({super.key});

  @override
  State<DataPage> createState() => _DataPageState();
}

class _DataPageState extends State<DataPage> {
  Timer? _timer;
  int _done = 48;
  bool _imported = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _import() {
    _timer?.cancel();
    setState(() {
      _done = 0;
      _imported = false;
    });
    _timer = Timer.periodic(const Duration(milliseconds: 400), (timer) {
      setState(() => _done += 24);
      if (_done < 120) return;
      timer.cancel();
      setState(() => _imported = true);
    });
  }

  @override
  Widget build(BuildContext context) => DsScreen(
    title: 'Dados',
    children: [
      DsSection(
        title: 'Gráficos',
        children: [
          DsChart(
            title: 'Vendas por forma de pagamento',
            description:
                'Novembro de 2026. O Pix responde por 58% do valor vendido.',
            level: 3,
            series: const [DsChartSeries('Vendas')],
            rows: const [
              DsChartRow('Cartão de crédito', [32600]),
              DsChartRow('Pix', [58200]),
              DsChartRow('Boleto', [9600]),
            ],
            format: money,
          ),
          DsChart(
            title: 'Pix e boleto por mês',
            description:
                'O Pix quase dobrou em três meses, e o boleto caiu 25%.',
            level: 3,
            series: const [
              DsChartSeries('Pix'),
              DsChartSeries('Boleto', slot: 2),
            ],
            rows: _months,
            format: money,
          ),
          DsChart(
            title: 'Evolução das vendas',
            description:
                'De setembro a novembro, o Pix subiu e o boleto recuou.',
            level: 3,
            series: const [
              DsChartSeries('Pix'),
              DsChartSeries('Boleto', slot: 2),
            ],
            rows: _months,
            format: money,
            // No app, um gráfico de linha da biblioteca escolhida.
            child: SizedBox(
              height: 160,
              child: CustomPaint(painter: _Lines(DsTheme.of(context).colors)),
            ),
          ),
        ],
      ),
      DsSection(
        title: 'Progresso',
        children: [
          if (_imported)
            const DsAlert(
              tone: DsTone.success,
              message: 'Importação concluída: 120 clientes.',
              announce: true,
            )
          else
            DsProgressBar(
              label: 'Importando clientes',
              value: _done.toDouble(),
              max: 120,
              valueText: '$_done de 120',
            ),
          DsButton(label: 'Importar de novo', onPressed: _import),
        ],
      ),
    ],
  );
}

class _Lines extends CustomPainter {
  const _Lines(this.colors);

  final DsColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawLine(
      Offset(0, size.height),
      Offset(size.width, size.height),
      Paint()..color = colors.borderControl,
    );
    for (final (s, color) in [colors.chart1, colors.chart2].indexed) {
      final path = Path();
      for (final (i, row) in _months.indexed) {
        final p = Offset(
          size.width * i / (_months.length - 1),
          size.height * (1 - row.values[s] / 60000),
        );
        i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = 2,
      );
    }
  }

  @override
  bool shouldRepaint(_Lines old) => old.colors != colors;
}
