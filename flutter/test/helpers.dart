import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tela mínima com os temas do pacote.
Widget app(
  Widget child, {
  DsBrand brand = const DsBrand(),
  ThemeMode mode = ThemeMode.light,
}) {
  final themes = DsThemes(brand);
  return MaterialApp(
    theme: themes.light,
    darkTheme: themes.dark,
    themeMode: mode,
    home: Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: child,
      ),
    ),
  );
}

void setScreen(
  WidgetTester tester, {
  Size size = const Size(320, 640),
  double textScale = 1,
}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
}

Future<void> expectGuidelines(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
  // Estouro de layout vira exceção no teste.
  expect(tester.takeException(), isNull);
}

/// Eventos mandados ao leitor de tela: "focus", "announce"…
List<Map<Object?, Object?>> recordAccessibilityEvents(WidgetTester tester) {
  final events = <Map<Object?, Object?>>[];
  tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<Object?>(
    SystemChannels.accessibility,
    (message) async {
      events.add(message! as Map<Object?, Object?>);
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger
        .setMockDecodedMessageHandler<Object?>(
          SystemChannels.accessibility,
          null,
        ),
  );
  return events;
}
