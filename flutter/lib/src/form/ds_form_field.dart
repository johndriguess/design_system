import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../theme/ds_theme.dart';
import '../tokens/ds_metrics.dart';
import '../tokens/ds_typography.dart';
import 'ds_form.dart';

/// Uma opção de seleção, rádio ou grupo de checkbox.
@immutable
class DsOption<T> {
  const DsOption(this.value, this.label, {this.description});

  final T value;
  final String label;
  final String? description;
}

/// Base de todos os campos: rótulo, ajuda, erro e regras de validação.
///
/// Valida no envio e, depois, ao sair do campo editado. Nunca enquanto a pessoa
/// digita.
abstract class DsFormField<T> extends FormField<T> {
  DsFormField({
    super.key,
    required this.label,
    this.name,
    this.help,
    this.requiredMessage,
    super.initialValue,
    super.onSaved,
    super.enabled,
    FormFieldValidator<T>? validator,
    required super.builder,
  }) : super(
         autovalidateMode: AutovalidateMode.disabled,
         validator: (value) => requiredMessage != null && _isEmpty(value)
             ? requiredMessage
             : validator?.call(value),
       );

  /// Sempre visível. Substantivo curto: "CPF", "Data de nascimento".
  final String label;

  /// Identifica o campo em `DsFormState.showErrors`.
  final String? name;

  /// Formato esperado, exemplo ou restrição (NBR 17060, 5.1.1.14).
  final String? help;

  /// Torna o campo obrigatório. É a mensagem quando ele fica vazio, dizendo o
  /// que fazer: "Informe o CPF".
  final String? requiredMessage;

  static bool _isEmpty(Object? value) => switch (value) {
    null || false => true,
    final String s => s.trim().isEmpty,
    final Iterable<Object?> i => i.isEmpty,
    _ => false,
  };

  @override
  DsFormFieldState<T> createState();
}

abstract class DsFormFieldState<T> extends FormFieldState<T> {
  DsFormState? _form;
  String? _shownError;

  /// Vai no widget que cria o nó lido pelo leitor de tela.
  final semanticsKey = GlobalKey();

  @override
  DsFormField<T> get widget => super.widget as DsFormField<T>;

  @override
  String? get errorText => _shownError ?? super.errorText;

  @override
  bool get hasError => errorText != null;

  /// Nome lido: rótulo, obrigatório e erro. Android e iOS não recebem os
  /// estados "obrigatório" e "inválido" do Flutter, por isso vão no texto.
  String get accessibleName => [
    widget.requiredMessage == null
        ? widget.label
        : '${widget.label} (obrigatório)',
    if (hasError) 'Erro: $errorText',
  ].join('. ');

  /// Nó de teclado que recebe o foco quando há erro.
  FocusNode get errorFocusNode;

  void showError(String message) => setState(() => _shownError = message);

  @override
  bool validate() {
    _shownError = null;
    return super.validate();
  }

  @override
  void reset() {
    _shownError = null;
    super.reset();
  }

  /// Rola até o campo inteiro, com rótulo e erro, e leva o foco do teclado e do
  /// leitor de tela.
  void reveal() {
    // Só depois do frame a mensagem de erro existe na tela e no nome lido.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      errorFocusNode.requestFocus();
      Scrollable.ensureVisible(
        context,
        duration: DsMotion.of(context, DsMotion.base),
        curve: DsMotion.standard,
      );
      focusSemantics();
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void focusSemantics() => semanticsKey.currentContext
      ?.findRenderObject()
      ?.sendSemanticsEvent(const FocusSemanticEvent());

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final form = DsForm.maybeOf(context);
    if (form != _form) {
      _form?.unregister(this);
      _form = form?..register(this);
    }
  }

  @override
  void dispose() {
    _form?.unregister(this);
    super.dispose();
  }
}

/// Estado dos campos de escolha: o erro é revisto na própria mudança, porque
/// o toque numa opção não tem "sair do campo".
abstract class DsChoiceFieldState<T> extends DsFormFieldState<T> {
  @override
  void didChange(T? value) {
    super.didChange(value);
    if (hasError) validate();
  }

  @override
  void didUpdateWidget(DsFormField<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialValue != oldWidget.initialValue) {
      setValue(widget.initialValue);
    }
  }
}

/// Rótulo, ajuda e erro acima do controle, nesta ordem (5.1.1.11).
///
/// Rótulo e erro ficam fora da leitura: já estão no nome do controle.
class DsFieldHeader extends StatelessWidget {
  const DsFieldHeader({
    super.key,
    required this.field,
    this.onTapLabel,
    this.excludeHelp = false,
  });

  final DsFormFieldState<Object?> field;
  final VoidCallback? onTapLabel;

  /// Nos grupos, a ajuda é lida junto com a legenda.
  final bool excludeHelp;

  @override
  Widget build(BuildContext context) {
    final ds = DsTheme.of(context);
    final w = field.widget;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: DsSpace.s1,
      children: [
        ExcludeSemantics(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTapLabel,
            child: DsLabelText(
              w.label,
              required: w.requiredMessage != null,
              style: ds.text.base.medium,
            ),
          ),
        ),
        if (w.help != null)
          Semantics(
            container: true,
            child: ExcludeSemantics(
              excluding: excludeHelp,
              child: Text(
                w.help!,
                style: ds.text.sm.copyWith(color: ds.colors.textSecondary),
              ),
            ),
          ),
        if (field.hasError)
          ExcludeSemantics(child: DsErrorText(field.errorText!)),
      ],
    );
  }
}

/// Rótulo com o marcador "(obrigatório)" em texto. Asterisco não basta.
class DsLabelText extends StatelessWidget {
  const DsLabelText(
    this.text, {
    super.key,
    required this.required,
    required this.style,
  });

  final String text;
  final bool required;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final c = DsTheme.of(context).colors;
    return Text.rich(
      TextSpan(
        text: text,
        children: [
          if (required)
            TextSpan(
              text: ' (obrigatório)',
              style: TextStyle(
                color: c.textSecondary,
                fontWeight: FontWeight.w400,
              ),
            ),
        ],
      ),
      style: style.copyWith(color: c.textPrimary),
    );
  }
}

/// Mensagem de erro com ícone: a cor nunca é o único sinal (5.1.1.18).
class DsErrorText extends StatelessWidget {
  const DsErrorText(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final ds = DsTheme.of(context);
    final color = ds.colors.statusDangerText;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: DsSpace.s1,
      children: [
        Icon(
          Icons.error_outline,
          size: DsSize.iconMd,
          applyTextScaling: true,
          color: color,
        ),
        Expanded(
          child: Text(message, style: ds.text.sm.medium.copyWith(color: color)),
        ),
      ],
    );
  }
}
