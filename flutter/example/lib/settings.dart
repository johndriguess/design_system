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
        DsRadioGroup(
          label: 'Tema',
          options: const [
            DsOption(ThemeMode.system, 'Do aparelho'),
            DsOption(ThemeMode.light, 'Claro'),
            DsOption(ThemeMode.dark, 'Escuro'),
          ],
          initialValue: s.mode,
          onChanged: (v) => set(mode: v),
        ),
        DsRadioGroup(
          label: 'Marca',
          options: const [DsOption(false, 'Padrão'), DsOption(true, 'Marca B')],
          initialValue: s.brandB,
          onChanged: (v) => set(brandB: v),
        ),
        DsRadioGroup(
          label: 'Tamanho do texto',
          options: const [
            DsOption(0.0, 'Do aparelho'),
            DsOption(1.0, '100%'),
            DsOption(1.5, '150%'),
            DsOption(2.0, '200%'),
          ],
          initialValue: s.textScale ?? 0.0,
          onChanged: (v) => set(textScale: () => v == 0 ? null : v),
        ),
        DsSwitch(
          label: 'Alto contraste',
          description: 'Desligado, segue o ajuste do aparelho',
          value: s.highContrast,
          onChanged: (v) => set(highContrast: v),
        ),
      ],
    );
  }
}
