import 'package:flutter/material.dart';

import '../form/ds_form_field.dart';
import '../form/option_row.dart';
import '../tokens/ds_metrics.dart';
import 'checkbox.dart' show DsGroupLegend;

/// Exatamente uma entre 2 e 5 opções visíveis. Spec:
/// `docs/components/checkbox-radio.md`.
///
/// Teclado, setas e semântica vêm do `RadioGroup` do Flutter.
class DsRadioGroup<T extends Object> extends DsFormField<T> {
  DsRadioGroup({
    super.key,
    required super.label,
    required this.options,
    super.name,
    super.help,
    super.requiredMessage,
    super.validator,
    super.initialValue,
    this.onChanged,
    super.onSaved,
    super.enabled,
  }) : assert(options.length > 1),
       super(
         builder: (state) => (state as _DsRadioGroupState<T>)._buildField(),
       );

  final List<DsOption<T>> options;
  final ValueChanged<T>? onChanged;

  @override
  DsFormFieldState<T> createState() => _DsRadioGroupState<T>();
}

class _DsRadioGroupState<T extends Object> extends DsChoiceFieldState<T> {
  final Map<T, FocusNode> _nodes = {};

  @override
  DsRadioGroup<T> get widget => super.widget as DsRadioGroup<T>;

  FocusNode _node(T option) => _nodes.putIfAbsent(option, FocusNode.new);

  @override
  FocusNode get errorFocusNode => _node(value ?? widget.options.first.value);

  @override
  void dispose() {
    for (final n in _nodes.values) {
      n.dispose();
    }
    super.dispose();
  }

  Widget _buildField() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      DsGroupLegend(field: this),
      const SizedBox(height: DsSpace.s1),
      RadioGroup<T>(
        groupValue: value,
        onChanged: (v) {
          if (v == null) return;
          didChange(v);
          widget.onChanged?.call(v);
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final o in widget.options)
              MergeSemantics(
                child: Builder(
                  builder: (context) => RawRadio<T>(
                    value: o.value,
                    enabled: widget.enabled,
                    toggleable: false,
                    autofocus: false,
                    focusNode: _node(o.value),
                    mouseCursor: WidgetStateMouseCursor.clickable,
                    groupRegistry: RadioGroup.maybeOf<T>(context),
                    builder: (context, state) => DsOptionRow(
                      indicator: DsCheckMark(
                        checked: o.value == value,
                        round: true,
                        error: hasError,
                      ),
                      label: o.label,
                      description: o.description,
                      enabled: widget.enabled,
                      focused: state.states.contains(WidgetState.focused),
                      pressed: state.states.contains(WidgetState.pressed),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ],
  );
}
