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
    'Botões': 'Botões',
    'Formulário': 'Formulário',
    'Cores': 'Cores',
    'Tipografia': 'Tipografia',
    'Auditoria': 'Auditoria de contraste',
    'Ajustes': 'Ajustes',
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
    await tester.tap(find.text('Selecione'));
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
  });
}
