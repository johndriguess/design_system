import 'package:flutter/widgets.dart';

import '../tokens/ds_metrics.dart';

/// Estado visual entregue ao [DsPressable.builder].
typedef DsPressState = ({bool pressed, bool hovered, bool focused});

/// Base interna dos controles acionáveis: toque, teclado, foco e área mínima.
///
/// - Aciona ao soltar; arrastar o dedo para fora cancela.
/// - Área de toque de 48x48 mesmo com visual menor (NBR 17060, 5.1.2.13).
/// - [busy] mantém o foco e ignora o acionamento.
class DsPressable extends StatefulWidget {
  const DsPressable({
    super.key,
    required this.onPressed,
    required this.builder,
    this.busy = false,
    this.focusNode,
    this.autofocus = false,
  });

  /// `null` desabilita: sem foco e sem acionamento.
  final VoidCallback? onPressed;
  final bool busy;
  final FocusNode? focusNode;
  final bool autofocus;
  final Widget Function(BuildContext context, DsPressState state) builder;

  @override
  State<DsPressable> createState() => _DsPressableState();
}

class _DsPressableState extends State<DsPressable> {
  bool _pressed = false;
  bool _hovered = false;
  bool _focused = false;

  bool get _enabled => widget.onPressed != null;
  bool get _active => _enabled && !widget.busy;

  void _activate() {
    if (!_active) return;
    Feedback.forTap(context);
    widget.onPressed!();
  }

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    assert(
      context.getElementForInheritedWidgetOfExactType<_InsidePressable>() ==
          null,
      'Controle dentro de controle: o leitor de tela não alcança o de dentro. '
      'Num DsCard.tappable, use DsCard com actions.',
    );
    return FocusableActionDetector(
      enabled: _enabled,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      mouseCursor: _active ? SystemMouseCursors.click : MouseCursor.defer,
      onShowFocusHighlight: (v) => setState(() => _focused = v),
      onShowHoverHighlight: (v) => setState(() => _hovered = v),
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) => _activate(),
        ),
        ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
          onInvoke: (_) => _activate(),
        ),
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _active ? _activate : null,
        onTapDown: _active ? (_) => _setPressed(true) : null,
        onTapUp: _active ? (_) => _setPressed(false) : null,
        onTapCancel: _active ? () => _setPressed(false) : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: DsSize.touchTarget,
            minHeight: DsSize.touchTarget,
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: _InsidePressable(
              child: widget.builder(context, (
                pressed: _pressed && _active,
                hovered: _hovered && _active,
                focused: _focused,
              )),
            ),
          ),
        ),
      ),
    );
  }
}

class _InsidePressable extends InheritedWidget {
  const _InsidePressable({required super.child});

  @override
  bool updateShouldNotify(_InsidePressable oldWidget) => false;
}
