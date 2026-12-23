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
}
