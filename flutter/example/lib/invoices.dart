import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import 'pages.dart';

const _invoices = [
  ('1048', 'Padaria Dois Irmãos', 1250.0, 'Vence em 05/01/2027', null),
  ('1047', 'Mercado São Jorge', 389.9, 'Venceu em 10/12/2026', DsTone.danger),
  ('1046', 'Oficina do Carlos', 2340.5, 'Paga em 02/12/2026', DsTone.success),
];

String _status(DsTone? tone) => switch (tone) {
  DsTone.danger => 'Vencida',
  DsTone.success => 'Paga',
  _ => 'Em aberto',
};

String _money(double v) {
  final cents = v.toStringAsFixed(2).split('.');
  final whole = cents[0].replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+$)'),
    (m) => '${m[1]}.',
  );
  return 'R\$ $whole,${cents[1]}';
}

class InvoicesPage extends StatefulWidget {
  const InvoicesPage({super.key});

  @override
  State<InvoicesPage> createState() => _InvoicesPageState();
}

class _InvoicesPageState extends State<InvoicesPage> {
  final _items = [..._invoices];
  bool _loading = false;

  Future<void> _refresh() async {
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    setState(() {
      _loading = false;
      _items
        ..clear()
        ..addAll(_invoices);
    });
  }

  void _create() => openPage(context, const NewInvoicePage(), closes: true);

  @override
  Widget build(BuildContext context) {
    final ds = DsTheme.of(context);
    final open = _items.where((i) => i.$5 != DsTone.success);
    return DsScreen(
      title: 'Faturas',
      actions: [
        DsIconButton(
          icon: Icons.refresh,
          label: 'Atualizar faturas',
          onPressed: _refresh,
        ),
        DsIconButton(
          icon: Icons.add,
          label: 'Criar fatura',
          onPressed: _create,
        ),
      ],
      children: [
        if (open.isNotEmpty)
          DsCard(
            title: 'A receber em dezembro',
            child: Text(
              _money(open.fold(0, (sum, i) => sum + i.$3)),
              style: ds.text.xl2.semibold.tabular,
            ),
          ),
        DsSection(
          title: 'Últimas faturas',
          children: [
            DsLoadable(
              loading: _loading,
              loadingLabel: 'Atualizando faturas',
              summary: switch (_items.length) {
                0 => null,
                1 => '1 fatura',
                final n => '$n faturas',
              },
              child: _items.isEmpty
                  ? DsEmptyState(
                      title: 'Nenhuma fatura',
                      description:
                          'As faturas que você criar aparecem aqui, com o '
                          'vencimento e a situação.',
                      level: 3,
                      action: DsButton(
                        label: 'Criar primeira fatura',
                        variant: DsButtonVariant.primary,
                        onPressed: _create,
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: DsSpace.s3,
                      children: [
                        for (final (number, client, value, date, tone)
                            in _items)
                          DsCard.tappable(
                            title: 'Fatura $number',
                            description: client,
                            onPressed: () async {
                              final deleted = await Navigator.push(
                                context,
                                MaterialPageRoute<bool>(
                                  builder: (_) => InvoicePage(
                                    number: number,
                                    client: client,
                                    value: _money(value),
                                    date: date,
                                  ),
                                ),
                              );
                              if (deleted ?? false) {
                                setState(
                                  () =>
                                      _items.removeWhere((i) => i.$1 == number),
                                );
                              }
                            },
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: DsSpace.s1,
                              children: [
                                Text(
                                  _money(value),
                                  style: ds.text.base.medium.tabular,
                                ),
                                Text(
                                  date,
                                  style: ds.text.sm.copyWith(
                                    color: ds.colors.textSecondary,
                                  ),
                                ),
                                DsBadge(_status(tone), tone: tone),
                              ],
                            ),
                          ),
                      ],
                    ),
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

  Future<void> _delete(BuildContext context) async {
    final confirmed = await showDsConfirm(
      context,
      title: 'Excluir a fatura $number?',
      message: 'A cobrança será cancelada. Não é possível desfazer.',
      confirmLabel: 'Excluir fatura',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    showDsToast(context, 'Fatura $number excluída');
    Navigator.pop(context, true);
  }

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
      DsButton(
        label: 'Excluir fatura',
        fullWidth: true,
        onPressed: () => _delete(context),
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
