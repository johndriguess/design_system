import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import 'pages.dart';

class FeedbackPage extends StatefulWidget {
  const FeedbackPage({super.key});

  @override
  State<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  DateTime? _expiresAt;
  bool _loading = false;

  Future<DateTime> _renew() async {
    await Future<void>.delayed(const Duration(seconds: 1));
    return DateTime.now().add(const Duration(minutes: 30));
  }

  @override
  Widget build(BuildContext context) => DsSessionTimeout(
    expiresAt: _expiresAt,
    onExtend: _renew,
    onSignOut: () => setState(() => _expiresAt = null),
    onExpire: () => setState(() => _expiresAt = null),
    child: DsScreen(
      title: 'Retorno',
      children: [
        DsSection(
          title: 'Avisos',
          children: [
            const DsAlert(
              title: 'Manutenção no domingo',
              message: 'O envio de cobranças para das 2h às 4h.',
            ),
            const DsAlert(
              tone: DsTone.success,
              message: 'Importação concluída: 48 clientes.',
            ),
            DsAlert(
              tone: DsTone.warning,
              title: 'Assinatura vence em 3 dias',
              message: 'Renove até 26/12/2026 para não perder o acesso.',
              actions: [
                DsButton(label: 'Renovar assinatura', onPressed: () {}),
              ],
            ),
            const DsAlert(
              tone: DsTone.danger,
              title: 'Não foi possível carregar os pagamentos',
              message: 'Verifique a conexão e tente de novo.',
            ),
          ],
        ),
        const DemoSection(
          title: 'Situação',
          children: [
            DsBadge('Recorrente'),
            DsBadge('Em análise', tone: DsTone.info),
            DsBadge('Paga', tone: DsTone.success),
            DsBadge('Vence hoje', tone: DsTone.warning),
            DsBadge('Vencida', tone: DsTone.danger),
            DsBadge.count(128, countLabel: 'faturas'),
          ],
        ),
        DemoSection(
          title: 'Por cima da tela',
          children: [
            DsButton(
              label: 'Arquivar cliente',
              onPressed: () => showDsToast(
                context,
                'Cliente arquivado',
                actionLabel: 'Desfazer',
                onAction: () => showDsToast(context, 'Cliente restaurado'),
              ),
            ),
            DsButton(
              label: 'Ver taxas',
              onPressed: () => showDsSheet<void>(
                context,
                title: 'Taxas por forma de pagamento',
                builder: (_) => const Text(
                  'Pix: sem taxa. Boleto: R\$ 1,99 por cobrança paga. '
                  'Cartão: 2,99% do valor.',
                ),
              ),
            ),
            DsButton(
              label: 'Simular fim da sessão',
              onPressed: () => setState(
                () => _expiresAt = DateTime.now().add(
                  const Duration(seconds: 65),
                ),
              ),
            ),
          ],
        ),
        DsSection(
          title: 'Carregamento',
          children: [
            DsButton(
              label: _loading ? 'Mostrar clientes' : 'Recarregar clientes',
              onPressed: () => setState(() => _loading = !_loading),
            ),
            DsLoadable(
              loading: _loading,
              loadingLabel: 'Carregando clientes',
              summary: _loading ? null : '1 cliente',
              child: _loading ? null : const DsCard(title: 'Ana', level: 3),
            ),
          ],
        ),
      ],
    ),
  );
}
