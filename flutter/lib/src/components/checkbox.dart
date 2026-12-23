import 'package:flutter/material.dart';

import '../form/ds_form_field.dart';
import '../form/option_row.dart';
import '../tokens/ds_metrics.dart';
import 'pressable.dart';

/// Opção independente ou aceite, aplicada ao enviar. Spec:
/// `docs/components/checkbox-radio.md`.
class DsCheckbox extends DsFormField<bool> {
  DsCheckbox({
    super.key,
    required super.label,
    this.description,
    super.name,
    super.requiredMessage,
    super.validator,
    bool super.initialValue = false,
    this.onChanged,
    super.onSaved,
    super.enabled,
  }) : super(builder: (state) => (state as _DsCheckboxState)._buildField());

  final String? description;
  final ValueChanged<bool>? onChanged;

  @override
  DsFormFieldState<bool> createState() => _DsCheckboxState();
}

class _DsCheckboxState extends DsChoiceFieldState<bool> {
  @override
  final FocusNode errorFocusNode = FocusNode();

  @override
  DsCheckbox get widget => super.widget as DsCheckbox;

  @override
  void dispose() {
    errorFocusNode.dispose();
    super.dispose();
  }

  Widget _buildField() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (hasError) ExcludeSemantics(child: DsErrorText(errorText!)),
      _CheckRow(
        semanticsKey: semanticsKey,
        focusNode: errorFocusNode,
        name: accessibleName,
        label: widget.label,
        description: widget.description,
        required: widget.requiredMessage != null,
        checked: value ?? false,
        error: hasError,
        onPressed: widget.enabled
            ? () {
                didChange(!(value ?? false));
                widget.onChanged?.call(value!);
              }
            : null,
      ),
    ],
  );
}

/// Zero ou mais opções de uma lista curta (até umas 10).
class DsCheckboxGroup<T> extends DsFormField<Set<T>> {
  DsCheckboxGroup({
    super.key,
    required super.label,
    required this.options,
    super.name,
    super.help,
    super.requiredMessage,
    super.validator,
    Set<T>? initialValue,
    this.onChanged,
    super.onSaved,
    super.enabled,
  }) : super(
         initialValue: initialValue ?? const {},
         builder: (state) => (state as _DsCheckboxGroupState<T>)._buildField(),
       );

  final List<DsOption<T>> options;
  final ValueChanged<Set<T>>? onChanged;

  @override
  DsFormFieldState<Set<T>> createState() => _DsCheckboxGroupState<T>();
}

class _DsCheckboxGroupState<T> extends DsChoiceFieldState<Set<T>> {
  /// O primeiro item recebe o foco de teclado quando há erro.
  @override
  final FocusNode errorFocusNode = FocusNode();

  @override
  DsCheckboxGroup<T> get widget => super.widget as DsCheckboxGroup<T>;

  @override
  void dispose() {
    errorFocusNode.dispose();
    super.dispose();
  }

  void _toggle(T option) {
    final next = {...?value};
    if (!next.remove(option)) next.add(option);
    didChange(next);
    widget.onChanged?.call(next);
  }

  Widget _buildField() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      DsGroupLegend(field: this),
      const SizedBox(height: DsSpace.s1),
      for (final (i, o) in widget.options.indexed)
        _CheckRow(
          focusNode: i == 0 ? errorFocusNode : null,
          name: o.label,
          label: o.label,
          description: o.description,
          checked: value?.contains(o.value) ?? false,
          error: hasError,
          onPressed: widget.enabled ? () => _toggle(o.value) : null,
        ),
    ],
  );
}

/// Legenda de grupo: um nó com rótulo, ajuda e erro, lido antes das opções.
class DsGroupLegend extends StatelessWidget {
  const DsGroupLegend({super.key, required this.field});

  final DsFormFieldState<Object?> field;

  @override
  Widget build(BuildContext context) => Semantics(
    key: field.semanticsKey,
    container: true,
    label: [field.accessibleName, ?field.widget.help].join('. '),
    child: DsFieldHeader(field: field, excludeHelp: true),
  );
}

class _CheckRow extends StatelessWidget {
  const _CheckRow({
    this.semanticsKey,
    this.focusNode,
    required this.name,
    required this.label,
    this.description,
    this.required = false,
    required this.checked,
    required this.error,
    required this.onPressed,
  });

  final Key? semanticsKey;
  final FocusNode? focusNode;
  final String name;
  final String label;
  final String? description;
  final bool required;
  final bool checked;
  final bool error;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    key: semanticsKey,
    container: true,
    checked: checked,
    enabled: onPressed != null,
    label: [name, ?description].join('. '),
    child: DsPressable(
      onPressed: onPressed,
      focusNode: focusNode,
      builder: (context, state) => ExcludeSemantics(
        child: DsOptionRow(
          indicator: DsCheckMark(checked: checked, round: false, error: error),
          label: label,
          description: description,
          required: required,
          enabled: onPressed != null,
          focused: state.focused,
          pressed: state.pressed,
        ),
      ),
    ),
  );
}
