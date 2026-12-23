import 'package:design_system/design_system.dart';
import 'package:design_system_example/brand_b.dart';
import 'package:design_system_example/main.dart';
import 'package:design_system_example/settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('marca B passa nos contratos de contraste', () {
    expect(DsContrast.failures(brandB), isEmpty);
  });

  const pages = {
    'Início': null,
    'Faturas': 'Faturas, 1 vencida, 2 de 3',
    'Botões': 'Botões',
    'Formulário': 'Formulário',
    'Retorno': 'Retorno e mensagens',
    'Dados': 'Gráficos e progresso',
    'Cores': 'Cores',
    'Tipografia': 'Tipografia',
    'Auditoria': 'Auditoria de contraste',
    'Ajustes': 'Ajustes, 3 de 3',
  };

  for (final MapEntry(key: name, value: link) in pages.entries) {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      for (final b in [false, true]) {
        for (final scale in [1.0, 2.0]) {
          testWidgets(
            '$name, ${mode.name}, marca ${b ? 'B' : 'padrão'}, ${scale}x',
            (tester) async {
              tester.view.physicalSize = const Size(320, 6000);
              tester.view.devicePixelRatio = 1;
              addTearDown(tester.view.reset);
              final handle = tester.ensureSemantics();
              await tester.pumpWidget(
                KitchenSink(
                  initial: Settings(mode: mode, brandB: b, textScale: scale),
                ),
              );
              if (link != null) {
                await tester.tap(
                  find.bySemanticsLabel(link).hitTestable().first,
                );
                await tester.pumpAndSettle();
              }
              for (final g in [
                androidTapTargetGuideline,
                iOSTapTargetGuideline,
                labeledTapTargetGuideline,
                textContrastGuideline,
              ]) {
                await expectLater(tester, meetsGuideline(g));
              }
              expect(tester.takeException(), isNull);
              handle.dispose();
            },
          );
        }
      }
    }
  }

  testWidgets('formulário: erro, correção e envio', (tester) async {
    tester.view.physicalSize = const Size(360, 6000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const KitchenSink());
    await tester.tap(find.text('Formulário'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Criar cobrança'));
    await tester.pumpAndSettle();
    expect(find.text('Informe o nome do cliente'), findsOne);

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Mariana Alves Costa');
    await tester.enterText(fields.at(1), '12345678909');
    await tester.enterText(fields.at(2), 'mariana@exemplo.com.br');
    await tester.enterText(fields.at(3), '1.250,00');
    await tester.enterText(fields.at(4), '25122099');
    await tester.tap(find.text('Selecione').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Caixa'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pix', findRichText: true));
    await tester.tap(
      find.text(
        'Confirmo os dados da cobrança (obrigatório)',
        findRichText: true,
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Criar cobrança'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.error_outline), findsNothing);
    expect(find.text('Cobrança criada para Mariana Alves Costa.'), findsOne);
    expect(find.text('123.456.789-09'), findsOne);
    expect(find.text('25/12/2099'), findsOne);
  });

  testWidgets('fatura: abas, cadastro em etapas e volta ao destino', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 6000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final handle = tester.ensureSemantics();
    Future<void> check() async {
      for (final g in [
        androidTapTargetGuideline,
        iOSTapTargetGuideline,
        labeledTapTargetGuideline,
        textContrastGuideline,
      ]) {
        await expectLater(tester, meetsGuideline(g));
      }
      expect(tester.takeException(), isNull);
    }

    await tester.pumpWidget(const KitchenSink(initial: Settings(textScale: 2)));
    await tester.tap(find.bySemanticsLabel('Faturas, 1 vencida, 2 de 3'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fatura 1048'));
    await tester.pumpAndSettle();
    await check();
    await tester.tap(find.text('Histórico'));
    await tester.pumpAndSettle();
    expect(find.text('Cobrança enviada por e-mail'), findsOne);
    await check();
    await tester.tap(find.bySemanticsLabel('Voltar'));
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Criar fatura'));
    await tester.pumpAndSettle();
    expect(find.text('Etapa 1 de 2'), findsOne);
    await check();
    await tester.tap(find.bySemanticsLabel('Fechar'));
    await tester.pumpAndSettle();
    expect(find.text('Fatura 1048'), findsOne);
    handle.dispose();
  });

  testWidgets('formulário: cidade com busca e anexos', (tester) async {
    tester.view.physicalSize = const Size(320, 6000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const KitchenSink());
    await tester.tap(find.text('Formulário'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Selecione').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'sao paulo');
    await tester.pump(DsSearchField.pause);
    await tester.pumpAndSettle();
    expect(find.text('Campinas'), findsOne);
    await tester.tap(find.text('São Paulo').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Escolher da galeria'));
    await tester.pumpAndSettle();
    expect(find.text('Tipo não permitido. Envie PDF ou JPG'), findsOne);
    await tester.tap(find.text('Selecionar arquivo'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('35%'), findsOne);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('1,2 MB · Enviado'), findsOne);
    expect(tester.takeException(), isNull);
  });

  testWidgets('faturas: atualizar, buscar, ordenar, carregar mais e excluir', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 9000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(const KitchenSink());
    await tester.tap(find.bySemanticsLabel('Faturas, 1 vencida, 2 de 3'));
    await tester.pumpAndSettle();
    expect(find.text('46 faturas'), findsOne);
    expect(find.text('1 a 20 de 46'), findsOne);

    await tester.tap(find.bySemanticsLabel('Atualizar faturas'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Carregando faturas'), findsOne);
    expect(find.text('Fatura 1048'), findsOne, reason: 'conteúdo continua');
    await tester.pump(const Duration(seconds: 1));

    await tester.tap(find.text('Carregar mais faturas'));
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pumpAndSettle();
    expect(find.text('21 a 40 de 46'), findsOne);

    // A página carregada continua ao trocar de destino.
    await tester.tap(find.bySemanticsLabel('Início, 1 de 3'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Faturas, 1 vencida, 2 de 3'));
    await tester.pumpAndSettle();
    expect(find.text('21 a 40 de 46'), findsOne);

    await tester.tap(find.text('Mais recentes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vencimento mais antigo'));
    await tester.pumpAndSettle();
    expect(find.text('Fatura 1003'), findsOne);
    expect(find.text('Fatura 1048'), findsNothing);

    await tester.enterText(find.byType(TextField), 'padaria 1048');
    await tester.pump(DsSearchField.pause);
    await tester.pumpAndSettle();
    expect(find.text('1 fatura'), findsOne);
    await tester.tap(find.bySemanticsLabel('Ações de Fatura 1048'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excluir fatura'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excluir fatura'));
    await tester.pumpAndSettle();
    expect(find.text('Fatura 1048 excluída'), findsOne);
    expect(find.text('Nenhuma fatura encontrada'), findsOne);

    await tester.tap(find.bySemanticsLabel('Limpar busca'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fatura 1003'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excluir fatura'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excluir fatura').last);
    await tester.pumpAndSettle();
    expect(find.text('44 faturas'), findsOne);
    expect(find.text('Fatura 1003'), findsNothing);
    expect(tester.takeException(), isNull);
    handle.dispose();
  });
}
