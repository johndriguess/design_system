import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import 'pages.dart';

typedef _Invoice = ({
  int number,
  String client,
  double value,
  DateTime due,
  DsTone? tone,
});

const _clients = [
  'Padaria Dois Irmãos',
  'Mercado São Jorge',
  'Oficina do Carlos',
  'Farmácia Conceição',
  'Papelaria Horizonte',
];

/// 46 faturas: uma em aberto, uma vencida e o resto pago.
final List<_Invoice> _invoices = [
  (
    number: 1048,
    client: _clients[0],
    value: 1250,
    due: DateTime(2027, 1, 5),
    tone: null,
  ),
  (
    number: 1047,
    client: _clients[1],
    value: 389.9,
    due: DateTime(2026, 12, 10),
    tone: DsTone.danger,
  ),
  for (var i = 0; i < 44; i++)
    (
      number: 1046 - i,
      client: _clients[(i + 2) % _clients.length],
      value: 180 + (i * 137.5) % 2400,
      due: DateTime(2026, 12, 2 - i * 3),
      tone: DsTone.success,
    ),
];

String _status(DsTone? tone) => switch (tone) {
  DsTone.danger => 'Vencida',
  DsTone.success => 'Paga',
  _ => 'Em aberto',
};

/// O exemplo não depende do `intl`; num app, use `NumberFormat`.
String money(double v) {
  final cents = v.toStringAsFixed(2).split('.');
  final whole = cents[0].replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+$)'),
    (m) => '${m[1]}.',
  );
  return 'R\$ $whole,${cents[1]}';
}

enum _Sort { recent, due, value }

class InvoicesPage extends StatefulWidget {
  const InvoicesPage({super.key});

  @override
  State<InvoicesPage> createState() => _InvoicesPageState();
}

class _InvoicesPageState extends State<InvoicesPage> {
  static const _page = 20;

  final _all = [..._invoices];
  bool _loading = false;
  int _shown = _page;
  String _query = '';
  _Sort _sort = _Sort.recent;

  Future<void> _refresh() async {
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    setState(() {
      _loading = false;
      _shown = _page;
    });
  }

  Future<void> _loadMore() async {
    await Future<void>.delayed(const Duration(seconds: 1));
    if (mounted) setState(() => _shown += _page);
  }

  void _create() => openPage(context, const NewInvoicePage(), closes: true);

  void _remove(_Invoice i) => setState(() => _all.remove(i));

  Future<void> _open(_Invoice i) async {
    final deleted = await Navigator.push(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => InvoicePage(
          number: '${i.number}',
          client: i.client,
          value: money(i.value),
          date: 'Vencimento: ${DsDate.format(i.due)}',
        ),
      ),
    );
    if (deleted ?? false) _remove(i);
  }

  @override
  Widget build(BuildContext context) {
    final found = [
      for (final i in _all)
        if (dsMatches('${i.number} ${i.client}', _query)) i,
    ];
    switch (_sort) {
      case _Sort.recent:
        found.sort((a, b) => b.number.compareTo(a.number));
      case _Sort.due:
        found.sort((a, b) => a.due.compareTo(b.due));
      case _Sort.value:
        found.sort((a, b) => b.value.compareTo(a.value));
    }
    final count = found.length < _shown ? found.length : _shown;

    return DsListScreen(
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
      header: [
        DsSearchField(
          label: 'Buscar fatura',
          help: 'Número ou nome do cliente',
          onSearch: (q) => setState(() {
            _query = q;
            _shown = _page;
          }),
        ),
        DsSelect(
          label: 'Ordenar por',
          emptyLabel: null,
          initialValue: _sort,
          options: const [
            DsOption(_Sort.recent, 'Mais recentes'),
            DsOption(_Sort.due, 'Vencimento mais antigo'),
            DsOption(_Sort.value, 'Maior valor'),
          ],
          onChanged: (s) => setState(() => _sort = s ?? _sort),
        ),
      ],
      unit: (one: 'fatura', many: 'faturas'),
      itemCount: count,
      total: found.length,
      loading: _loading,
      onLoadMore: count < found.length ? _loadMore : null,
      itemBuilder: (context, index) {
        final i = found[index];
        return DsListItem(
          title: 'Fatura ${i.number}',
          description: '${i.client}. Vencimento: ${DsDate.format(i.due)}',
          value: money(i.value),
          badge: DsBadge(_status(i.tone), tone: i.tone),
          onPressed: () => _open(i),
          actions: [
            DsItemAction(
              label: 'Reenviar cobrança',
              onPressed: () =>
                  showDsToast(context, 'Fatura ${i.number} reenviada'),
            ),
            DsItemAction(
              label: 'Excluir fatura',
              destructive: true,
              onPressed: () async {
                if (await _confirmDelete(context, '${i.number}')) _remove(i);
              },
            ),
          ],
        );
      },
      empty: _query.isEmpty
          ? DsEmptyState(
              title: 'Nenhuma fatura',
              description:
                  'As faturas que você criar aparecem aqui, com o vencimento '
                  'e a situação.',
              action: DsButton(
                label: 'Criar primeira fatura',
                variant: DsButtonVariant.primary,
                onPressed: _create,
              ),
            )
          : DsEmptyState(
              title: 'Nenhuma fatura encontrada',
              description:
                  'Não há fatura com "$_query". Confira o número ou busque '
                  'por parte do nome do cliente.',
            ),
    );
  }
}

/// Confirma e avisa. Devolve se a fatura deve sair da lista.
Future<bool> _confirmDelete(BuildContext context, String number) async {
  final confirmed = await showDsConfirm(
    context,
    title: 'Excluir a fatura $number?',
    message: 'A cobrança será cancelada. Não é possível desfazer.',
    confirmLabel: 'Excluir fatura',
    destructive: true,
  );
  if (confirmed && context.mounted) {
    showDsToast(context, 'Fatura $number excluída');
  }
  return confirmed;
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
    final deleted = await _confirmDelete(context, number);
    if (deleted && context.mounted) Navigator.pop(context, true);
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
