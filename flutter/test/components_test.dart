import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'brand_b.dart';
import 'helpers.dart';

Widget gallery() => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    const DsHeading('Faturas de dezembro', level: 1),
    for (final v in DsButtonVariant.values)
      for (final s in DsButtonSize.values)
        DsButton(
          label: 'Salvar alterações',
          variant: v,
          size: s,
          icon: Icons.save_outlined,
          onPressed: () {},
        ),
    DsButton(label: 'Abrir no mapa', opensExternally: true, onPressed: () {}),
    for (final s in DsButtonSize.values)
      DsIconButton(
        icon: Icons.close,
        label: 'Fechar',
        size: s,
        onPressed: () {},
      ),
    DsIconButton(
      icon: Icons.star_outline,
      label: 'Favoritar',
      pressed: true,
      onPressed: () {},
    ),
  ],
);

/// O anel é pintado depois do fundo e da borda do botão.
PaintPattern _paintsRing(Color color) => paints
  ..something((method, arguments) {
    if (method != #drawRRect) return false;
    final paint = arguments[1] as Paint;
    return paint.style == PaintingStyle.stroke &&
        paint.strokeWidth == 2 &&
        paint.color.toARGB32() == color.toARGB32();
  });

void main() {
  for (final (name, brand) in [('padrão', const DsBrand()), ('B', brandB)]) {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets(
          'diretrizes: marca $name, ${mode.name}, texto ${scale}x, 320 de largura',
          (tester) async {
            tester.view.physicalSize = const Size(320, 3000);
            tester.view.devicePixelRatio = 1;
            tester.platformDispatcher.textScaleFactorTestValue = scale;
            addTearDown(tester.view.reset);
            addTearDown(tester.platformDispatcher.clearAllTestValues);
            final handle = tester.ensureSemantics();

            await tester.pumpWidget(app(gallery(), brand: brand, mode: mode));

            await expectLater(
              tester,
              meetsGuideline(androidTapTargetGuideline),
            );
            await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
            await expectLater(
              tester,
              meetsGuideline(labeledTapTargetGuideline),
            );
            await expectLater(tester, meetsGuideline(textContrastGuideline));
            // Estouro de layout vira exceção no teste.
            expect(tester.takeException(), isNull);
            handle.dispose();
          },
        );
      }
    }
  }

  testWidgets('nome acessível: rótulo primeiro, depois o contexto', (t) async {
    final handle = t.ensureSemantics();
    await t.pumpWidget(
      app(
        DsButton(
          label: 'Excluir',
          semanticContext: 'fatura 1234',
          onPressed: () {},
        ),
      ),
    );
    expect(
      t.getSemantics(
        find
            .descendant(
              of: find.byType(DsButton),
              matching: find.byType(Semantics),
            )
            .first,
      ),
      isSemantics(
        label: 'Excluir fatura 1234',
        isButton: true,
        isEnabled: true,
        hasEnabledState: true,
        isFocusable: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('loading: ignora toque, mantém tamanho e foco, é anunciado', (
    t,
  ) async {
    final handle = t.ensureSemantics();
    final focus = FocusNode();
    addTearDown(focus.dispose);
    var taps = 0;
    Widget build(bool loading) => app(
      DsButton(
        label: 'Salvar alterações',
        loading: loading,
        loadingLabel: 'Salvando alterações',
        focusNode: focus,
        onPressed: () => taps++,
      ),
    );

    await t.pumpWidget(build(false));
    final size = t.getSize(find.byType(DsButton));
    focus.requestFocus();
    await t.pump();
    await t.tap(find.byType(DsButton));
    expect(taps, 1);

    await t.pumpWidget(build(true));
    await t.pump();
    await t.tap(find.byType(DsButton));
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(taps, 1);
    expect(focus.hasFocus, isTrue);
    expect(t.getSize(find.byType(DsButton)), size);
    expect(
      t.getSemantics(
        find
            .descendant(
              of: find.byType(DsButton),
              matching: find.byType(Semantics),
            )
            .first,
      ),
      isSemantics(
        label: 'Salvar alterações, Salvando alterações',
        isLiveRegion: true,
        hasEnabledState: true,
        isEnabled: false,
        hasTapAction: false,
      ),
    );
    handle.dispose();
  });

  testWidgets('teclado: Tab foca, Enter e Espaço acionam', (t) async {
    var taps = 0;
    await t.pumpWidget(
      app(DsButton(label: 'Criar fatura', onPressed: () => taps++)),
    );
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pump();
    expect(t.widget<DsFocusRing>(find.byType(DsFocusRing)).visible, isTrue);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.sendKeyEvent(LogicalKeyboardKey.space);
    expect(taps, 2);
  });

  testWidgets('arrastar para fora cancela o acionamento', (t) async {
    var taps = 0;
    await t.pumpWidget(
      app(DsButton(label: 'Excluir fatura', onPressed: () => taps++)),
    );
    final g = await t.startGesture(t.getCenter(find.byType(DsButton)));
    await t.pump(const Duration(milliseconds: 200));
    expect(taps, 0);
    await g.moveBy(const Offset(0, 400));
    await g.up();
    expect(taps, 0);
  });

  testWidgets('desabilitado: sem foco nem ação', (t) async {
    final handle = t.ensureSemantics();
    await t.pumpWidget(
      app(const DsButton(label: 'Criar fatura', onPressed: null)),
    );
    expect(
      t.getSemantics(
        find
            .descendant(
              of: find.byType(DsButton),
              matching: find.byType(Semantics),
            )
            .first,
      ),
      isSemantics(
        label: 'Criar fatura',
        isButton: true,
        hasEnabledState: true,
        isEnabled: false,
        hasTapAction: false,
      ),
    );
    handle.dispose();
  });

  testWidgets('sm: visual de 40, área de toque de 48', (t) async {
    var taps = 0;
    await t.pumpWidget(
      app(
        DsButton(
          label: 'Filtrar',
          size: DsButtonSize.sm,
          onPressed: () => taps++,
        ),
      ),
    );
    final rect = t.getRect(find.byType(DsButton));
    expect(rect.height, 48);
    expect(t.getSize(find.byType(AnimatedContainer)).height, 40);
    await t.tapAt(rect.topCenter + const Offset(0, 1));
    expect(taps, 1);
  });

  testWidgets('IconButton liga/desliga: estado lido, rótulo fixo', (t) async {
    final handle = t.ensureSemantics();
    await t.pumpWidget(
      app(
        DsIconButton(
          icon: Icons.star_outline,
          label: 'Favoritar',
          pressed: true,
          onPressed: () {},
        ),
      ),
    );
    expect(
      t.getSemantics(find.byType(DsIconButton)),
      isSemantics(label: 'Favoritar', hasToggledState: true, isToggled: true),
    );
    handle.dispose();
  });

  testWidgets('Heading é cabeçalho com nível', (t) async {
    final handle = t.ensureSemantics();
    await t.pumpWidget(app(const DsHeading('Resumo do mês', level: 2)));
    final data = t.getSemantics(find.text('Resumo do mês')).getSemanticsData();
    expect(data.flagsCollection.isHeader, isTrue);
    expect(data.headingLevel, 2);
    handle.dispose();
  });

  testWidgets('remover animações zera as durações', (t) async {
    late Duration d;
    await t.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: Builder(
          builder: (context) {
            d = DsMotion.of(context, DsMotion.slow);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(d, Duration.zero);
  });

  testWidgets('ghost em DsInverseSurface é recusado', (t) async {
    await t.pumpWidget(
      app(
        DsInverseSurface(
          child: DsButton(
            label: 'Desfazer exclusão',
            variant: DsButtonVariant.ghost,
            onPressed: () {},
          ),
        ),
      ),
    );
    expect(t.takeException(), isAssertionError);
  });

  testWidgets('foco: anel pintado na cor certa, dentro e fora do inverso', (
    t,
  ) async {
    final colors = DsColors.resolve(const DsBrand(), Brightness.light);
    for (final (inverse, color) in [
      (false, colors.focusRing),
      (true, colors.focusRingInverse),
    ]) {
      final button = DsButton(
        key: ValueKey(inverse),
        label: 'Desfazer exclusão',
        onPressed: () {},
      );
      await t.pumpWidget(
        app(inverse ? DsInverseSurface(child: button) : button),
      );
      final ring = find.descendant(
        of: find.byType(DsFocusRing),
        matching: find.byType(CustomPaint),
      );
      expect(ring.first, isNot(_paintsRing(color)));
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump();
      expect(ring.first, _paintsRing(color));
    }
  });

  testWidgets('sem fullWidth, não estica nem centraliza num pai que estica', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DsButton(label: 'Ver', onPressed: () {}),
            DsButton(label: 'Criar', fullWidth: true, onPressed: () {}),
          ],
        ),
      ),
    );
    final small = tester.getRect(find.byType(AnimatedContainer).first);
    final full = tester.getRect(find.byType(AnimatedContainer).last);
    expect(small.left, full.left);
    expect(small.width, lessThan(full.width / 2));
  });
}
