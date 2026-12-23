import 'dart:async';

import 'package:flutter/material.dart';

/// Interno. Texto visível que o leitor diz quando **surge ou muda**, e só aí.
///
/// Um nó vivo é falado toda vez que entra na árvore de leitura, inclusive ao
/// voltar de outra tela, por cima do nome dela. Por isso ele só fica vivo
/// durante [window].
class DsSpoken extends StatefulWidget {
  const DsSpoken({
    super.key,
    required this.text,
    this.enabled = true,
    this.onMount = false,
    this.child,
  });

  static const window = Duration(seconds: 1);

  final String? text;
  final bool enabled;

  /// Fala também ao ser montado: aviso que surge depois de uma ação.
  final bool onMount;

  /// O mesmo texto, à vista. Fica fora da leitura.
  final Widget? child;

  @override
  State<DsSpoken> createState() => _DsSpokenState();
}

class _DsSpokenState extends State<DsSpoken> {
  Timer? _timer;
  bool _live = false;

  @override
  void initState() {
    super.initState();
    if (widget.onMount) _speak();
  }

  @override
  void didUpdateWidget(DsSpoken old) {
    super.didUpdateWidget(old);
    if (old.text != widget.text || old.enabled != widget.enabled) _speak();
  }

  void _speak() {
    _timer?.cancel();
    _live = widget.enabled && widget.text != null;
    if (_live) {
      _timer = Timer(DsSpoken.window, () => setState(() => _live = false));
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: _live,
    label: widget.text,
    child: widget.child == null ? null : ExcludeSemantics(child: widget.child),
  );
}
