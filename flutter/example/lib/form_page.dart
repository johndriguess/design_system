import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

const _cities = [
  ('Belém', 'Pará'),
  ('Belo Horizonte', 'Minas Gerais'),
  ('Brasília', 'Distrito Federal'),
  ('Campinas', 'São Paulo'),
  ('Campo Grande', 'Mato Grosso do Sul'),
  ('Cuiabá', 'Mato Grosso'),
  ('Curitiba', 'Paraná'),
  ('Florianópolis', 'Santa Catarina'),
  ('Fortaleza', 'Ceará'),
  ('Goiânia', 'Goiás'),
  ('João Pessoa', 'Paraíba'),
  ('Maceió', 'Alagoas'),
  ('Manaus', 'Amazonas'),
  ('Natal', 'Rio Grande do Norte'),
  ('Porto Alegre', 'Rio Grande do Sul'),
  ('Recife', 'Pernambuco'),
  ('Rio de Janeiro', 'Rio de Janeiro'),
  ('Salvador', 'Bahia'),
  ('São Luís', 'Maranhão'),
  ('São Paulo', 'São Paulo'),
  ('Teresina', 'Piauí'),
  ('Vitória', 'Espírito Santo'),
];

class FormPage extends StatefulWidget {
  const FormPage({super.key});

  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  final _form = GlobalKey<DsFormState>();
  final _name = TextEditingController();
  List<DsFile> _files = [];
  int _picked = 0;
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

  /// Num app: `file_picker`, `image_picker` ou o pacote que preferir.
  Future<List<DsFile>> _pick(String extension) async => [
    DsFile(name: 'contrato-${++_picked}.$extension', bytes: 1258291),
  ];

  Future<void> _upload(DsFile file) async {
    for (final progress in [0.0, 0.35, 0.7]) {
      if (!mounted) return;
      _replace(
        file.copyWith(status: DsFileStatus.uploading, progress: progress),
      );
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
    if (mounted) _replace(file.copyWith(status: DsFileStatus.done));
  }

  void _replace(DsFile now) => setState(
    () => _files = [for (final f in _files) f.id == now.id ? now : f],
  );

  void _add(List<DsFile> added) {
    setState(() => _files = [..._files, ...added]);
    added.where((f) => f.status == DsFileStatus.ready).forEach(_upload);
  }

  @override
  Widget build(BuildContext context) => DsScreen(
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
          DsDateField(
            label: 'Data de vencimento',
            requiredMessage: 'Informe a data de vencimento',
            firstDate: DateTime.now(),
            calendar: true,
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
          DsSelect(
            label: 'Cidade do cliente',
            searchable: true,
            searchHelp: 'Nome da cidade ou estado',
            options: [
              for (final (i, (city, state)) in _cities.indexed)
                DsOption(i, city, description: state),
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
          DsFileField(
            label: 'Contrato',
            help: 'PDF ou JPG, até 10 MB. Até 3 arquivos',
            extensions: const ['pdf', 'jpg'],
            maxBytes: 10 * 1024 * 1024,
            maxFiles: 3,
            files: _files,
            sources: [
              DsFileSource(
                label: 'Selecionar arquivo',
                icon: Icons.upload_file,
                onPick: () => _pick('pdf'),
              ),
              DsFileSource(
                label: 'Escolher da galeria',
                icon: Icons.photo_library_outlined,
                onPick: () => _pick('png'),
              ),
            ],
            onAdd: _add,
            onRemove: (f) => setState(
              () => _files = [..._files]..removeWhere((x) => x.id == f.id),
            ),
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
      if (_result != null)
        DsAlert(tone: DsTone.success, message: _result!, announce: true),
    ],
  );
}
