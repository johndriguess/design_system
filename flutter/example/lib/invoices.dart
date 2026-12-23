import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import 'pages.dart';

const _invoices = [
  ('1048', 'Padaria Dois Irmãos', 'R\$ 1.250,00', 'Vence em 05/01/2027'),
  ('1047', 'Mercado São Jorge', 'R\$ 389,90', 'Venceu em 10/12/2026'),
  ('1046', 'Oficina do Carlos', 'R\$ 2.340,50', 'Paga em 02/12/2026'),
];

class InvoicesPage extends StatelessWidget {
  const InvoicesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final ds = DsTheme.of(context);
    return DsScreen(
      title: 'Faturas',
      actions: [
        DsIconButton(
          icon: Icons.add,
          label: 'Criar fatura',
          onPressed: () =>
              openPage(context, const NewInvoicePage(), closes: true),
        ),
      ],
      children: [
        DsCard(
          title: 'A receber em dezembro',
          description: '2 faturas em aberto',
          child: Text('R\$ 1.639,90', style: ds.text.xl2.semibold.tabular),
        ),
        DsSection(
          title: 'Últimas faturas',
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: DsSpace.s3,
              children: [
                for (final (number, client, value, date) in _invoices)
                  DsCard.tappable(
                    title: 'Fatura $number',
                    description: client,
                    onPressed: () => openPage(
                      context,
                      InvoicePage(
                        number: number,
                        client: client,
                        value: value,
                        date: date,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(value, style: ds.text.base.medium.tabular),
                        Text(
                          date,
                          style: ds.text.sm.copyWith(
                            color: ds.colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class InvoicePage extends StatelessWidget {
  const InvoicePage({
    super.key,
    required this.number,
    required this.client,
    required this.value,
    required this.date,
  });

  final String number;
  final String client;
  final String value;
  final String date;

  @override
  Widget build(BuildContext context) => DsScreen(
    title: 'Fatura $number',
    description: client,
    children: [
      DsTabs(
        tabs: [
          DsTab(
            label: 'Resumo',
            child: DsCard(
              title: 'Valor',
              description: date,
              actions: [DsButton(label: 'Reenviar cobrança', onPressed: () {})],
              child: Text(value),
            ),
          ),
          const DsTab(
            label: 'Itens',
            child: Text('Fornecimento de pães, dezembro'),
          ),
          const DsTab(
            label: 'Histórico',
            child: Text('Cobrança enviada por e-mail'),
          ),
        ],
      ),
    ],
  );
}

class NewInvoicePage extends StatefulWidget {
  const NewInvoicePage({super.key});

  @override
  State<NewInvoicePage> createState() => _NewInvoicePageState();
}

class _NewInvoicePageState extends State<NewInvoicePage> {
  final _form = GlobalKey<DsFormState>();

  @override
  Widget build(BuildContext context) => DsScreen(
    title: 'Cliente',
    step: (current: 1, total: 2),
    children: [
      DsForm(
        key: _form,
        children: [
          DsTextField(
            label: 'Nome do cliente',
            type: DsTextFieldType.personName,
            requiredMessage: 'Informe o nome do cliente',
          ),
          DsButton(
            label: 'Ir para valores',
            variant: DsButtonVariant.primary,
            fullWidth: true,
            onPressed: () {
              if (_form.currentState!.submit()) {
                openPage(context, const _ValuesPage());
              }
            },
          ),
        ],
      ),
    ],
  );
}

class _ValuesPage extends StatelessWidget {
  const _ValuesPage();

  @override
  Widget build(BuildContext context) => DsScreen(
    title: 'Valores',
    step: (current: 2, total: 2),
    children: [
      DsForm(
        children: [
          DsTextField(
            label: r'Valor (R$)',
            type: DsTextFieldType.money,
            prefix: r'R$',
          ),
          DsButton(
            label: 'Criar fatura',
            variant: DsButtonVariant.primary,
            fullWidth: true,
            onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
          ),
        ],
      ),
    ],
  );
}
