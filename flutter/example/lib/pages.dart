import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import 'data_page.dart';
import 'feedback_page.dart';
import 'form_page.dart';
import 'invoices.dart';
import 'settings.dart';

class DemoSection extends StatelessWidget {
  const DemoSection({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: DsSpace.s3,
    children: [
      DsHeading(title, level: 2),
      Wrap(spacing: DsSpace.s2, runSpacing: DsSpace.s2, children: children),
    ],
  );
}

void openPage(BuildContext context, Widget page, {bool closes = false}) =>
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => page, fullscreenDialog: closes),
    );

/// Raiz do app: três destinos, com as telas mantidas vivas.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;

  @override
  Widget build(BuildContext context) => DsNavigationShell(
    selectedIndex: _index,
    onSelected: (i) => setState(() => _index = i),
    destinations: const [
      DsDestination(
        label: 'Início',
        icon: Icons.home_outlined,
        selectedIcon: Icons.home,
      ),
      DsDestination(
        label: 'Faturas',
        icon: Icons.receipt_long_outlined,
        selectedIcon: Icons.receipt_long,
        count: 1,
        countLabel: 'vencida',
      ),
      DsDestination(
        label: 'Ajustes',
        icon: Icons.settings_outlined,
        selectedIcon: Icons.settings,
      ),
    ],
    child: IndexedStack(
      index: _index,
      children: const [StartPage(), InvoicesPage(), SettingsPage()],
    ),
  );
}

class StartPage extends StatelessWidget {
  const StartPage({super.key});

  @override
  Widget build(BuildContext context) => DsScreen(
    title: 'Início',
    description: 'Componentes e regras da NBR 17060',
    children: [
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: DsSpace.s3,
        children: [
          for (final (label, page) in const [
            ('Botões', ButtonsPage()),
            ('Formulário', FormPage()),
            ('Retorno e mensagens', FeedbackPage()),
            ('Gráficos e progresso', DataPage()),
            ('Cores', ColorsPage()),
            ('Tipografia', TypographyPage()),
            ('Auditoria de contraste', AuditPage()),
          ])
            DsCard.tappable(
              title: label,
              onPressed: () => openPage(context, page),
            ),
        ],
      ),
    ],
  );
}

class ButtonsPage extends StatefulWidget {
  const ButtonsPage({super.key});

  @override
  State<ButtonsPage> createState() => _ButtonsPageState();
}

class _ButtonsPageState extends State<ButtonsPage> {
  bool _loading = false;
  bool _favorite = false;

  Future<void> _save() async {
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final ds = DsTheme.of(context);
    void noop() {}
    return DsScreen(
      title: 'Botões',
      children: [
        DemoSection(
          title: 'Variantes',
          children: [
            DsButton(
              label: 'Criar fatura',
              variant: DsButtonVariant.primary,
              onPressed: noop,
            ),
            DsButton(label: 'Exportar CSV', onPressed: noop),
            DsButton(
              label: 'Limpar filtros',
              variant: DsButtonVariant.ghost,
              onPressed: noop,
            ),
            DsButton(
              label: 'Excluir fatura',
              variant: DsButtonVariant.danger,
              onPressed: noop,
            ),
          ],
        ),
        DemoSection(
          title: 'Tamanhos',
          children: [
            for (final (size, label) in [
              (DsButtonSize.sm, 'Filtrar período'),
              (DsButtonSize.md, 'Enviar cobrança'),
              (DsButtonSize.lg, 'Pagar R\$\u00A01.234,56'),
            ])
              DsButton(label: label, size: size, onPressed: noop),
          ],
        ),
        DemoSection(
          title: 'Estados',
          children: [
            DsButton(
              label: 'Salvar alterações',
              variant: DsButtonVariant.primary,
              icon: Icons.save_outlined,
              loading: _loading,
              loadingLabel: 'Salvando alterações',
              onPressed: _save,
            ),
            const DsButton(label: 'Reabrir fatura', onPressed: null),
            DsButton(
              label: 'Ver no mapa',
              opensExternally: true,
              onPressed: noop,
            ),
          ],
        ),
        DemoSection(
          title: 'Só ícone',
          children: [
            DsIconButton(icon: Icons.search, label: 'Buscar', onPressed: noop),
            DsIconButton(
              icon: Icons.filter_list,
              label: 'Filtrar',
              variant: DsButtonVariant.secondary,
              onPressed: noop,
            ),
            DsIconButton(
              icon: _favorite ? Icons.star : Icons.star_outline,
              label: 'Favoritar',
              pressed: _favorite,
              onPressed: () => setState(() => _favorite = !_favorite),
            ),
          ],
        ),
        DsInverseSurface(
          child: Container(
            color: ds.colors.bgInverse,
            padding: const EdgeInsets.all(DsSpace.s4),
            alignment: Alignment.centerLeft,
            child: DsButton(label: 'Desfazer exclusão', onPressed: noop),
          ),
        ),
      ],
    );
  }
}

class ColorsPage extends StatelessWidget {
  const ColorsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final ds = DsTheme.of(context);
    return DsScreen(
      title: 'Cores',
      children: [
        Column(
          spacing: DsSpace.s2,
          children: [
            for (final MapEntry(:key, value: color) in ds.colors.tokens.entries)
              MergeSemantics(
                child: Row(
                  spacing: DsSpace.s3,
                  children: [
                    Container(
                      width: 48,
                      height: 32,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: ds.radiusIndicator,
                        border: Border.all(color: ds.colors.borderControl),
                      ),
                    ),
                    Expanded(child: Text(key)),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class TypographyPage extends StatelessWidget {
  const TypographyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = DsTheme.of(context).text;
    return DsScreen(
      title: 'Tipografia',
      children: [
        for (final (name, style) in [
          ('xl4', t.xl4),
          ('xl3', t.xl3),
          ('xl2', t.xl2),
          ('xl', t.xl),
          ('lg', t.lg),
          ('base', t.base),
          ('sm', t.sm),
          ('xs', t.xs),
        ])
          Text('Fatura paga ($name)', style: style),
      ],
    );
  }
}

class AuditPage extends StatelessWidget {
  const AuditPage({super.key});

  @override
  Widget build(BuildContext context) {
    final ds = DsTheme.of(context);
    final results = DsContrast.measure(ds.colors)
      ..sort((a, b) => (a.pass ? 1 : 0) - (b.pass ? 1 : 0));
    final failures = results.where((r) => !r.pass).length;
    return DsScreen(
      title: 'Auditoria de contraste',
      children: [
        Text(
          failures == 0
              ? '${results.length} pares medidos, todos dentro do mínimo.'
              : '$failures de ${results.length} pares abaixo do mínimo.',
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: DsSpace.s3,
          children: [
            for (final r in results)
              MergeSemantics(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: DsSpace.s3,
                  children: [
                    Icon(
                      r.pass ? Icons.check : Icons.close,
                      semanticLabel: r.pass ? 'Passa' : 'Reprova',
                      color: r.pass
                          ? ds.colors.statusSuccessText
                          : ds.colors.statusDangerText,
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${r.pair.fg} sobre ${r.pair.bg}'),
                          Text(
                            '${_decimal(r.ratio)}:1, mínimo ${_decimal(r.pair.min)}:1',
                            style: ds.text.sm.tabular.copyWith(
                              color: ds.colors.textSecondary,
                            ),
                          ),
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

String _decimal(double v) => v.toStringAsFixed(2).replaceAll('.', ',');
