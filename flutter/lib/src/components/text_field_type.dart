import 'package:flutter/services.dart';

/// Que dado o campo recebe: define teclado, preenchimento automático, correção
/// e formatação (NBR 17060, 5.1.1.13).
class DsTextFieldType {
  const DsTextFieldType({
    required this.keyboardType,
    this.autofillHints = const [],
    this.capitalization = TextCapitalization.none,
    this.autocorrect = false,
    this.suggestions = true,
    this.obscure = false,
    this.multiline = false,
    this.action = TextInputAction.next,
    this.format,
  });

  final TextInputType keyboardType;
  final List<String> autofillHints;
  final TextCapitalization capitalization;

  /// Correção automática. Só em texto corrido.
  final bool autocorrect;

  /// Sugestões do teclado. Desligar troca, no Android, o teclado do tipo pelo
  /// de senha visível: só em senha e códigos com letras.
  final bool suggestions;

  /// Esconde o valor e oferece "Mostrar senha".
  final bool obscure;
  final bool multiline;
  final TextInputAction action;

  /// Aplicado ao sair do campo, nunca durante a digitação. Devolve o texto
  /// intacto quando ele não está completo.
  final String Function(String text)? format;

  static const text = DsTextFieldType(
    keyboardType: TextInputType.text,
    capitalization: TextCapitalization.sentences,
    autocorrect: true,
  );
  static const multilineText = DsTextFieldType(
    keyboardType: TextInputType.multiline,
    capitalization: TextCapitalization.sentences,
    autocorrect: true,
    multiline: true,
    action: TextInputAction.newline,
  );
  static const search = DsTextFieldType(
    keyboardType: TextInputType.text,
    action: TextInputAction.search,
  );
  static const personName = DsTextFieldType(
    keyboardType: TextInputType.name,
    autofillHints: [AutofillHints.name],
    capitalization: TextCapitalization.words,
  );
  static const email = DsTextFieldType(
    keyboardType: TextInputType.emailAddress,
    autofillHints: [AutofillHints.email],
  );
  static const phone = DsTextFieldType(
    keyboardType: TextInputType.phone,
    autofillHints: [AutofillHints.telephoneNumber],
    format: formatPhone,
  );
  static const cep = DsTextFieldType(
    keyboardType: TextInputType.number,
    autofillHints: [AutofillHints.postalCode],
    format: formatCep,
  );
  static const cpf = DsTextFieldType(
    keyboardType: TextInputType.number,
    format: formatCpf,
  );

  /// Teclado de texto: o CNPJ pode ter letras.
  static const cnpj = DsTextFieldType(
    keyboardType: TextInputType.text,
    capitalization: TextCapitalization.characters,
    suggestions: false,
    format: formatCnpj,
  );

  /// Valor com vírgula. Use `prefix: 'R$'` e diga a unidade no rótulo.
  static const money = DsTextFieldType(
    keyboardType: TextInputType.numberWithOptions(decimal: true),
  );
  static const integer = DsTextFieldType(keyboardType: TextInputType.number);

  /// `TextInputType.visiblePassword` não serve: no Android, vira senha visível
  /// mesmo com o texto oculto.
  static const password = DsTextFieldType(
    keyboardType: TextInputType.text,
    suggestions: false,
    autofillHints: [AutofillHints.password],
    obscure: true,
  );
  static const newPassword = DsTextFieldType(
    keyboardType: TextInputType.text,
    suggestions: false,
    autofillHints: [AutofillHints.newPassword],
    obscure: true,
  );

  /// Código por SMS ou e-mail: um campo só, nunca seis caixas.
  static const oneTimeCode = DsTextFieldType(
    keyboardType: TextInputType.number,
    autofillHints: [AutofillHints.oneTimeCode],
  );

  static String _digits(String s) => s.replaceAll(RegExp(r'\D'), '');

  static String formatCpf(String s) {
    final d = _digits(s);
    if (d.length != 11) return s;
    return '${d.substring(0, 3)}.${d.substring(3, 6)}.'
        '${d.substring(6, 9)}-${d.substring(9)}';
  }

  static String formatCnpj(String s) {
    final d = s.toUpperCase().replaceAll(RegExp('[^0-9A-Z]'), '');
    if (d.length != 14) return s;
    return '${d.substring(0, 2)}.${d.substring(2, 5)}.${d.substring(5, 8)}/'
        '${d.substring(8, 12)}-${d.substring(12)}';
  }

  static String formatCep(String s) {
    final d = _digits(s);
    return d.length == 8 ? '${d.substring(0, 5)}-${d.substring(5)}' : s;
  }

  static String formatPhone(String s) {
    var d = _digits(s);
    // Aceita o número colado com o código do Brasil.
    if (d.length > 11 && d.startsWith('55')) d = d.substring(2);
    if (d.length != 10 && d.length != 11) return s;
    final split = d.length - 4;
    return '(${d.substring(0, 2)}) ${d.substring(2, split)}-'
        '${d.substring(split)}';
  }
}
