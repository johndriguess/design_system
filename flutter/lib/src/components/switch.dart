import 'package:flutter/material.dart';

import '../form/ds_form.dart';
import '../form/ds_form_field.dart';
import '../form/option_row.dart';
import '../theme/ds_theme.dart';
import '../tokens/ds_metrics.dart';
import 'pressable.dart';

/// Configuração com efeito **imediato**. Spec: `docs/components/switch.md`.
///
/// Dentro de `DsForm` é proibido: ali o valor só vale ao enviar, então use
/// `DsCheckbox`.
class DsSwitch extends StatelessWidget {
  const DsSwitch({
    super.key,
    required this.label,
    this.description,
    required this.value,
    required this.onChanged,
    this.saving = false,
    this.error,
  });

  /// A configuração, nunca o estado: "Notificações por e-mail".
  final String label;
  final String? description;
  final bool value;

  /// `null` desabilita.
  final ValueChanged<bool>? onChanged;

  /// Salvando no servidor: ignora novos toques.
  final bool saving;

  /// Falha ao salvar. Volte [value] ao anterior e diga o que fazer.
  final String? error;

  @override
  Widget build(BuildContext context) {
    assert(
      DsForm.maybeOf(context) == null,
      'DsSwitch tem efeito imediato. Dentro de DsForm, use DsCheckbox.',
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          container: true,
          toggled: value,
          enabled: onChanged != null && !saving,
          label: dsSentences([label, description, if (saving) 'Salvando']),
          child: DsPressable(
            onPressed: onChanged == null ? null : () => onChanged!(!value),
            busy: saving,
            builder: (context, state) => ExcludeSemantics(
              child: DsOptionRow(
                indicator: _Track(on: value),
                label: label,
                description: description,
                enabled: onChanged != null,
                focused: state.focused,
                pressed: state.pressed,
              ),
            ),
          ),
        ),
        Semantics(
          container: true,
          liveRegion: true,
          label: error == null ? null : 'Erro: $error',
          child: error == null
              ? null
              : ExcludeSemantics(child: DsErrorText(error!)),
        ),
      ],
    );
  }
}

class _Track extends StatelessWidget {
  const _Track({required this.on});

  final bool on;

  @override
  Widget build(BuildContext context) {
    final c = DsTheme.of(context).colors;
    final height = MediaQuery.textScalerOf(context).scale(DsSize.iconLg);
    final duration = DsMotion.of(context, DsMotion.fast);
    return AnimatedContainer(
      duration: duration,
      width: height * 1.75,
      height: height,
      padding: EdgeInsets.all(height / 6 - 2),
      decoration: BoxDecoration(
        color: on ? c.accent : c.bgSurface,
        border: Border.all(width: 2, color: on ? c.accent : c.borderControl),
        borderRadius: BorderRadius.circular(height / 2),
      ),
      // A posição da alça mostra o estado sem depender da cor.
      child: AnimatedAlign(
        duration: duration,
        curve: DsMotion.standard,
        alignment: on
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: AspectRatio(
          aspectRatio: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: on ? c.onAccent : c.borderControl,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}
