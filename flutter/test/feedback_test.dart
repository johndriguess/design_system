import 'dart:async';

import 'package:design_system/design_system.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'brand_b.dart';
import 'helpers.dart';

/// App com navegação embaixo e uma tela com botão.
Widget shellApp(
  void Function(BuildContext) onPressed, {
  DsBrand brand = const DsBrand(),
  ThemeMode mode = ThemeMode.light,
  Widget? extra,
}) {
  final themes = DsThemes(brand);
  return MaterialApp(
    theme: themes.light,
    darkTheme: themes.dark,
    themeMode: mode,
    home: DsNavigationShell(
      selectedIndex: 0,
      onSelected: (_) {},
      destinations: const [
        DsDestination(label: 'Início', icon: Icons.home),
        DsDestination(
          label: 'Faturas',
          icon: Icons.receipt,
          count: 12,
          countLabel: 'vencidas',
        ),
        DsDestination(label: 'Ajustes', icon: Icons.settings),
      ],
      child: DsScreen(
        title: 'Início',
        children: [
          Builder(
            builder: (context) =>
                DsButton(label: 'Abrir', onPressed: () => onPressed(context)),
          ),
          ?extra,
        ],
      ),
    ),
  );
}

Future<bool> confirm(BuildContext context) => showDsConfirm(
  context,
  title: 'Excluir a fatura 1048?',
  message: 'A cobrança será cancelada. Não é possível desfazer.',
  confirmLabel: 'Excluir fatura',
  destructive: true,
);

Future<void> sheet(BuildContext context) => showDsSheet<void>(
  context,
  title: 'Taxas por forma de pagamento',
  builder: (_) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var i = 1; i <= 6; i++) Text('Faixa $i: 2,99% do valor'),
      DsTextField(label: 'Simular valor', type: DsTextFieldType.money),
    ],
  ),
);

void toast(BuildContext context) => showDsToast(
  context,
  'Fatura 1048 arquivada',
  actionLabel: 'Desfazer',
  onAction: () {},
);

/// Rótulos dos nós vivos na árvore de leitura.
List<String> live(WidgetTester t) => [
  for (final n in find.semantics.byFlag(SemanticsFlag.isLiveRegion).evaluate())
    if (n.label.isNotEmpty) n.label,
];

/// Troca os textos da tela sem trocar a rota.
class _Values extends InheritedWidget {
  const _Values({
    required this.text,
    required this.failed,
    required super.child,
  });

  final String text;
  final bool failed;

  static _Values of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Values>()!;

  @override
  bool updateShouldNotify(_Values old) =>
      old.text != text || old.failed != failed;
}

void main() {
  group('diretrizes', () {
    for (final (name, brand) in [('padrão', const DsBrand()), ('B', brandB)]) {
      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        for (final scale in [1.0, 2.0]) {
          testWidgets('marca $name, ${mode.name}, ${scale}x', (t) async {
            setScreen(t, size: const Size(320, 3000), textScale: scale);
            final handle = t.ensureSemantics();
            await t.pumpWidget(
              app(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 16,
                  children: [
                    for (final tone in DsTone.values) ...[
                      DsAlert(
                        tone: tone,
                        title: 'Assinatura vence em 3 dias',
                        message: 'Renove até 26/12/2026.',
                        onDismiss: () {},
                        actions: [
                          DsButton(label: 'Renovar plano', onPressed: () {}),
                        ],
                      ),
                      DsBadge('Vence hoje', tone: tone),
                    ],
                    const DsBadge('Recorrente'),
                    const DsBadge.count(120, countLabel: 'faturas'),
                    const DsSpinner(label: 'Gerando PDF'),
                    const DsSkeleton(),
                    DsEmptyState(
                      title: 'Nenhuma fatura encontrada',
                      description: 'Mude o período ou limpe os filtros.',
                      action: DsButton(
                        label: 'Limpar filtros',
                        onPressed: () {},
                      ),
                    ),
                  ],
                ),
                brand: brand,
                mode: mode,
              ),
            );
            await expectGuidelines(t);
            handle.dispose();
          });

          for (final (what, open) in [
            ('confirmação', confirm),
            ('sheet', sheet),
            ('toast', toast),
          ]) {
            testWidgets('$what: marca $name, ${mode.name}, ${scale}x', (
              t,
            ) async {
              setScreen(t, textScale: scale);
              final handle = t.ensureSemantics();
              await t.pumpWidget(shellApp(open, brand: brand, mode: mode));
              await t.tap(find.text('Abrir'));
              await t.pumpAndSettle();
              await expectGuidelines(t);
              handle.dispose();
            });
          }
        }
      }
    }

    for (final (what, open) in [('confirmação', confirm), ('sheet', sheet)]) {
      testWidgets('$what: tela deitada, 200%, com teclado', (t) async {
        setScreen(t, size: const Size(640, 320), textScale: 2);
        await t.pumpWidget(shellApp(open));
        await t.ensureVisible(find.text('Abrir'));
        await t.tap(find.text('Abrir'));
        t.view.viewInsets = const FakeViewPadding(bottom: 160);
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        final last = what == 'sheet'
            ? find.byType(TextField)
            : find.text('Cancelar');
        await t.ensureVisible(last);
        await t.pumpAndSettle();
        expect(last.hitTestable(), findsOne);
      });
    }
  });

  group('avisos e textos vivos', () {
    testWidgets('um nó com prefixo e texto; vivo só com announce', (t) async {
      final handle = t.ensureSemantics();
      Widget build(bool announce) => app(
        DsAlert(
          tone: DsTone.danger,
          title: 'Não foi possível salvar',
          message: 'Tente de novo.',
          announce: announce,
        ),
      );
      const label = 'Erro: Não foi possível salvar. Tente de novo';
      await t.pumpWidget(build(false));
      expect(find.semantics.byLabel(label), findsOne);
      expect(find.semantics.byLabel(RegExp('salvar')), findsOne);
      expect(live(t), isEmpty);
      await t.pumpWidget(build(true));
      expect(live(t), [label]);
      handle.dispose();
    });

    testWidgets('DsLiveText é o mesmo nó quando o texto muda', (t) async {
      final handle = t.ensureSemantics();
      await t.pumpWidget(app(const DsLiveText('3 faturas')));
      final id = find.semantics.byLabel('3 faturas').evaluate().single.id;
      await t.pumpWidget(app(const DsLiveText('1 fatura')));
      expect(find.semantics.byLabel('1 fatura').evaluate().single.id, id);
      expect(live(t), ['1 fatura']);
      handle.dispose();
    });

    testWidgets('contagem: mostra 99+ e diz o número com o que conta', (
      t,
    ) async {
      final handle = t.ensureSemantics();
      await t.pumpWidget(app(const DsBadge.count(120, countLabel: 'faturas')));
      expect(find.text('99+'), findsOne);
      expect(find.semantics.byLabel('120 faturas'), findsOne);
      await t.pumpWidget(shellApp((_) {}));
      expect(find.text('9+'), findsOne);
      expect(find.semantics.byLabel('Faturas, 12 vencidas, 2 de 3'), findsOne);
      handle.dispose();
    });
  });

  testWidgets('fala quando surge ou muda, não ao abrir nem ao voltar', (
    t,
  ) async {
    final handle = t.ensureSemantics();
    final key = GlobalKey<NavigatorState>();
    Widget build(String text, {bool failed = false}) => MaterialApp(
      navigatorKey: key,
      theme: DsThemes().light,
      home: _Values(
        text: text,
        failed: failed,
        child: Builder(
          builder: (context) {
            final v = _Values.of(context);
            return DsScreen(
              title: 'Faturas',
              children: [
                DsLiveText(v.text),
                DsLoadable(
                  loading: false,
                  loadingLabel: 'Carregando',
                  summary: 'Total: ${v.text}',
                  child: null,
                ),
                if (v.failed)
                  const DsAlert(
                    tone: DsTone.danger,
                    message: 'Sem conexão.',
                    announce: true,
                  ),
              ],
            );
          },
        ),
      ),
    );

    await t.pumpWidget(build('3 faturas'));
    expect(live(t), isEmpty, reason: 'ao abrir');
    await t.pumpWidget(build('2 faturas', failed: true));
    expect(live(t), ['2 faturas', 'Total: 2 faturas', 'Erro: Sem conexão']);
    await t.pump(const Duration(milliseconds: 1100));
    expect(live(t), isEmpty);

    unawaited(
      key.currentState!.push(
        MaterialPageRoute<void>(
          builder: (_) => const DsScreen(title: 'Fatura', children: []),
        ),
      ),
    );
    await t.pumpAndSettle();
    key.currentState!.pop();
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    expect(live(t), isEmpty, reason: 'ao voltar');
    await t.pumpAndSettle();
    expect(find.semantics.byLabel('Erro: Sem conexão'), findsOne);
    expect(live(t), isEmpty);
    handle.dispose();
  });

  group('contagem na navegação', () {
    Widget bar({required int count, String? countLabel = 'vencidas'}) =>
        MaterialApp(
          theme: DsThemes().light,
          home: DsNavigationShell(
            selectedIndex: 0,
            onSelected: (_) {},
            destinations: [
              for (final l in ['A', 'B', 'C', 'D'])
                DsDestination(label: l, icon: Icons.home),
              DsDestination(
                label: 'E',
                icon: Icons.receipt,
                count: count,
                countLabel: countLabel,
              ),
            ],
            child: const DsScreen(title: 'Tela', children: []),
          ),
        );

    testWidgets('a barra não muda de forma quando chega uma pendência', (
      t,
    ) async {
      setScreen(t, size: const Size(320, 640));
      await t.pumpWidget(bar(count: 0));
      final empty = t.getRect(find.text('E'));
      await t.pumpWidget(bar(count: 12));
      expect(t.takeException(), isNull);
      expect(find.text('9+'), findsOne);
      expect(t.getRect(find.text('E')).top, empty.top);
    });

    for (final scale in [1.0, 2.0, 3.0]) {
      testWidgets('320 de largura a ${scale}x: nada é cortado', (t) async {
        setScreen(t, size: const Size(320, 640), textScale: scale);
        await t.pumpWidget(bar(count: 12));
        expect(t.takeException(), isNull);
        final badge = t.getRect(find.text('9+'));
        expect(badge.right, lessThanOrEqualTo(320));
        expect(badge.overlaps(t.getRect(find.text('E'))), isFalse);
      });
    }
  });

  group('DsLoadable', () {
    Widget build({required bool loading, Widget? child}) => app(
      DsLoadable(
        loading: loading,
        loadingLabel: 'Carregando faturas',
        summary: loading ? null : '3 faturas',
        child: child,
      ),
    );

    testWidgets('carga de 200 ms não mostra indicador', (t) async {
      await t.pumpWidget(build(loading: true));
      await t.pump(const Duration(milliseconds: 200));
      expect(find.byType(DsSkeleton), findsNothing);
      expect(find.byType(DsSpinner), findsNothing);
      await t.pumpWidget(build(loading: false, child: const Text('Lista')));
      await t.pump(const Duration(seconds: 1));
      expect(find.byType(DsSpinner), findsNothing);
      expect(find.text('Lista'), findsOne);
    });

    testWidgets('depois de 300 ms fala a espera e depois o resultado', (
      t,
    ) async {
      final handle = t.ensureSemantics();
      await t.pumpWidget(build(loading: true));
      await t.pump(const Duration(milliseconds: 350));
      expect(find.byType(DsSkeleton), findsOne);
      expect(live(t), ['Carregando faturas']);
      await t.pumpWidget(build(loading: false, child: const Text('Lista')));
      await t.pump();
      expect(live(t), ['3 faturas']);
      handle.dispose();
    });

    testWidgets('ao recarregar, o conteúdo anterior continua', (t) async {
      await t.pumpWidget(build(loading: true, child: const Text('Lista')));
      await t.pump(const Duration(milliseconds: 350));
      expect(find.text('Lista'), findsOne);
      expect(find.byType(DsSkeleton), findsNothing);
      expect(find.text('Carregando faturas'), findsOne);
    });
  });

  group('showDsToast', () {
    testWidgets('acima da barra, falado uma vez, some em 6 s', (t) async {
      final handle = t.ensureSemantics();
      await t.pumpWidget(shellApp((c) => showDsToast(c, 'Fatura enviada')));
      await t.tap(find.text('Abrir'));
      await t.pumpAndSettle();
      expect(live(t), ['Sucesso: Fatura enviada']);
      expect(find.semantics.byLabel(RegExp('Fatura enviada')), findsOne);
      expect(
        t.getRect(find.text('Fatura enviada')).bottom,
        lessThan(t.getRect(find.text('Ajustes')).top),
      );
      await t.pump(const Duration(seconds: 5));
      expect(find.text('Fatura enviada'), findsOne);
      await t.pump(const Duration(seconds: 2));
      await t.pumpAndSettle();
      expect(find.text('Fatura enviada'), findsNothing);
      handle.dispose();
    });

    testWidgets('com ação não some; o novo substitui o anterior', (t) async {
      var n = 0;
      await t.pumpWidget(
        shellApp((c) {
          n++;
          showDsToast(
            c,
            'Cliente $n arquivado',
            actionLabel: 'Desfazer',
            onAction: () => n = 100,
          );
        }),
      );
      await t.tap(find.text('Abrir'));
      await t.pumpAndSettle();
      await t.pump(const Duration(minutes: 5));
      await t.pumpAndSettle();
      expect(find.text('Cliente 1 arquivado'), findsOne);
      await t.tap(find.text('Abrir'));
      await t.pumpAndSettle();
      expect(find.text('Cliente 1 arquivado'), findsNothing);
      expect(find.text('Cliente 2 arquivado'), findsOne);
      await t.tap(find.text('Desfazer'));
      await t.pumpAndSettle();
      expect(n, 100);
      expect(find.text('Cliente 2 arquivado'), findsNothing);
    });

    testWidgets('a mesma mensagem duas vezes gera nós diferentes', (t) async {
      final handle = t.ensureSemantics();
      await t.pumpWidget(shellApp((c) => showDsToast(c, 'Fatura enviada')));
      int id() => find.semantics
          .byLabel('Sucesso: Fatura enviada')
          .evaluate()
          .single
          .id;
      await t.tap(find.text('Abrir'));
      await t.pumpAndSettle();
      final first = id();
      await t.tap(find.text('Abrir'));
      await t.pumpAndSettle();
      expect(id(), isNot(first));
      handle.dispose();
    });

    testWidgets('continua ao voltar de tela; "Fechar mensagem" fecha', (
      t,
    ) async {
      final handle = t.ensureSemantics();
      await t.pumpWidget(
        shellApp(
          (c) => Navigator.push(
            c,
            MaterialPageRoute<void>(
              builder: (_) => DsScreen(
                title: 'Fatura',
                children: [
                  Builder(
                    builder: (c) => DsButton(
                      label: 'Arquivar',
                      onPressed: () {
                        toast(c);
                        Navigator.pop(c);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await t.tap(find.text('Abrir'));
      await t.pumpAndSettle();
      await t.tap(find.text('Arquivar'));
      await t.pumpAndSettle();
      expect(find.text('Fatura 1048 arquivada'), findsOne);
      await t.tap(find.bySemanticsLabel('Fechar mensagem'));
      await t.pumpAndSettle();
      expect(find.text('Fatura 1048 arquivada'), findsNothing);
      handle.dispose();
    });

    testWidgets('texto longo a 200% com a tela deitada não sai da tela', (
      t,
    ) async {
      setScreen(t, size: const Size(640, 320), textScale: 2);
      await t.pumpWidget(
        shellApp(
          (c) => showDsToast(
            c,
            'Cobrança enviada para mariana.costa@exemplo.com.br, com vencimento '
            'em 05/01/2027 e lembrete 3 dias antes',
          ),
        ),
      );
      await t.ensureVisible(find.text('Abrir'));
      await t.tap(find.text('Abrir'));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      expect(find.byIcon(Icons.close).hitTestable(), findsOne);
    });

    testWidgets('erro é recusado', (t) async {
      late BuildContext context;
      await t.pumpWidget(shellApp((c) => context = c));
      await t.tap(find.text('Abrir'));
      expect(
        () => showDsToast(context, 'Falhou', tone: DsTone.danger),
        throwsAssertionError,
      );
    });
  });

  group('modais', () {
    for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
      testWidgets('nome e leitura no ${platform.name}', (t) async {
        debugDefaultTargetPlatformOverride = platform;
        final handle = t.ensureSemantics();
        final ios = platform == TargetPlatform.iOS;
        String name() => find.semantics
            .byFlag(SemanticsFlag.scopesRoute)
            .evaluate()
            .last
            .label;

        await t.pumpWidget(shellApp(confirm));
        await t.tap(find.text('Abrir'));
        await t.pumpAndSettle();
        expect(name(), ios ? '' : 'Excluir a fatura 1048?');
        expect(
          find.semantics.byLabel(
            'Excluir a fatura 1048? A cobrança será cancelada. '
            'Não é possível desfazer',
          ),
          findsOne,
        );
        await t.tap(find.text('Cancelar'));
        await t.pumpAndSettle();

        await t.pumpWidget(
          shellApp(
            (_) {},
            extra: DsSelect(
              label: 'Banco',
              options: const [DsOption('104', 'Caixa')],
            ),
          ),
        );
        await t.tap(find.text('Selecione'));
        await t.pumpAndSettle();
        expect(name(), ios ? '' : 'Banco');
        await t.tap(find.bySemanticsLabel('Fechar'));
        await t.pumpAndSettle();
        handle.dispose();
        debugDefaultTargetPlatformOverride = null;
      });
    }

    testWidgets('Enter logo ao abrir não confirma; fora não fecha', (t) async {
      final results = <bool>[];
      await t.pumpWidget(shellApp((c) async => results.add(await confirm(c))));
      await t.tap(find.text('Abrir'));
      await t.pumpAndSettle();
      await t.tapAt(const Offset(5, 5));
      await t.pumpAndSettle();
      expect(results, isEmpty);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      expect(results, [false]);

      await t.tap(find.text('Abrir'));
      await t.pumpAndSettle();
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(results, [false, false]);

      await t.tap(find.text('Abrir'));
      await t.pumpAndSettle();
      await t.tap(find.text('Excluir fatura'));
      await t.pumpAndSettle();
      expect(results.last, isTrue);
    });

    testWidgets('sheet: gesto de sair, toque fora e PopScope', (t) async {
      final handle = t.ensureSemantics();
      var canPop = false;
      await t.pumpWidget(
        shellApp(
          (c) => showDsSheet<void>(
            c,
            title: 'Filtros',
            builder: (_) => StatefulBuilder(
              builder: (_, set) => PopScope(
                canPop: canPop,
                child: DsButton(
                  label: 'Liberar',
                  onPressed: () => set(() => canPop = true),
                ),
              ),
            ),
          ),
        ),
      );
      await t.tap(find.text('Abrir'));
      await t.pumpAndSettle();
      await t.tapAt(const Offset(5, 5));
      await t.pumpAndSettle();
      expect(find.text('Filtros'), findsOne);
      await t.tap(find.text('Liberar'));
      await t.pumpAndSettle();
      t.semantics.performAction(
        find.semantics.byAction(SemanticsAction.dismiss).last,
        SemanticsAction.dismiss,
      );
      await t.pumpAndSettle();
      expect(find.text('Filtros'), findsNothing);
      handle.dispose();
    });

    testWidgets('modal sobre modal é recusado; DsSelect pode', (t) async {
      late BuildContext page;
      await t.pumpWidget(
        shellApp((c) {
          page = c;
          showDsSheet<void>(
            c,
            title: 'Filtros',
            builder: (_) => DsSelect(
              label: 'Banco',
              options: const [DsOption('104', 'Caixa')],
            ),
          );
        }),
      );
      await t.tap(find.text('Abrir'));
      await t.pumpAndSettle();
      expect(() => confirm(page), throwsAssertionError);
      await t.tap(find.text('Selecione'));
      await t.pumpAndSettle();
      await t.tap(find.text('Caixa'));
      await t.pumpAndSettle();
      expect(find.text('Filtros'), findsOne);
      expect(find.text('Caixa'), findsOne);
    });
  });

  group('DsSessionTimeout', () {
    var now = DateTime(2026, 12, 23, 14);
    late int expired;
    late Future<DateTime> Function() renew;

    setUp(() {
      now = DateTime(2026, 12, 23, 14);
      expired = 0;
      renew = () async => now.add(const Duration(minutes: 30));
    });

    Widget session({void Function(BuildContext)? onPressed}) => MaterialApp(
      theme: DsThemes().light,
      home: DsSessionTimeout(
        expiresAt: DateTime(2026, 12, 23, 14, 10),
        now: () => now,
        onExtend: () => renew(),
        onSignOut: () {},
        onExpire: () => expired++,
        child: DsScreen(
          title: 'Início',
          children: [
            Builder(
              builder: (c) =>
                  DsButton(label: 'Abrir', onPressed: () => onPressed?.call(c)),
            ),
          ],
        ),
      ),
    );

    /// Avança o relógio e os timers, de segundo em segundo.
    Future<void> advance(WidgetTester t, int seconds) async {
      for (var i = 0; i < seconds; i++) {
        now = now.add(const Duration(seconds: 1));
        await t.pump(const Duration(seconds: 1));
      }
    }

    Future<void> resume(WidgetTester t, Duration away) async {
      for (final s in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]) {
        t.binding.handleAppLifecycleStateChanged(s);
      }
      now = now.add(away);
      for (final s in [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        t.binding.handleAppLifecycleStateChanged(s);
      }
      await t.pump();
      await t.pump(const Duration(milliseconds: 400));
    }

    final warning = find.text('Sua sessão vai expirar');

    testWidgets('avisa 2 min antes, fala só em 60 s e 15 s e expira uma vez', (
      t,
    ) async {
      final handle = t.ensureSemantics();
      await t.pumpWidget(session());
      await advance(t, 7 * 60 + 59);
      expect(warning, findsNothing);
      await advance(t, 2);
      expect(warning, findsOne);
      final spoken = <String>[];
      for (var i = 0; i < 118; i++) {
        await advance(t, 1);
        spoken.addAll(live(t));
      }
      expect(spoken, ['Tempo restante: 1 min', 'Tempo restante: 15 s']);
      expect(expired, 0);
      await advance(t, 5);
      expect(expired, 1);
      await t.pump(const Duration(seconds: 1));
      expect(warning, findsNothing);
      handle.dispose();
    });

    testWidgets('voltar do segundo plano: avisa, ou expira sem aviso', (
      t,
    ) async {
      await t.pumpWidget(session());
      await t.pump();
      await resume(t, const Duration(minutes: 9));
      expect(warning, findsOne);
      expect(find.text('Tempo restante: 1 min'), findsOne);
      await resume(t, const Duration(minutes: 5));
      expect(expired, 1);
      await t.pump(const Duration(seconds: 1));
      expect(warning, findsNothing);
    });

    testWidgets('voltar renova; falha mostra erro e deixa tentar', (t) async {
      final handle = t.ensureSemantics();
      await t.pumpWidget(session());
      await advance(t, 9 * 60);
      renew = () async => throw TimeoutException('sem rede');
      await t.tap(find.text('Continuar conectado'));
      await t.pump();
      await t.pump();
      expect(live(t).single, startsWith('Erro: Não foi possível renovar'));
      renew = () async => now.add(const Duration(minutes: 30));
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(warning, findsNothing);
      await advance(t, 120);
      expect(expired, 0);
      handle.dispose();
    });

    testWidgets('abre sobre um sheet e, ao renovar, devolve a ele', (t) async {
      await t.pumpWidget(session(onPressed: sheet));
      await t.pump();
      await t.tap(find.text('Abrir'));
      await t.pumpAndSettle();
      await advance(t, 9 * 60);
      expect(warning, findsOne);
      await t.tap(find.text('Continuar conectado'));
      await t.pumpAndSettle();
      expect(warning, findsNothing);
      expect(find.text('Taxas por forma de pagamento'), findsOne);
    });

    testWidgets('renovação pedida a tempo não é cortada pelo fim do prazo', (
      t,
    ) async {
      final answer = Completer<DateTime>();
      renew = () => answer.future;
      await t.pumpWidget(session());
      await advance(t, 9 * 60 + 58);
      await t.tap(find.text('Continuar conectado'));
      await advance(t, 5);
      expect(expired, 0);
      answer.complete(now.add(const Duration(minutes: 30)));
      await t.pumpAndSettle();
      expect(warning, findsNothing);
      expect(expired, 0);
    });
  });
}
