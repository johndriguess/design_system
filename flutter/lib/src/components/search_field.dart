import 'dart:async';

import 'package:flutter/material.dart';

import 'icon_button.dart';
import 'text_field.dart';

/// Busca que filtra a lista abaixo dela. Spec: `docs/components/list.md`.
class DsSearchField extends StatefulWidget {
  const DsSearchField({
    super.key,
    required this.label,
    this.help,
    this.initialValue = '',
    required this.onSearch,
  });

  /// "Buscar fatura".
  final String label;

  /// O que dá para buscar: "Número ou nome do cliente".
  final String? help;
  final String initialValue;

  /// Chamado quando a pessoa para de digitar, e na hora com a tecla "Buscar".
  /// Assim a contagem de resultados não é dita a cada letra.
  final ValueChanged<String> onSearch;

  static const pause = Duration(milliseconds: 600);

  @override
  State<DsSearchField> createState() => _DsSearchFieldState();
}

class _DsSearchFieldState extends State<DsSearchField> {
  late final _controller = TextEditingController(text: widget.initialValue);
  late String _sent = widget.initialValue.trim();
  final _focus = FocusNode();
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _send() {
    _timer?.cancel();
    final text = _controller.text.trim();
    if (text == _sent) return;
    _sent = text;
    widget.onSearch(text);
  }

  @override
  Widget build(BuildContext context) => DsTextField(
    label: widget.label,
    help: widget.help,
    type: DsTextFieldType.search,
    controller: _controller,
    focusNode: _focus,
    onChanged: (_) {
      setState(() {});
      _timer?.cancel();
      _timer = Timer(DsSearchField.pause, _send);
    },
    onSubmitted: (_) => _send(),
    // Sempre no lugar: se sumisse ao limpar, o leitor perderia o foco.
    action: DsIconButton(
      icon: Icons.close,
      label: 'Limpar busca',
      onPressed: _controller.text.isEmpty
          ? null
          : () {
              setState(_controller.clear);
              _focus.requestFocus();
              _send();
            },
    ),
  );
}

const _accents = {
  'á': 'a', 'à': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a', 'é': 'e', 'è': 'e', //
  'ê': 'e', 'ë': 'e', 'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i', 'ó': 'o',
  'ò': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o', 'ú': 'u', 'ù': 'u', 'û': 'u',
  'ü': 'u', 'ç': 'c', 'ñ': 'n',
};
final _accented = RegExp('[${_accents.keys.join()}]');

/// Minúsculas e sem acento, para comparar: "São João" vira "sao joao".
String dsFold(String text) =>
    text.toLowerCase().replaceAllMapped(_accented, (m) => _accents[m[0]]!);

/// Se [text] tem todas as palavras de [query], sem ligar para acento,
/// maiúscula ou ordem. Busca vazia encontra tudo.
bool dsMatches(String text, String query) {
  final folded = dsFold(text);
  return dsFold(query).split(RegExp(r'\s+')).every(folded.contains);
}
