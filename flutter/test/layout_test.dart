import 'dart:io';

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'brand_b.dart';
import 'helpers.dart';

Widget host(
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

const _names = ['Início', 'Faturas', 'Clientes', 'Vendas', 'Ajustes'];

Widget shell({
  int count = 3,
  int selected = 0,
  ValueChanged<int>? onSelected,
  required Widget child,
}) => DsNavigationShell(
  destinations: [
    for (final n in _names.take(count))
      DsDestination(label: n, icon: Icons.circle_outlined),
  ],
  selectedIndex: selected,
  onSelected: onSelected ?? (_) {},
  child: child,
);

Future<void> _loadRoboto() async {
  final dir = Directory(
    '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts',
  );
  final loader = FontLoader('Roboto');
  for (final f in dir.listSync().whereType<File>()) {
    final name = f.uri.pathSegments.last.toLowerCase();
    if (name == 'roboto-regular.ttf' || name == 'roboto-bold.ttf') {
      loader.addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())));
    }
  }
  await loader.load();
}

/// Moldura que troca de destino sozinha.
class StatefulShell extends StatefulWidget {
  const StatefulShell({super.key, required this.pages});

  final List<Widget> pages;

  @override
  State<StatefulShell> createState() => _StatefulShellState();
}

class _StatefulShellState extends State<StatefulShell> {
  int _i = 0;

  @override
  Widget build(BuildContext context) => shell(
    selected: _i,
    onSelected: (i) => setState(() => _i = i),
    child: IndexedStack(index: _i, children: widget.pages),
  );
}

/// Escopos de rota na árvore de leitura, na ordem dos motores: (id, nome).
List<(int, String)> routeScopes(WidgetTester t) {
  final out = <(int, String)>[];
  void visit(SemanticsNode n) {
    final d = n.getSemanticsData();
    if (d.flagsCollection.scopesRoute) out.add((n.id, d.label));
    n.visitChildren((c) {
      visit(c);
      return true;
    });
  }

  visit(t.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!);
  return out;
}

void push(WidgetTester t, Widget page, {bool closes = false}) => t
    .state<NavigatorState>(find.byType(Navigator).first)
    .push(
      MaterialPageRoute<void>(builder: (_) => page, fullscreenDialog: closes),
    );

Widget tall(String title, {String? field}) => DsScreen(
  title: title,
  children: [
    const SizedBox(height: 1500),
    if (field != null)
      DsTextField(label: field, type: DsTextFieldType.text)
    else
      const Text('Fim'),
  ],
);

SemanticsData data(WidgetTester t, Finder f) =>
    t.getSemantics(f).getSemanticsData();

void main() {
  group('diretrizes', () {
    for (final (name, brand) in [('padrão', const DsBrand()), ('B', brandB)]) {
      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        for (final scale in [1.0, 2.0]) {
          testWidgets('marca $name, ${mode.name}, ${scale}x', (t) async {
            setScreen(t, size: const Size(320, 3000), textScale: scale);
            final handle = t.ensureSemantics();
            await t.pumpWidget(
              host(
                shell(
                  count: 5,
                  selected: 1,
                  child: DsScreen(
                    title: 'Faturas',
                    description: 'Emitidas em dezembro',
                    step: (current: 2, total: 4),
                    actions: [
                      DsIconButton(
                        icon: Icons.search,
                        label: 'Buscar',
                        onPressed: () {},
                      ),
                      DsIconButton(
                        icon: Icons.add,
                        label: 'Criar fatura',
                        onPressed: () {},
                      ),
                    ],
                    onBack: () {},
                    children: [
                      DsSection(
                        title: 'Em aberto',
                        description: 'Vencem neste mês',
                        children: [
                          DsCard(
                            title: 'Fatura 1048',
                            level: 3,
                            description: 'Padaria Dois Irmãos',
                            actions: [
                              DsButton(
                                label: 'Reenviar cobrança',
                                onPressed: () {},
                              ),
                            ],
                          ),
                          DsCard.tappable(
                            title: 'Fatura 1047',
                            description: 'Mercado São Jorge',
                            onPressed: () {},
                          ),
                        ],
                      ),
                      const DsTabs(
                        tabs: [
                          DsTab(label: 'Dados gerais', child: Text('A')),
                          DsTab(label: 'Endereços', child: Text('B')),
                          DsTab(label: 'Histórico', child: Text('C')),
                        ],
                      ),
                    ],
                  ),
                ),
                brand: brand,
                mode: mode,
              ),
            );
            await expectGuidelines(t);
            handle.dispose();
          });
        }
      }
    }
  });

  group('DsScreen', () {
    testWidgets('dá nome à tela, com a etapa, e tem um título nível 1', (
      t,
    ) async {
      final handle = t.ensureSemantics();
      await t.pumpWidget(
        host(
          const DsScreen(
            title: 'Cliente',
            step: (current: 2, total: 4),
            children: [],
          ),
        ),
      );
      expect(routeScopes(t).last.$2, 'Cliente, Etapa 2 de 4');
      expect(find.text('Etapa 2 de 4'), findsOne);
      expect(data(t, find.text('Cliente')).headingLevel, 1);
      handle.dispose();
    });

    testWidgets('o nome continua na árvore com a tela rolada, e na volta', (
      t,
    ) async {
      setScreen(t);
      final handle = t.ensureSemantics();
      await t.pumpWidget(host(tall('Faturas')));
      await t.drag(find.byType(Scrollable), const Offset(0, -3000));
      await t.pumpAndSettle();
      push(t, const DsScreen(title: 'Fatura 1048', children: []));
      await t.pumpAndSettle();
      expect(routeScopes(t).last.$2, 'Fatura 1048');
      await t.tap(find.bySemanticsLabel('Voltar'));
      await t.pumpAndSettle();
      expect(routeScopes(t).last.$2, 'Faturas');
      handle.dispose();
    });

    testWidgets('raiz sem "Voltar", mesmo reconstruída sob outra tela', (
      t,
    ) async {
      Widget build(ThemeMode mode) => host(
        const DsScreen(title: 'Início', children: []),
        mode: mode,
      );
      await t.pumpWidget(build(ThemeMode.light));
      push(t, const DsScreen(title: 'Ajustes', children: []));
      await t.pumpAndSettle();
      await t.pumpWidget(build(ThemeMode.dark));
      await t.pumpAndSettle();
      expect(
        find.byIcon(Icons.arrow_back, skipOffstage: false),
        findsOne,
        reason: 'só a tela de cima',
      );
    });

    testWidgets('respeita PopScope; tela cheia modal mostra "Fechar"', (
      t,
    ) async {
      final handle = t.ensureSemantics();
      var blocked = 0;
      await t.pumpWidget(host(const DsScreen(title: 'Início', children: [])));
      push(
        t,
        PopScope(
          canPop: false,
          onPopInvokedWithResult: (_, _) => blocked++,
          child: const DsScreen(title: 'Editar', children: []),
        ),
        closes: true,
      );
      await t.pumpAndSettle();
      await t.tap(find.bySemanticsLabel('Fechar'));
      await t.pumpAndSettle();
      expect(blocked, 1);
      expect(find.text('Editar'), findsOne);
      handle.dispose();
    });
  });

  group('DsNavigationShell', () {
    testWidgets('item: botão, selecionado e posição', (t) async {
      final handle = t.ensureSemantics();
      await t.pumpWidget(
        host(
          const StatefulShell(
            pages: [
              DsScreen(title: 'Início', children: []),
              DsScreen(title: 'Faturas', children: []),
              DsScreen(title: 'Clientes', children: []),
            ],
          ),
        ),
      );
      final item = find.bySemanticsLabel('Faturas, 2 de 3');
      expect(
        data(t, item),
        isSemantics(isButton: true, isSelected: false, hasTapAction: true),
      );
      await t.tap(item);
      await t.pumpAndSettle();
      expect(data(t, item), isSemantics(isSelected: true));
      handle.dispose();
    });

    testWidgets('trocar de destino muda o nome sem criar tela nova', (t) async {
      final handle = t.ensureSemantics();
      await t.pumpWidget(
        host(
          StatefulShell(
            pages: [tall('Início'), tall('Faturas'), tall('Clientes')],
          ),
        ),
      );
      final before = routeScopes(t);
      expect(before.last.$2, 'Início');
      await t.tap(find.bySemanticsLabel('Faturas, 2 de 3'));
      await t.pumpAndSettle();
      final after = routeScopes(t);
      expect(after.last.$2, 'Faturas');
      expect([for (final s in after) s.$1], [for (final s in before) s.$1]);
      handle.dispose();
    });

    testWidgets('o foco do teclado nunca entra em destino oculto', (t) async {
      final handle = t.ensureSemantics();
      final titles = ['Início', 'Faturas', 'Clientes'];
      await t.pumpWidget(
        host(
          StatefulShell(
            pages: [
              for (final n in titles)
                DsScreen(
                  title: n,
                  children: [
                    DsTextField(label: 'Campo $n', type: DsTextFieldType.text),
                  ],
                ),
            ],
          ),
        ),
      );
      String? focusedScreen() => FocusManager.instance.primaryFocus?.context
          ?.findAncestorWidgetOfExactType<DsScreen>()
          ?.title;
      Future<void> tabAround(String visible) async {
        final seen = <String?>{};
        for (var i = 0; i < 12; i++) {
          await t.sendKeyEvent(LogicalKeyboardKey.tab);
          await t.pump();
          seen.add(focusedScreen());
        }
        // `null`: itens da navegação, fora das telas.
        expect(seen, {visible, null});
      }

      await tabAround('Início');
      await t.tap(find.byType(TextField));
      await t.pump();
      expect(focusedScreen(), 'Início');
      await t.tap(find.bySemanticsLabel('Faturas, 2 de 3'));
      await t.pumpAndSettle();
      expect(focusedScreen(), isNot('Início'));
      await tabAround('Faturas');
      handle.dispose();
    });

    testWidgets('com navegador interno, cada tela dá o próprio nome', (
      t,
    ) async {
      final handle = t.ensureSemantics();
      await t.pumpWidget(
        host(
          shell(
            child: Navigator(
              onGenerateRoute: (_) => MaterialPageRoute<void>(
                builder: (_) => const DsScreen(title: 'Início', children: []),
              ),
            ),
          ),
        ),
      );
      final inner = t.state<NavigatorState>(find.byType(Navigator).last);
      inner.push(
        MaterialPageRoute<void>(
          builder: (_) => const DsScreen(title: 'Detalhe', children: []),
        ),
      );
      await t.pumpAndSettle();
      expect(routeScopes(t).last.$2, 'Detalhe');
      expect(find.bySemanticsLabel('Início, 1 de 3'), findsOne);
      await t.tap(find.bySemanticsLabel('Voltar'));
      await t.pumpAndSettle();
      expect(routeScopes(t).last.$2, 'Início');
      handle.dispose();
    });

    testWidgets('cada destino guarda a própria rolagem', (t) async {
      setScreen(t);
      final handle = t.ensureSemantics();
      await t.pumpWidget(
        host(
          StatefulShell(
            pages: [tall('Início'), tall('Faturas'), tall('Clientes')],
          ),
        ),
      );
      await t.drag(find.byType(Scrollable).first, const Offset(0, -400));
      await t.pumpAndSettle();
      final top = t.getTopLeft(find.text('Início').first).dy;
      await t.tap(find.bySemanticsLabel('Faturas, 2 de 3'));
      await t.pumpAndSettle();
      expect(t.getTopLeft(find.text('Faturas').first).dy, greaterThan(0));
      await t.tap(find.bySemanticsLabel('Início, 1 de 3'));
      await t.pumpAndSettle();
      expect(t.getTopLeft(find.text('Início').first).dy, top);
      handle.dispose();
    });

    testWidgets('5 destinos: linha única em 360, 2 colunas a 200% em 320', (
      t,
    ) async {
      // A fonte de teste tem 1em por letra: aqui a largura precisa ser real.
      await t.runAsync(_loadRoboto);
      const brand = DsBrand(fontFamily: 'Roboto');
      setScreen(t, size: const Size(360, 640));
      await t.pumpWidget(
        host(
          shell(
            count: 5,
            child: const DsScreen(title: 'Resumo', children: []),
          ),
          brand: brand,
        ),
      );
      final row = t.getTopLeft(find.text('Início')).dy;
      for (final n in _names) {
        expect(t.getTopLeft(find.text(n)).dy, row, reason: n);
      }
      expect(find.byIcon(Icons.circle_outlined), findsNWidgets(5));

      setScreen(t, textScale: 2);
      await t.pumpAndSettle();
      expect(find.byIcon(Icons.circle_outlined), findsNothing);
      for (final n in _names) {
        final rect = t.getRect(find.text(n));
        // Uma linha só: 14 x 2 x 1,5 de altura.
        expect(rect.height, 42, reason: n);
        expect(rect.bottom, lessThanOrEqualTo(640), reason: n);
      }
      expect(t.takeException(), isNull);
    });

    testWidgets('teclado aberto cobre a barra e o campo fica visível', (
      t,
    ) async {
      setScreen(t);
      await t.pumpWidget(
        host(shell(child: tall('Início', field: 'Observação'))),
      );
      await t.scrollUntilVisible(
        find.byType(TextField),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await t.tap(find.byType(TextField));
      t.view.viewInsets = const FakeViewPadding(bottom: 300);
      await t.pumpAndSettle();
      expect(t.getRect(find.byType(TextField)).bottom, lessThanOrEqualTo(340));
      expect(
        t.getRect(find.text('Faturas')).top,
        greaterThan(340),
        reason: 'a barra não sobe com o teclado',
      );
    });

    testWidgets('a lista do DsSelect cobre a barra', (t) async {
      final handle = t.ensureSemantics();
      await t.pumpWidget(
        host(
          shell(
            child: Navigator(
              onGenerateRoute: (_) => MaterialPageRoute<void>(
                builder: (_) => DsScreen(
                  title: 'Início',
                  children: [
                    DsSelect(
                      label: 'Banco',
                      options: const [DsOption('104', 'Caixa')],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await t.tap(find.text('Selecione'));
      await t.pumpAndSettle();
      final item = find.semantics.byLabel('Faturas, 2 de 3');
      expect(item, findsNothing);
      expect(find.text('Faturas').hitTestable(), findsNothing);
      await t.tap(find.text('Caixa'));
      await t.pumpAndSettle();
      expect(find.text('Caixa'), findsOne);
      expect(item, findsOne);
      handle.dispose();
    });
  });

  group('DsTabs', () {
    Widget tabs({ValueChanged<int>? onChanged}) => app(
      DsTabs(
        onChanged: onChanged,
        tabs: [
          DsTab(
            label: 'Dados',
            child: DsTextField(label: 'Nome', type: DsTextFieldType.text),
          ),
          const DsTab(label: 'Endereços', child: Text('Rua das Flores, 120')),
          const DsTab(label: 'Histórico', child: Text('Criado em 02/12/2026')),
        ],
      ),
    );

    testWidgets('nome, posição e seleção; o painel guarda o que foi digitado', (
      t,
    ) async {
      final handle = t.ensureSemantics();
      await t.pumpWidget(tabs());
      expect(
        data(t, find.bySemanticsLabel('Dados, aba 1 de 3')),
        isSemantics(isSelected: true, isButton: true, hasTapAction: true),
      );
      await t.enterText(find.byType(TextField), 'Mariana');
      await t.tap(find.text('Endereços'));
      await t.pumpAndSettle();
      expect(find.text('Rua das Flores, 120'), findsOne);
      expect(find.byType(TextField), findsNothing);
      expect(find.bySemanticsLabel(RegExp('^Nome')), findsNothing);
      await t.tap(find.text('Dados'));
      await t.pumpAndSettle();
      expect(find.text('Mariana'), findsOne);
      handle.dispose();
    });

    testWidgets('setas movem o foco sem trocar; Enter troca', (t) async {
      final changes = <int>[];
      await t.pumpWidget(tabs(onChanged: changes.add));
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await t.pump();
      expect(changes, isEmpty);
      expect(find.byType(TextField), findsOne);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pump();
      expect(changes, [1]);
    });
  });

  group('DsCard', () {
    testWidgets('tocável: um botão só, com todo o texto, inteiro toca', (
      t,
    ) async {
      final handle = t.ensureSemantics();
      var taps = 0;
      await t.pumpWidget(
        app(
          DsCard.tappable(
            title: 'Fatura 1048',
            description: 'Padaria Dois Irmãos',
            onPressed: () => taps++,
            child: const Text(r'R$ 1.250,00'),
          ),
        ),
      );
      final card = find.bySemanticsLabel(RegExp('^Fatura 1048'));
      expect(
        data(t, card),
        isSemantics(
          label: 'Fatura 1048\nPadaria Dois Irmãos\nR\$ 1.250,00',
          isButton: true,
          isHeader: false,
          hasTapAction: true,
        ),
      );
      final r = t.getRect(find.byType(DsCard));
      await t.tapAt(r.bottomRight - const Offset(4, 4));
      await t.tapAt(r.topLeft + const Offset(4, 4));
      expect(taps, 2);
      handle.dispose();
    });

    testWidgets('card dentro de card é recusado', (t) async {
      await t.pumpWidget(
        app(
          const DsCard(
            title: 'Cliente',
            child: DsCard(title: 'Endereço'),
          ),
        ),
      );
      expect(t.takeException(), isAssertionError);
    });

    testWidgets('controle dentro de card tocável é recusado', (t) async {
      await t.pumpWidget(
        app(
          DsCard.tappable(
            title: 'Cliente',
            onPressed: () {},
            child: DsButton(label: 'Editar cliente', onPressed: () {}),
          ),
        ),
      );
      expect(t.takeException(), isAssertionError);
    });
  });
}
