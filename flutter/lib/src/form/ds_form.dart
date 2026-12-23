import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tokens/ds_metrics.dart';
import 'ds_form_field.dart';

/// Formulário em coluna única. Spec: `docs/components/form.md`.
///
/// ```dart
/// final _form = GlobalKey<DsFormState>();
///
/// DsForm(
///   key: _form,
///   children: [
///     DsTextField(label: 'CPF', type: DsTextFieldType.cpf, …),
///     DsButton(
///       label: 'Salvar cadastro',
///       variant: DsButtonVariant.primary,
///       onPressed: () {
///         if (_form.currentState!.submit()) salvar();
///       },
///     ),
///   ],
/// )
/// ```
///
/// Ponha dentro de `SingleChildScrollView`. Em `ListView`, campo fora da tela
/// não existe e escaparia da validação.
class DsForm extends StatefulWidget {
  const DsForm({super.key, required this.children});

  /// Um por linha (NBR 17060, 5.1.1.12).
  final List<Widget> children;

  static DsFormState? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_DsFormScope>()?.state;

  @override
  State<DsForm> createState() => DsFormState();
}

class DsFormState extends State<DsForm> {
  final Set<DsFormFieldState<Object?>> _fields = {};

  /// Chamados pelos campos.
  void register(DsFormFieldState<Object?> field) => _fields.add(field);
  void unregister(DsFormFieldState<Object?> field) => _fields.remove(field);

  /// Campos na ordem da tela, não na de criação: um campo condicional se
  /// registra por último mesmo aparecendo no meio.
  List<DsFormFieldState<Object?>> get _ordered {
    Offset position(DsFormFieldState<Object?> f) =>
        (f.context.findRenderObject()! as RenderBox).localToGlobal(Offset.zero);
    return _fields.toList()..sort((a, b) {
      final (pa, pb) = (position(a), position(b));
      final y = pa.dy.compareTo(pb.dy);
      return y != 0 ? y : pa.dx.compareTo(pb.dx);
    });
  }

  /// Valida todos os campos. Com erro, leva o foco ao primeiro deles e devolve
  /// `false`; nada do que foi digitado se perde (5.1.2.15).
  ///
  /// Não usa `Form.validate`, que anunciaria o erro além do foco.
  bool submit() {
    final invalid = [
      for (final f in _ordered)
        if (!f.validate()) f,
    ];
    if (invalid.isNotEmpty) {
      invalid.first.reveal();
      return false;
    }
    for (final f in _fields) {
      f.save();
    }
    TextInput.finishAutofillContext();
    return true;
  }

  /// Mostra erros vindos do servidor, pelo `name` do campo, e foca o primeiro.
  /// Cada um some quando a pessoa corrige o campo, ou no próximo [submit].
  void showErrors(Map<String, String> errors) {
    final targets = [
      for (final f in _ordered)
        if (errors.containsKey(f.widget.name)) f,
    ];
    assert(
      targets.length == errors.length,
      'Nenhum campo com um destes names: ${errors.keys.join(', ')}',
    );
    for (final f in targets) {
      f.showError(errors[f.widget.name]!);
    }
    if (targets.isNotEmpty) targets.first.reveal();
  }

  /// Volta todos os campos ao valor inicial.
  void reset() {
    for (final f in _fields) {
      f.reset();
    }
  }

  @override
  Widget build(BuildContext context) => _DsFormScope(
    state: this,
    // Toque numa área vazia fecha o teclado: o numérico do iOS não tem tecla
    // para isso. Só toque, para rolar a tela não fechar.
    child: GestureDetector(
      behavior: HitTestBehavior.translucent,
      excludeFromSemantics: true,
      onTap: () => FocusScope.of(context).unfocus(),
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: DsSpace.s6,
          children: widget.children,
        ),
      ),
    ),
  );
}

class _DsFormScope extends InheritedWidget {
  const _DsFormScope({required this.state, required super.child});

  final DsFormState state;

  @override
  bool updateShouldNotify(_DsFormScope oldWidget) => state != oldWidget.state;
}
