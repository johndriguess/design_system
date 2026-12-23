import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import 'pages.dart';

class FormPage extends StatefulWidget {
  const FormPage({super.key});

  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  final _form = GlobalKey<DsFormState>();
  final _name = TextEditingController();
  bool _loading = false;
  String? _result;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _result = null);
    if (!_form.currentState!.submit()) return;
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    setState(() {
      _loading = false;
      _result = 'Cobrança criada para ${_name.text}.';
    });
  }

  @override
  Widget build(BuildContext context) => DemoPage(
    title: 'Formulário',
    children: [
      DsForm(
        key: _form,
        children: [
          DsTextField(
            label: 'Nome do cliente',
            type: DsTextFieldType.personName,
            controller: _name,
            requiredMessage: 'Informe o nome do cliente',
          ),
          DsTextField(
            label: 'CPF',
            help: 'Com ou sem pontuação',
            type: DsTextFieldType.cpf,
            requiredMessage: 'Informe o CPF',
            validator: (v) => v!.replaceAll(RegExp(r'\D'), '').length == 11
                ? null
                : 'Informe o CPF com 11 números',
          ),
          DsTextField(
            label: 'E-mail',
            help: 'A cobrança será enviada para este endereço',
            type: DsTextFieldType.email,
            requiredMessage: 'Informe o e-mail',
            validator: (v) => v!.contains('@')
                ? null
                : 'Informe o e-mail completo, como nome@exemplo.com.br',
          ),
          DsTextField(
            label: r'Valor (R$)',
            help: 'Use vírgula para os centavos',
            type: DsTextFieldType.money,
            prefix: r'R$',
            requiredMessage: 'Informe o valor',
          ),
          DsSelect(
            label: 'Banco para depósito',
            requiredMessage: 'Escolha o banco',
            options: const [
              DsOption('001', 'Banco do Brasil'),
              DsOption('237', 'Bradesco'),
              DsOption('104', 'Caixa'),
              DsOption('341', 'Itaú'),
              DsOption('260', 'Nubank'),
              DsOption('033', 'Santander'),
            ],
          ),
          DsRadioGroup(
            label: 'Forma de pagamento',
            requiredMessage: 'Escolha a forma de pagamento',
            options: const [
              DsOption('pix', 'Pix'),
              DsOption(
                'boleto',
                'Boleto',
                description: 'Compensa em até 2 dias úteis',
              ),
              DsOption('cartao', 'Cartão de crédito'),
            ],
          ),
          DsCheckboxGroup(
            label: 'Avisar o cliente',
            options: const [
              DsOption('antes', '3 dias antes do vencimento'),
              DsOption('dia', 'No dia do vencimento'),
            ],
          ),
          DsTextField(
            label: 'Observação',
            help: 'Aparece na cobrança. Até 200 caracteres',
            type: DsTextFieldType.multilineText,
            characterLimit: 200,
          ),
          DsTextField(
            label: 'Senha de confirmação',
            type: DsTextFieldType.password,
          ),
          DsTextField(
            label: 'Número da cobrança',
            type: DsTextFieldType.text,
            initialValue: '2026-0148',
            readOnly: true,
          ),
          DsCheckbox(
            label: 'Confirmo os dados da cobrança',
            requiredMessage: 'Confirme os dados para continuar',
          ),
          DsButton(
            label: 'Criar cobrança',
            variant: DsButtonVariant.primary,
            fullWidth: true,
            loading: _loading,
            loadingLabel: 'Criando cobrança',
            onPressed: _submit,
          ),
        ],
      ),
      // Provisório até o Alert do lote 4.
      Semantics(container: true, liveRegion: true, child: Text(_result ?? '')),
    ],
  );
}
