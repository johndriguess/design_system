import 'dart:async';

import 'package:design_system/design_system.dart';
import 'package:design_system/src/components/calendar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'brand_b.dart';
import 'helpers.dart';

const _unit = (one: 'fatura', many: 'faturas');

/// Lista paginada como um app faria.
class _Invoices extends StatefulWidget {
  const _Invoices({
    this.total = 50,
    this.knowsTotal = true,
    this.failures = 0,
    this.all = false,
  });

  final int total;
  final bool knowsTotal;
  final int failures;
  final bool all;

  @override
  State<_Invoices> createState() => _InvoicesState();
}

class _InvoicesState extends State<_Invoices> {
  static int built = 0;
  late int _count = widget.all ? widget.total : 20;
  late int _failures = widget.failures;
  String _query = '';

  Future<void> _more() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (_failures-- > 0) throw TimeoutException('sem rede');
    setState(() => _count = (_count + 20).clamp(0, widget.total));
  }

  @override
  Widget build(BuildContext context) {
    final items = [
      for (var i = 1; i <= _count; i++)
        if (dsMatches('Fatura $i', _query)) i,
    ];
    final whole = _query.isNotEmpty || _count == widget.total;
    return DsListScreen(
      title: 'Faturas',
      header: [
        DsSearchField(
          label: 'Buscar fatura',
          onSearch: (q) => setState(() => _query = q),
        ),
      ],
      unit: _unit,
      itemCount: items.length,
      total: !widget.knowsTotal
          ? null
          : _query.isEmpty
          ? widget.total
          : items.length,
      onLoadMore: whole ? null : _more,
      itemBuilder: (context, i) {
        built++;
        return DsListItem(
          title: 'Fatura ${items[i]}',
          description: 'Padaria Dois Irmãos',
          value: r'R$ 1.250,00',
          badge: const DsBadge('Vencida', tone: DsTone.danger),
          onPressed: () {},
          actions: [DsItemAction(label: 'Excluir fatura', onPressed: () {})],
        );
      },
      empty: const DsEmptyState(
        title: 'Nenhuma fatura encontrada',
        description: 'Busque por outro número.',
      ),
    );
  }
}

Widget screen(
  Widget home, {
  DsBrand brand = const DsBrand(),
  ThemeMode mode = ThemeMode.light,
}) {
  final themes = DsThemes(brand);
  return MaterialApp(
    theme: themes.light,
    darkTheme: themes.dark,
    themeMode: mode,
    home: home,
  );
}

List<String> live(WidgetTester t) => [
  for (final n in find.semantics.byFlag(SemanticsFlag.isLiveRegion).evaluate())
    if (n.label.isNotEmpty) n.label,
];

final _vendas = DsChart(
  title: 'Vendas por forma de pagamento',
  description: 'O Pix responde por 58% das vendas de novembro.',
  series: const [DsChartSeries('Vendas')],
  rows: const [
    DsChartRow('Cartão', [30200]),
    DsChartRow('Pix', [58200]),
    DsChartRow('Boleto', [0]),
  ],
  format: (v) => 'R\$ ${v.toStringAsFixed(0)}',
);

DsFile _file(String name, {int bytes = 2048}) =>
    DsFile(name: name, bytes: bytes);

/// Campo de arquivo com a lista guardada pelo app.
class _Upload extends StatefulWidget {
  const _Upload({
    super.key,
    required this.pick,
    this.maxFiles = 1,
    this.required = 'Envie o contrato social',
  });

  final Future<List<DsFile>> Function() pick;
  final int maxFiles;
  final String? required;

  @override
  State<_Upload> createState() => _UploadState();
}

class _UploadState extends State<_Upload> {
  final form = GlobalKey<DsFormState>();
  List<DsFile> files = [];
  final retried = <String>[];

  void rebuild() => setState(() {});

  void replace(DsFile now) =>
      setState(() => files = [for (final f in files) f.id == now.id ? now : f]);

  @override
  Widget build(BuildContext context) => DsForm(
    key: form,
    children: [
      DsFileField(
        label: 'Contrato social',
        name: 'contrato',
        help: 'PDF ou JPG, até 10 MB',
        requiredMessage: widget.required,
        extensions: const ['pdf', 'jpg'],
        maxBytes: 10 * 1024 * 1024,
        maxFiles: widget.maxFiles,
        files: files,
        sources: [
          DsFileSource(
            label: 'Selecionar arquivo',
            icon: Icons.upload_file,
            onPick: widget.pick,
          ),
        ],
        onAdd: (f) => setState(() => files = [...files, ...f]),
        onRemove: (f) => setState(
          () => files = [...files]..removeWhere((x) => x.id == f.id),
        ),
        onRetry: (f) => retried.add(f.name),
      ),
    ],
  );
}

void main() {
  group('diretrizes', () {
    for (final (name, brand) in [('padrão', const DsBrand()), ('B', brandB)]) {
      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        for (final scale in [1.0, 2.0]) {
          final variant = 'marca $name, ${mode.name}, ${scale}x';
          testWidgets('lista: $variant', (t) async {
            setScreen(t, size: const Size(320, 1600), textScale: scale);
            final handle = t.ensureSemantics();
            await t.pumpWidget(
              screen(const _Invoices(), brand: brand, mode: mode),
            );
            await expectGuidelines(t);
            handle.dispose();
          });

          testWidgets('campos, progresso e gráfico: $variant', (t) async {
            setScreen(t, size: const Size(320, 4500), textScale: scale);
            final handle = t.ensureSemantics();
            final state = GlobalKey<_UploadState>();
            await t.pumpWidget(
              app(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: [
                    DsDateField(label: 'Vencimento', calendar: true),
                    _Upload(
                      key: state,
                      maxFiles: 5,
                      pick: () async => [
                        _file('contrato-social-da-empresa.pdf'),
                        _file('planilha.docx'),
                      ],
                    ),
                    const DsProgressBar(
                      label: 'Importando clientes',
                      value: 48,
                      max: 120,
                      valueText: '48 de 120',
                    ),
                    _vendas,
                    DsChart(
                      title: 'Vendas por mês',
                      description: 'Novembro foi o melhor mês.',
                      series: const [
                        DsChartSeries('Pix'),
                        DsChartSeries('Boleto', slot: 2),
                      ],
                      rows: const [
                        DsChartRow('Outubro', [10, 20]),
                        DsChartRow('Novembro', [30, 25]),
                      ],
                      format: (v) => '$v',
                      child: const SizedBox(height: 100),
                    ),
                  ],
                ),
                brand: brand,
                mode: mode,
              ),
            );
            await t.tap(find.text('Selecionar arquivo'));
            await t.pumpAndSettle();
            state.currentState!.replace(
              state.currentState!.files.first.copyWith(
                status: DsFileStatus.uploading,
                progress: 0.4,
              ),
            );
            await t.tap(find.text('Ver dados'));
            await t.pumpAndSettle();
            await expectGuidelines(t);
            handle.dispose();
          });

          testWidgets('calendário: $variant', (t) async {
            setScreen(t, textScale: scale);
            final handle = t.ensureSemantics();
            await t.pumpWidget(
              app(
                DsDateField(
                  label: 'Vencimento',
                  calendar: true,
                  initialValue: DateTime(2026, 12, 23),
                  firstDate: DateTime(2026, 12, 10),
                ),
                brand: brand,
                mode: mode,
              ),
            );
            await t.tap(find.bySemanticsLabel(RegExp('^Abrir calendário')));
            await t.pumpAndSettle();
            // A 320 cada dia tem 45,7 de largura: passa dos 44 do iOS e da
            // WCAG. Os 48 valem a partir de 336.
            await expectLater(t, meetsGuideline(iOSTapTargetGuideline));
            await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
            await expectLater(t, meetsGuideline(textContrastGuideline));
            expect(t.takeException(), isNull);
            t.view.physicalSize = const Size(336, 640);
            await t.pumpAndSettle();
            await expectGuidelines(t);
            handle.dispose();
          });
        }
      }
    }

    testWidgets('deitada, 200%, com teclado: data, calendário e busca', (
      t,
    ) async {
      setScreen(t, size: const Size(640, 320), textScale: 2);
      await t.pumpWidget(
        app(
          Column(
            children: [
              DsDateField(label: 'Vencimento', calendar: true),
              DsSelect(
                label: 'Cidade',
                searchable: true,
                options: const [DsOption(1, 'São Paulo')],
              ),
            ],
          ),
        ),
      );
      await t.tap(find.byIcon(Icons.calendar_month_outlined));
      await t.pumpAndSettle();
      await t.ensureVisible(find.text('28'));
      await t.pumpAndSettle();
      expect(find.text('28').hitTestable(), findsOne);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await t.ensureVisible(find.text('Selecione'));
      await t.tap(find.text('Selecione'));
      t.view.viewInsets = const FakeViewPadding(bottom: 160);
      await t.pumpAndSettle();
      await t.scrollUntilVisible(
        find.text('São Paulo'),
        60,
        scrollable: find
            .descendant(
              of: find.byType(CustomScrollView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(t.takeException(), isNull);
    });
  });

  group('DsListScreen', () {
    testWidgets('1000 itens: monta só os que aparecem', (t) async {
      setScreen(t);
      _InvoicesState.built = 0;
      await t.pumpWidget(screen(const _Invoices(total: 1000, all: true)));
      expect(find.text('1000 faturas'), findsOne);
      expect(_InvoicesState.built, lessThan(40));
    });

    testWidgets('carregar mais leva o foco ao começo da página nova', (
      t,
    ) async {
      setScreen(t);
      final handle = t.ensureSemantics();
      final events = recordAccessibilityEvents(t);
      await t.pumpWidget(screen(const _Invoices()));
      final list = find.byType(Scrollable).first;
      final more = find.text('Carregar mais faturas');

      for (final (line, last) in [
        ('21 a 40 de 50', false),
        ('41 a 50 de 50', true),
      ]) {
        await t.scrollUntilVisible(more, 400, scrollable: list);
        await t.pumpAndSettle();
        events.clear();
        await t.tap(more);
        await t.pump(const Duration(milliseconds: 100));
        expect(
          find.bySemanticsLabel(RegExp('Carregando mais faturas')),
          findsOne,
        );
        await t.pump(const Duration(milliseconds: 500));
        await t.pumpAndSettle();
        final node = t.getSemantics(find.bySemanticsLabel(line));
        final focus = events.where((e) => e['type'] == 'focus').single;
        expect(focus['nodeId'], node.id);
        expect(live(t), isEmpty, reason: 'a contagem não fala junto');
        if (last) expect(more, findsNothing);
      }
      handle.dispose();
    });

    testWidgets('sem total: "Mostrando 20 faturas" e "21 a 40"', (t) async {
      setScreen(t, size: const Size(320, 6000));
      final handle = t.ensureSemantics();
      await t.pumpWidget(screen(const _Invoices(knowsTotal: false)));
      expect(find.text('Mostrando 20 faturas'), findsOne);
      await t.tap(find.text('Carregar mais faturas'));
      // Quadro a quadro: a contagem nova não pode falar por cima do foco.
      for (var i = 0; i < 12; i++) {
        await t.pump(const Duration(milliseconds: 100));
        expect(
          live(t).where((l) => l.startsWith('Mostrando')),
          isEmpty,
          reason: '${i * 100} ms',
        );
      }
      await t.pumpAndSettle();
      expect(find.text('21 a 40'), findsOne);
      expect(find.text('Mostrando 40 faturas'), findsOne);
      handle.dispose();
    });

    testWidgets('falha ao carregar mais avisa ao lado e deixa repetir', (
      t,
    ) async {
      setScreen(t, size: const Size(320, 6000));
      final handle = t.ensureSemantics();
      await t.pumpWidget(screen(const _Invoices(failures: 1)));
      final more = find.text('Carregar mais faturas');
      await t.tap(more);
      await t.pump(const Duration(milliseconds: 600));
      await t.pump();
      expect(live(t).single, startsWith('Erro: Não foi possível carregar'));
      await t.pumpAndSettle();
      await t.tap(more);
      await t.pump(const Duration(milliseconds: 600));
      await t.pumpAndSettle();
      expect(find.text('21 a 40 de 50'), findsOne);
      expect(find.textContaining('Não foi possível'), findsNothing);
      handle.dispose();
    });

    testWidgets('busca: conta uma vez, ao parar de digitar; vazio e limpar', (
      t,
    ) async {
      setScreen(t);
      final handle = t.ensureSemantics();
      await t.pumpWidget(screen(const _Invoices()));
      expect(live(t), isEmpty);
      for (final q in ['f', 'fatura', 'fatura 2']) {
        await t.enterText(find.byType(TextField), q);
        await t.pump(const Duration(milliseconds: 300));
        expect(live(t), isEmpty, reason: q);
      }
      await t.pump(const Duration(milliseconds: 400));
      await t.pump();
      expect(live(t), ['3 faturas']);
      await t.enterText(find.byType(TextField), 'xyz');
      await t.testTextInput.receiveAction(TextInputAction.search);
      await t.pump();
      expect(live(t), ['0 faturas']);
      expect(find.text('Nenhuma fatura encontrada'), findsOne);
      await t.tap(find.bySemanticsLabel('Limpar busca'));
      await t.pumpAndSettle();
      expect(find.text('Fatura 1'), findsOne);
      expect(find.text('50 faturas'), findsOne);
      handle.dispose();
    });

    testWidgets('carregando e erro', (t) async {
      Widget build({bool loading = false, Widget? error}) => screen(
        DsListScreen(
          title: 'Faturas',
          unit: _unit,
          itemCount: 0,
          itemBuilder: (_, _) => const SizedBox(),
          loading: loading,
          error: error,
          empty: const DsEmptyState(title: 'Nenhuma fatura', description: 'x'),
        ),
      );
      await t.pumpWidget(build(loading: true));
      expect(find.text('Nenhuma fatura'), findsNothing);
      await t.pump(const Duration(milliseconds: 350));
      expect(find.text('Carregando faturas'), findsOne);
      expect(find.byType(DsSkeleton), findsOne);
      await t.pumpWidget(
        build(
          error: const DsAlert(tone: DsTone.danger, message: 'Sem rede.'),
        ),
      );
      expect(find.text('Sem rede.'), findsOne);
      expect(find.text('Nenhuma fatura'), findsNothing);
      expect(find.textContaining('0 faturas'), findsNothing);
    });
  });

  testWidgets('DsListItem: um nó acionável e ações ao lado', (t) async {
    final handle = t.ensureSemantics();
    final log = <String>[];
    await t.pumpWidget(
      app(
        DsListItem(
          title: 'Fatura 1048',
          description: 'Padaria Dois Irmãos',
          value: r'R$ 1.250,00',
          badge: const DsBadge('Vencida', tone: DsTone.danger),
          onPressed: () => log.add('abrir'),
          actions: [
            DsItemAction(
              label: 'Excluir fatura',
              destructive: true,
              onPressed: () => log.add('excluir'),
            ),
          ],
        ),
      ),
    );
    final row = find.semantics.byLabel(
      'Fatura 1048\nR\$ 1.250,00\nPadaria Dois Irmãos\nVencida',
    );
    expect(row, isSemantics(isButton: true, hasTapAction: true));
    await t.tap(find.text('Fatura 1048'));
    await t.tap(find.bySemanticsLabel('Ações de Fatura 1048'));
    await t.pumpAndSettle();
    await t.tap(find.text('Excluir fatura'));
    await t.pumpAndSettle();
    expect(log, ['abrir', 'excluir']);
    handle.dispose();
  });

  group('DsSelect', () {
    testWidgets('com busca: "sao" acha São Paulo, ou pela descrição', (
      t,
    ) async {
      setScreen(t);
      final handle = t.ensureSemantics();
      int? chosen;
      await t.pumpWidget(
        app(
          DsSelect(
            label: 'Cidade',
            searchable: true,
            searchHelp: 'Nome ou estado',
            initialValue: 1,
            options: [
              const DsOption(1, 'São Paulo', description: 'SP'),
              const DsOption(2, 'São Luís', description: 'MA'),
              for (var i = 3; i < 500; i++) DsOption(i, 'Cidade $i'),
            ],
            onChanged: (v) => chosen = v,
          ),
        ),
      );
      await t.tap(find.text('São Paulo'));
      await t.pumpAndSettle();
      expect(find.text('499 opções'), findsOne);
      expect(find.text('Nenhuma'), findsOne);
      expect(find.text('Cidade 400'), findsNothing);
      await t.enterText(find.byType(TextField), 'SAO');
      await t.pump(DsSearchField.pause);
      await t.pumpAndSettle();
      expect(find.text('2 opções'), findsOne);
      expect(
        find.semantics.byLabel('São Paulo. SP'),
        isSemantics(isSelected: true, isButton: true),
      );
      await t.enterText(find.byType(TextField), 'ma sao');
      await t.pump(DsSearchField.pause);
      await t.pumpAndSettle();
      await t.tap(find.text('São Luís'));
      await t.pumpAndSettle();
      expect(chosen, 2);
      expect(find.text('São Luís'), findsOne);
      handle.dispose();
    });

    testWidgets('emptyLabel nulo: sem "Nenhuma"', (t) async {
      await t.pumpWidget(
        app(
          DsSelect(
            label: 'Ordenar por',
            emptyLabel: null,
            initialValue: 'v',
            options: const [DsOption('v', 'Vencimento')],
          ),
        ),
      );
      expect(find.textContaining('obrigatório'), findsNothing);
      await t.tap(find.text('Vencimento'));
      await t.pumpAndSettle();
      expect(find.text('Nenhuma'), findsNothing);
    });
  });

  group('DsDateField', () {
    test('lê os formatos aceitos e recusa datas que não existem', () {
      final natal = DateTime(2026, 12, 25);
      for (final s in [
        '25/12/2026',
        '25122026',
        '25-12-2026',
        '25.12.2026',
        '25 / 12 / 2026',
        ' 2026-12-25 ',
      ]) {
        expect(DsDate.parse(s), natal, reason: s);
      }
      expect(DsDate.format(DsDate.parse('5/2/2026')!), '05/02/2026');
      expect(DsDate.parse('29/02/2028'), DateTime(2028, 2, 29));
      for (final s in [
        '',
        '29/02/2026',
        '31/04/2026',
        '10/13/2026',
        '00/10/2026',
        '25/12/26',
        '2512',
        'amanhã',
      ]) {
        expect(DsDate.parse(s), isNull, reason: s);
      }
    });

    testWidgets('opcional com 31/02 não passa; formata ao sair', (t) async {
      final form = GlobalKey<DsFormState>();
      final values = <DateTime?>[];
      DateTime? saved;
      await t.pumpWidget(
        app(
          DsForm(
            key: form,
            children: [
              DsDateField(
                label: 'Vencimento',
                firstDate: DateTime(2026, 12, 10, 18),
                lastDate: DateTime(2027, 12, 31),
                onChanged: values.add,
                onSaved: (d) => saved = d,
              ),
            ],
          ),
        ),
      );
      final field = find.byType(TextField);
      for (final (text, message) in [
        ('31/02/2027', 'Esta data não existe. Confira o dia e o mês'),
        ('25/12', 'Informe a data no formato dd/mm/aaaa, por exemplo'),
        ('09/12/2026', 'Informe uma data a partir de 10/12/2026'),
        ('01/01/2028', 'Informe uma data até 31/12/2027'),
      ]) {
        await t.enterText(field, text);
        expect(form.currentState!.submit(), isFalse, reason: text);
        await t.pumpAndSettle();
        expect(find.textContaining(message), findsOne);
        expect(find.text(text), findsOne, reason: 'nada se perde');
      }
      await t.enterText(field, '10122026');
      expect(form.currentState!.submit(), isTrue);
      await t.pump();
      expect(find.text('10/12/2026'), findsOne);
      expect(saved, DateTime(2026, 12, 10));
      expect(values.first, isNull);
      expect(values.last, DateTime(2026, 12, 10));
    });

    testWidgets('calendário: escolhe, limpa o erro e respeita o intervalo', (
      t,
    ) async {
      setScreen(t);
      final handle = t.ensureSemantics();
      final form = GlobalKey<DsFormState>();
      DateTime? picked;
      await t.pumpWidget(
        app(
          DsForm(
            key: form,
            children: [
              DsDateField(
                label: 'Vencimento',
                requiredMessage: 'Informe a data de vencimento',
                calendar: true,
                firstDate: DateTime(2030, 1, 10),
                lastDate: DateTime(2030, 2, 20),
                onChanged: (d) => picked = d,
              ),
            ],
          ),
        ),
      );
      form.currentState!.submit();
      await t.pumpAndSettle();
      expect(find.text('Informe a data de vencimento'), findsOne);
      await t.tap(find.bySemanticsLabel('Abrir calendário de Vencimento'));
      await t.pumpAndSettle();
      expect(find.text('Janeiro de 2030'), findsOne);
      expect(live(t), isEmpty);
      Finder day(String label) => find.bySemanticsLabel(label);
      expect(
        t.getSemantics(day('quarta-feira, 9 de janeiro de 2030')),
        isSemantics(hasEnabledState: true, isEnabled: false, isButton: true),
      );
      expect(
        t.getSemantics(find.bySemanticsLabel('Mês anterior')),
        isSemantics(hasEnabledState: true, isEnabled: false, isButton: true),
      );
      final next = find.bySemanticsLabel('Próximo mês');
      final before = t.getCenter(next);
      await t.tap(next);
      await t.pump();
      expect(live(t), ['Fevereiro de 2030']);
      await t.pumpAndSettle();
      expect(t.getCenter(next), before);
      await t.tap(day('sexta-feira, 15 de fevereiro de 2030'));
      await t.pumpAndSettle();
      expect(picked, DateTime(2030, 2, 15));
      expect(find.text('15/02/2030'), findsOne);
      expect(find.text('Informe a data de vencimento'), findsNothing);
      handle.dispose();
    });

    testWidgets('initialValue que chega depois; texto pela metade fica', (
      t,
    ) async {
      DateTime? date;
      late StateSetter set;
      await t.pumpWidget(
        app(
          StatefulBuilder(
            builder: (_, setState) {
              set = setState;
              return DsDateField(
                label: 'Nascimento',
                initialValue: date,
                onChanged: (d) => setState(() => date = d),
              );
            },
          ),
        ),
      );
      set(() => date = DateTime(1990, 12, 25));
      await t.pumpAndSettle();
      expect(find.text('25/12/1990'), findsOne);
      for (final text in ['25/12/199', '25/1', '5/2/1991']) {
        await t.enterText(find.byType(TextField), text);
        await t.pumpAndSettle();
        expect(find.text(text), findsOne);
      }
      expect(date, DateTime(1991, 2, 5));
    });

    testWidgets('calendário: hoje e selecionado são ditos', (t) async {
      final handle = t.ensureSemantics();
      await t.pumpWidget(
        app(
          DsCalendar(
            today: DateTime(2026, 12, 23),
            selected: DateTime(2026, 12, 25),
            onSelected: (_) {},
          ),
        ),
      );
      expect(
        find.bySemanticsLabel('quarta-feira, 23 de dezembro de 2026, hoje'),
        findsOne,
      );
      expect(
        t.getSemantics(
          find.bySemanticsLabel('sexta-feira, 25 de dezembro de 2026'),
        ),
        isSemantics(
          isSelected: true,
          hasSelectedState: true,
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });
  });

  testWidgets('DsProgressBar: nome e valor num nó; limites', (t) async {
    final handle = t.ensureSemantics();
    Widget bar(double v, {String? text}) => app(
      DsProgressBar(
        label: 'Importando clientes',
        value: v,
        max: 120,
        valueText: text,
      ),
    );
    await t.pumpWidget(bar(48, text: '48 de 120'));
    expect(
      t.getSemantics(find.bySemanticsLabel('Importando clientes')).value,
      '48 de 120',
    );
    await t.pumpWidget(bar(119.9));
    expect(find.text('99%'), findsOne);
    await t.pumpWidget(bar(500));
    expect(find.text('100%'), findsOne);
    expect(live(t), isEmpty);
    handle.dispose();
  });

  group('DsFileField', () {
    Future<GlobalKey<_UploadState>> open(
      WidgetTester t,
      Future<List<DsFile>> Function() pick, {
      int maxFiles = 1,
      String? required = 'Envie o contrato social',
    }) async {
      setScreen(t, size: const Size(320, 2000));
      final key = GlobalKey<_UploadState>();
      await t.pumpWidget(
        app(
          _Upload(key: key, pick: pick, maxFiles: maxFiles, required: required),
        ),
      );
      return key;
    }

    Future<void> pick(WidgetTester t) async {
      await t.tap(find.text('Selecionar arquivo'));
      await t.pump();
      await t.pump();
    }

    testWidgets('recusado não conta; envio em andamento segura o formulário', (
      t,
    ) async {
      final handle = t.ensureSemantics();
      var next = _file('foto.png');
      final key = await open(t, () async => [next]);
      final form = key.currentState!.form;
      await pick(t);
      expect(find.text('Tipo não permitido. Envie PDF ou JPG'), findsOne);
      expect(live(t), [
        'foto.png recusado. Tipo não permitido. Envie PDF ou JPG',
      ]);
      expect(find.text('Tentar de novo'), findsNothing);
      expect(form.currentState!.submit(), isFalse);
      await t.pumpAndSettle();
      expect(find.text('Envie o contrato social'), findsOne);

      next = _file('grande.pdf', bytes: 11 * 1024 * 1024);
      await pick(t);
      expect(find.text('Maior que 10 MB'), findsOne);

      next = _file('Contrato.PDF', bytes: 1258291);
      await pick(t);
      await t.pumpAndSettle();
      expect(key.currentState!.files.single.name, 'Contrato.PDF');
      expect(find.text('1,2 MB · Pronto para enviar'), findsOne);
      expect(find.text('Envie o contrato social'), findsNothing);

      final file = key.currentState!.files.single;
      key.currentState!.replace(
        file.copyWith(status: DsFileStatus.uploading, progress: 0.4),
      );
      await t.pump();
      expect(find.text('40%'), findsOne);
      expect(form.currentState!.submit(), isFalse);
      await t.pumpAndSettle();
      expect(find.text('Aguarde o fim do envio dos arquivos'), findsOne);
      key.currentState!.replace(file.copyWith(status: DsFileStatus.done));
      await t.pump();
      expect(live(t), ['Contrato.PDF enviado']);
      await t.pumpAndSettle();
      expect(find.text('Aguarde o fim do envio dos arquivos'), findsNothing);
      expect(form.currentState!.submit(), isTrue);
      handle.dispose();
    });

    testWidgets('recusado não derruba o que já estava certo', (t) async {
      var next = _file('contrato.pdf');
      final key = await open(t, () async => [next]);
      await pick(t);
      next = _file('foto.png');
      await pick(t);
      expect(
        [for (final f in key.currentState!.files) f.name],
        ['contrato.pdf', 'foto.png'],
      );
      expect(key.currentState!.form.currentState!.submit(), isFalse);
      await t.pumpAndSettle();
      expect(find.text('Remova ou troque os arquivos com erro'), findsOne);
    });

    testWidgets('limite, falha no envio e foco depois de remover', (t) async {
      final handle = t.ensureSemantics();
      final events = recordAccessibilityEvents(t);
      final key = await open(
        t,
        () async => [_file('a.pdf'), _file('b.pdf'), _file('c.pdf')],
        maxFiles: 2,
      );
      await pick(t);
      expect(live(t), [
        '2 arquivos adicionados. c.pdf recusado. Limite de 2 arquivos atingido',
      ]);
      expect(find.text('Limite de 2 arquivos atingido'), findsOne);
      final b = key.currentState!.files[1];
      key.currentState!.replace(b.copyWith(status: DsFileStatus.uploading));
      await t.pump();
      key.currentState!.replace(
        b.copyWith(status: DsFileStatus.failed, error: 'Sem conexão'),
      );
      await t.pump();
      expect(live(t), ['b.pdf não foi enviado']);
      await t.tap(find.text('Tentar de novo'));
      expect(key.currentState!.retried, ['b.pdf']);

      Finder remove(String n) => find.bySemanticsLabel('Remover arquivo $n');
      Future<void> removes(String n, Finder goesTo) async {
        events.clear();
        await t.tap(remove(n));
        await t.pumpAndSettle();
        expect(
          events.where((e) => e['type'] == 'focus').single['nodeId'],
          t.getSemantics(goesTo).id,
          reason: n,
        );
        expect(t.getSemantics(goesTo), isSemantics(isFocused: true));
      }

      await removes('b.pdf', remove('c.pdf'));
      await removes('c.pdf', remove('a.pdf'));
      await removes(
        'a.pdf',
        find.bySemanticsLabel('Selecionar arquivo de Contrato social'),
      );
      handle.dispose();
    });

    testWidgets('erro do servidor e do seletor resistem a rebuild do app', (
      t,
    ) async {
      var fail = false;
      final key = await open(t, () async {
        if (fail) throw PlatformException(code: 'denied');
        return [_file('a.pdf')];
      }, maxFiles: 3);
      final state = key.currentState!;
      await pick(t);
      state.rebuild();
      state.form.currentState!.showErrors({'contrato': 'Arquivo ilegível'});
      await t.pumpAndSettle();
      state.rebuild();
      await t.pumpAndSettle();
      expect(find.text('Arquivo ilegível'), findsOne);

      final a = state.files.single;
      state.replace(a.copyWith(status: DsFileStatus.uploading));
      await t.pumpAndSettle();
      expect(find.text('Arquivo ilegível'), findsNothing);

      fail = true;
      await pick(t);
      await t.pumpAndSettle();
      state.replace(a.copyWith(status: DsFileStatus.uploading, progress: 0.5));
      await t.pumpAndSettle();
      expect(find.text('50%'), findsOne);
      expect(find.textContaining('Não foi possível abrir'), findsOne);
    });

    testWidgets('recusa e falha repetidas são ditas de novo', (t) async {
      final handle = t.ensureSemantics();
      var name = 'foto.png';
      final key = await open(t, () async {
        await Future<void>.delayed(const Duration(milliseconds: 300));
        return [_file(name)];
      }, maxFiles: 3);
      for (var i = 0; i < 2; i++) {
        await t.tap(find.text('Selecionar arquivo'));
        await t.pump(const Duration(milliseconds: 100));
        expect(live(t), isEmpty);
        await t.pump(const Duration(milliseconds: 300));
        await t.pump();
        expect(live(t).single, startsWith('foto.png recusado'));
        await t.pump(const Duration(seconds: 2));
      }
      name = 'b.pdf';
      await t.tap(find.text('Selecionar arquivo'));
      await t.pump(const Duration(milliseconds: 400));
      await t.pump(const Duration(seconds: 2));
      final b = key.currentState!.files.last;
      for (var i = 0; i < 2; i++) {
        key.currentState!.replace(b.copyWith(status: DsFileStatus.uploading));
        await t.pump();
        key.currentState!.replace(b.copyWith(status: DsFileStatus.failed));
        await t.pump();
        expect(live(t), ['b.pdf não foi enviado'], reason: 'vez ${i + 1}');
        await t.pump(const Duration(seconds: 2));
      }
      handle.dispose();
    });

    testWidgets('desistir não muda nada; seletor que falha vira erro', (
      t,
    ) async {
      var fail = false;
      final key = await open(
        t,
        () async => fail
            ? throw PlatformException(code: 'camera_access_denied')
            : <DsFile>[],
      );
      await pick(t);
      expect(key.currentState!.files, isEmpty);
      fail = true;
      await pick(t);
      await t.pumpAndSettle();
      expect(find.textContaining('Não foi possível abrir'), findsOne);
      expect(t.takeException(), isNull);
    });
  });

  group('DsChart', () {
    testWidgets('barras ordenadas, com o valor lido junto', (t) async {
      final handle = t.ensureSemantics();
      await t.pumpWidget(app(_vendas));
      expect(find.semantics.byLabel(r'Pix: R$ 58200'), findsOne);
      expect(
        t.getTopLeft(find.text('Pix')).dy,
        lessThan(t.getTopLeft(find.text('Cartão')).dy),
      );
      expect(find.text('Ver dados'), findsNothing);
      handle.dispose();
    });

    testWidgets('tudo zero e série única em ordem natural', (t) async {
      await t.pumpWidget(
        app(
          DsChart(
            title: 'Vendas por mês',
            description: 'Ainda não há vendas.',
            series: const [DsChartSeries('Vendas')],
            sort: false,
            rows: const [
              DsChartRow('Outubro', [0]),
              DsChartRow('Novembro', [0]),
            ],
            format: (v) => '$v',
          ),
        ),
      );
      expect(t.takeException(), isNull);
      expect(
        t.getTopLeft(find.text('Outubro')).dy,
        lessThan(t.getTopLeft(find.text('Novembro')).dy),
      );
    });

    testWidgets('desenho do app: sai da leitura e tem "Ver dados"', (t) async {
      final handle = t.ensureSemantics();
      await t.pumpWidget(
        app(
          DsChart(
            title: 'Vendas por mês',
            description: 'Novembro foi o melhor mês.',
            series: const [
              DsChartSeries('Pix'),
              DsChartSeries('Boleto', slot: 2),
            ],
            rows: const [
              DsChartRow('Novembro', [30, 25]),
            ],
            format: (v) => v.toStringAsFixed(0),
            child: const Text('eixo'),
          ),
        ),
      );
      expect(find.semantics.byLabel('eixo'), findsNothing);
      expect(find.semantics.byLabel('Gráfico: Vendas por mês'), findsOne);
      expect(find.text('Boleto'), findsOne);
      await t.tap(find.text('Ver dados'));
      await t.pump();
      expect(find.semantics.byLabel('Novembro: Pix 30; Boleto 25'), findsOne);
      expect(find.text('Ocultar dados'), findsOne);
      handle.dispose();
    });
  });
}
