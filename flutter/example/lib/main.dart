import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'brand_b.dart';
import 'pages.dart';
import 'settings.dart';

void main() => runApp(const KitchenSink());

class KitchenSink extends StatefulWidget {
  const KitchenSink({super.key, this.initial = const Settings()});

  final Settings initial;

  @override
  State<KitchenSink> createState() => _KitchenSinkState();
}

class _KitchenSinkState extends State<KitchenSink> {
  late final settings = ValueNotifier(widget.initial);
  final _default = DsThemes();
  final _b = DsThemes(brandB);

  @override
  void dispose() {
    settings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: settings,
    builder: (context, s, _) {
      final themes = s.brandB ? _b : _default;
      return SettingsScope(
        notifier: settings,
        child: MaterialApp(
          title: 'Design system',
          // Idioma declarado para o leitor de tela (NBR 17060, 5.1.1.24).
          locale: const Locale('pt', 'BR'),
          supportedLocales: const [Locale('pt', 'BR')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          themeMode: s.mode,
          theme: s.highContrast ? themes.highContrastLight : themes.light,
          darkTheme: s.highContrast ? themes.highContrastDark : themes.dark,
          highContrastTheme: themes.highContrastLight,
          highContrastDarkTheme: themes.highContrastDark,
          builder: (context, child) => s.textScale == null
              ? child!
              : MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(textScaler: TextScaler.linear(s.textScale!)),
                  child: child!,
                ),
          home: const HomePage(),
        ),
      );
    },
  );
}
