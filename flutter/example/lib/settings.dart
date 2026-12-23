import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import 'pages.dart';

@immutable
class Settings {
  const Settings({
    this.mode = ThemeMode.system,
    this.brandB = false,
    this.highContrast = false,
    this.textScale,
  });

  final ThemeMode mode;
  final bool brandB;
  final bool highContrast;

  /// `null` usa o tamanho de texto do aparelho.
  final double? textScale;
}

class SettingsScope extends InheritedNotifier<ValueNotifier<Settings>> {
  const SettingsScope({
    super.key,
    required super.notifier,
    required super.child,
  });

  static ValueNotifier<Settings> of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SettingsScope>()!.notifier!;
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final n = SettingsScope.of(context);
    final s = n.value;
    void set({
      ThemeMode? mode,
      bool? brandB,
      bool? highContrast,
      double? Function()? textScale,
    }) => n.value = Settings(
      mode: mode ?? s.mode,
      brandB: brandB ?? s.brandB,
      highContrast: highContrast ?? s.highContrast,
      textScale: textScale == null ? s.textScale : textScale(),
    );

    return DemoPage(
      title: 'Ajustes',
      children: [
        _Choice(
          title: 'Tema',
          options: {
            'Do aparelho': ThemeMode.system,
            'Claro': ThemeMode.light,
            'Escuro': ThemeMode.dark,
          },
          value: s.mode,
          onChanged: (v) => set(mode: v),
        ),
        _Choice(
          title: 'Marca',
          options: const {'Padrão': false, 'Marca B': true},
          value: s.brandB,
          onChanged: (v) => set(brandB: v),
        ),
        _Choice(
          title: 'Alto contraste',
          options: const {'Do aparelho': false, 'Sempre': true},
          value: s.highContrast,
          onChanged: (v) => set(highContrast: v),
        ),
        _Choice<double?>(
          title: 'Tamanho do texto',
          options: const {
            'Do aparelho': null,
            '100%': 1,
            '150%': 1.5,
            '200%': 2,
          },
          value: s.textScale,
          onChanged: (v) => set(textScale: () => v),
        ),
      ],
    );
  }
}

/// Escolha única provisória, até o Radio do lote de formulários. O item
/// marcado leva ícone, não só cor (NBR 17060, 5.1.1.18).
class _Choice<T> extends StatelessWidget {
  const _Choice({
    required this.title,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final Map<String, T> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => DemoSection(
    title: title,
    children: [
      for (final MapEntry(:key, value: option) in options.entries)
        DsButton(
          label: key,
          semanticContext: option == value ? 'selecionado' : null,
          icon: option == value ? Icons.check : null,
          onPressed: () => onChanged(option),
        ),
    ],
  );
}
