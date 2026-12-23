import 'dart:async';

import 'package:flutter/material.dart';

import '../form/ds_form_field.dart';
import '../theme/ds_surface.dart';
import '../theme/ds_theme.dart';
import '../tokens/ds_metrics.dart';
import '../tokens/ds_typography.dart';
import 'icon_button.dart';
import 'text_field_type.dart';

export 'text_field_type.dart';

/// Campo de texto. Spec: `docs/components/text-field.md`.
///
/// ```dart
/// DsTextField(
///   label: 'CPF',
///   help: 'Com ou sem pontuação',
///   type: DsTextFieldType.cpf,
///   requiredMessage: 'Informe o CPF',
///   controller: _cpf,
/// )
/// ```
class DsTextField extends DsFormField<String> {
  DsTextField({
    super.key,
    required super.label,
    required this.type,
    super.name,
    super.help,
    super.requiredMessage,
    FormFieldValidator<String>? validator,
    String? initialValue,
    this.controller,
    this.focusNode,
    this.prefix,
    this.suffix,
    this.action,
    this.characterLimit,
    this.readOnly = false,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    super.onSaved,
    super.enabled,
  }) : assert(controller == null || initialValue == null),
       assert(action == null || !type.obscure, 'Senha já tem "Mostrar".'),
       super(
         initialValue: controller?.text ?? initialValue ?? '',
         validator: (value) {
           final over = characterLimit == null
               ? 0
               : (value ?? '').characters.length - characterLimit;
           return over > 0
               ? 'Reduza o texto para até $characterLimit caracteres. '
                     '${_overLimit(over)}'
               : validator?.call(value);
         },
         builder: (state) => (state as _DsTextFieldState)._buildField(),
       );

  final DsTextFieldType type;
  final TextEditingController? controller;
  final FocusNode? focusNode;

  /// Unidade ao lado do valor ("R$", "kg"). Não é lida: ponha também no rótulo.
  final String? prefix;
  final String? suffix;

  /// Botão ao lado do campo: abrir calendário, limpar busca.
  final DsIconButton? action;

  /// Mostra o contador. Passar do limite é erro no envio; nada é cortado.
  final int? characterLimit;

  /// Valor só para leitura: continua focável e copiável.
  final bool readOnly;

  /// Padrão: o do [type].
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  static String _overLimit(int n) => n == 1 ? 'Há 1 a mais.' : 'Há $n a mais.';

  @override
  DsFormFieldState<String> createState() => _DsTextFieldState();
}

class _DsTextFieldState extends DsFormFieldState<String> {
  TextEditingController? _ownController;
  FocusNode? _ownFocus;
  final _headerKey = GlobalKey();
  double _headerHeight = 0;
  bool _edited = false;
  bool _hadFocus = false;
  bool _obscured = true;
  Timer? _counterTimer;
  String? _spokenCounter;
  bool _spokenNearLimit = false;

  /// `widget.initialValue` acompanha o controller a cada rebuild.
  late String _initialText;

  @override
  DsTextField get widget => super.widget as DsTextField;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  FocusNode get errorFocusNode => _focus;

  @override
  void initState() {
    super.initState();
    _initialText = widget.initialValue ?? '';
    if (widget.controller == null) _controller.text = _initialText;
    _controller.addListener(_onControllerChange);
    _focus.addListener(_onFocusChange);
    _spokenCounter = _counterText;
  }

  @override
  void didUpdateWidget(DsTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      (oldWidget.controller ?? _ownController)?.removeListener(
        _onControllerChange,
      );
      if (oldWidget.controller == null) {
        _ownController?.dispose();
        _ownController = null;
      }
      if (widget.controller == null) {
        _ownController = TextEditingController(text: value);
      }
      _controller.addListener(_onControllerChange);
      _initialText = _controller.text;
      setValue(_controller.text);
    }
    if (widget.focusNode != oldWidget.focusNode) {
      (oldWidget.focusNode ?? _ownFocus)?.removeListener(_onFocusChange);
      if (oldWidget.focusNode == null) {
        _ownFocus?.dispose();
        _ownFocus = null;
      }
      _focus.addListener(_onFocusChange);
      _hadFocus = _focus.hasFocus;
    }
  }

  @override
  void dispose() {
    _counterTimer?.cancel();
    _controller.removeListener(_onControllerChange);
    _focus.removeListener(_onFocusChange);
    _ownController?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  void _onControllerChange() {
    if (_controller.text == value) return;
    _edited = true;
    didChange(_controller.text);
    if (widget.characterLimit != null) _scheduleCounter();
  }

  void _onFocusChange() {
    final has = _focus.hasFocus;
    if (_hadFocus && !has && _edited) {
      validate();
    }
    _hadFocus = has;
    setState(() {});
  }

  /// Formata antes de validar. Vale também no envio com o campo ainda focado,
  /// para o app receber sempre o mesmo formato.
  @override
  bool validate() {
    final format = widget.type.format;
    if (format != null) {
      final formatted = format(_controller.text);
      if (formatted != _controller.text) _controller.text = formatted;
    }
    _edited = false;
    return super.validate();
  }

  @override
  void reset() {
    super.reset();
    setValue(_initialText);
    _controller.text = _initialText;
    _edited = false;
    _counterTimer?.cancel();
    _updateSpokenCounter();
  }

  String? get _counterText {
    final limit = widget.characterLimit;
    if (limit == null) return null;
    final used = (value ?? '').characters.length;
    return used <= limit
        ? '$used de $limit caracteres'
        : '${used - limit} ${used - limit == 1 ? 'caractere' : 'caracteres'} '
              'acima do limite';
  }

  /// O contador lido espera a pessoa parar de digitar.
  void _scheduleCounter() {
    _counterTimer?.cancel();
    _counterTimer = Timer(const Duration(seconds: 1), () {
      if (mounted) setState(_updateSpokenCounter);
    });
  }

  /// Texto e região viva mudam juntos: o iOS anuncia quando a região surge.
  void _updateSpokenCounter() {
    final limit = widget.characterLimit;
    _spokenCounter = _counterText;
    _spokenNearLimit =
        limit != null && (value ?? '').characters.length >= limit - 20;
  }

  /// Altura do rótulo e do erro, reservada ao rolar com o teclado aberto.
  void _measureHeader() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final height = _headerKey.currentContext?.size?.height;
      if (mounted && height != null && (height - _headerHeight).abs() > 0.5) {
        setState(() => _headerHeight = height);
      }
    });
  }

  Widget _buildField() {
    _measureHeader();
    final ds = DsTheme.of(context);
    final type = widget.type;
    final c = ds.colors;
    final limit = widget.characterLimit;
    final over = limit != null && (value ?? '').characters.length > limit;

    final border = OutlineInputBorder(
      borderRadius: ds.radiusControl,
      borderSide: BorderSide(
        color: hasError
            ? c.statusDanger
            : widget.readOnly
            ? c.borderSubtle
            : c.borderControl,
        width: hasError ? 2 : 1,
      ),
    );

    Widget? affix(String? text, {required bool start}) => text == null
        ? null
        : ExcludeSemantics(
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                start: start ? DsSpace.s3 : DsSpace.s2,
                end: start ? DsSpace.s2 : DsSpace.s3,
              ),
              child: Text(
                text,
                style: ds.text.base.copyWith(color: c.textSecondary),
              ),
            ),
          );

    final input = DsFocusRing(
      visible: _focus.hasFocus,
      radius: ds.brand.radiusControl,
      // Um nó só: nome, erro, ajuda, valor e estado.
      child: MergeSemantics(
        key: semanticsKey,
        child: Semantics(
          label: accessibleName,
          child: TextField(
            controller: _controller,
            focusNode: _focus,
            enabled: widget.enabled,
            readOnly: widget.readOnly,
            obscureText: type.obscure && _obscured,
            keyboardType: type.keyboardType,
            textCapitalization: type.capitalization,
            autocorrect: type.autocorrect,
            enableSuggestions: type.suggestions,
            textInputAction: widget.textInputAction ?? type.action,
            // Sem dica, o sistema não tenta adivinhar o dado.
            autofillHints: type.autofillHints.isEmpty
                ? null
                : type.autofillHints,
            minLines: type.multiline ? 4 : null,
            maxLines: type.multiline ? null : 1,
            onChanged: widget.onChanged,
            onSubmitted: widget.onSubmitted,
            style: ds.text.base.copyWith(color: c.textPrimary),
            scrollPadding: EdgeInsets.fromLTRB(
              DsSpace.s4,
              _headerHeight + DsSpace.s6,
              DsSpace.s4,
              DsSpace.s6,
            ),
            decoration: InputDecoration(
              isDense: true,
              filled: true,
              fillColor: widget.readOnly ? c.bgMuted : c.bgSurface,
              hoverColor: const Color(0x00000000),
              contentPadding: const EdgeInsets.all(DsSpace.s3),
              prefixIcon: affix(widget.prefix, start: true),
              prefixIconConstraints: const BoxConstraints(),
              suffixIcon: affix(widget.suffix, start: false),
              suffixIconConstraints: const BoxConstraints(),
              border: border,
              enabledBorder: border,
              focusedBorder: border,
              disabledBorder: border,
            ),
          ),
        ),
      ),
    );

    return Opacity(
      opacity: widget.enabled ? 1 : 0.5,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: DsSpace.s2,
        children: [
          DsFieldHeader(
            key: _headerKey,
            field: this,
            onTapLabel: widget.enabled ? _focus.requestFocus : null,
          ),
          if (type.obscure)
            Row(
              spacing: DsSpace.s2,
              children: [
                Expanded(child: input),
                DsIconButton(
                  icon: _obscured
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  label: 'Mostrar senha',
                  pressed: !_obscured,
                  onPressed: widget.enabled
                      ? () => setState(() => _obscured = !_obscured)
                      : null,
                ),
              ],
            )
          else if (widget.action != null)
            Row(
              spacing: DsSpace.s2,
              children: [
                Expanded(child: input),
                widget.action!,
              ],
            )
          else
            input,
          if (limit != null)
            Semantics(
              container: true,
              // Só é anunciado perto do fim, e com a digitação parada.
              liveRegion: _spokenNearLimit,
              label: _spokenCounter,
              child: ExcludeSemantics(
                child: Text(
                  _counterText!,
                  style: ds.text.sm.tabular.copyWith(
                    color: over ? c.statusDangerText : c.textSecondary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
