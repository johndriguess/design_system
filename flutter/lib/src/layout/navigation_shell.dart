import 'package:flutter/material.dart';

import '../components/badge.dart';
import '../components/pressable.dart';
import '../components/tone.dart';
import '../theme/ds_surface.dart';
import '../theme/ds_theme.dart';
import '../tokens/ds_metrics.dart';
import '../tokens/ds_typography.dart';

/// Destino da navegação principal.
@immutable
class DsDestination {
  const DsDestination({
    required this.label,
    required this.icon,
    this.selectedIcon,
    this.count = 0,
    this.countLabel,
  }) : assert(
         count == 0 || countLabel != null,
         'countLabel diz o que é contado: "faturas em atraso".',
       );

  /// Uma palavra, igual ao título da tela. Até 12 letras com 3 destinos, até 8
  /// com 4 ou 5.
  final String label;
  final IconData icon;

  /// Versão preenchida do ícone.
  final IconData? selectedIcon;

  /// Pendências no destino. Zero não aparece; acima de 9 mostra "9+", e o
  /// leitor diz o número inteiro.
  final int count;
  final String? countLabel;
}

/// Navegação principal, embaixo e igual em todo o app (NBR 17060, 5.1.1.6 e
/// 5.1.1.10). Spec: `docs/components/navigation-shell.md`.
///
/// Controlada: o app guarda o destino e o estado das telas, com `IndexedStack`
/// ou com o roteador.
class DsNavigationShell extends StatelessWidget {
  const DsNavigationShell({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    required this.child,
  });

  final List<DsDestination> destinations;
  final int selectedIndex;

  /// Chamado também ao tocar no destino atual.
  final ValueChanged<int> onSelected;

  /// Tela do destino atual, com `DsScreen`.
  final Widget child;

  /// Interno. Se a tela está direto nesta moldura, sem navegador no meio.
  static bool namesScreensOf(BuildContext context, ModalRoute<Object?>? route) {
    final scope = context.dependOnInheritedWidgetOfExactType<_ShellScope>();
    return scope != null && scope.route == route;
  }

  @override
  Widget build(BuildContext context) {
    assert(
      destinations.length >= 3 && destinations.length <= 5,
      'De 3 a 5 destinos.',
    );
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: destinations[selectedIndex].label,
      child: Scaffold(
        body: _ShellScope(route: ModalRoute.of(context), child: child),
        bottomNavigationBar: _Bar(this),
      ),
    );
  }
}

class _ShellScope extends InheritedWidget {
  const _ShellScope({required this.route, required super.child});

  final ModalRoute<Object?>? route;

  @override
  bool updateShouldNotify(_ShellScope old) => old.route != route;
}

class _Bar extends StatelessWidget {
  const _Bar(this.shell);

  final DsNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final ds = DsTheme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ds.colors.bgSurface,
        border: Border(top: BorderSide(color: ds.colors.borderSubtle)),
      ),
      child: SafeArea(
        top: false,
        child: Align(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: DsSize.formMaxWidth),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final count = shell.destinations.length;
                final fits = _labelsFit(context, constraints.maxWidth / count);
                // Texto grande: 2 colunas sem ícone. O rótulo nunca some, é
                // cortado ou deixa de crescer.
                final columns = fits ? count : 2;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var row = 0; row < count; row += columns)
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (var i = row; i < row + columns; i++)
                              Expanded(
                                child: i < count
                                    ? _Item(
                                        destination: shell.destinations[i],
                                        position: '${i + 1} de $count',
                                        selected: i == shell.selectedIndex,
                                        showIcon: fits,
                                        onPressed: () => shell.onSelected(i),
                                      )
                                    : const SizedBox(),
                              ),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  bool _labelsFit(BuildContext context, double width) {
    final text = DsTheme.of(context).text;
    final base = DefaultTextStyle.of(context).style;
    final style = base.merge(text.sm.semibold);
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    );
    try {
      painter
        ..text = TextSpan(text: '9+', style: base.merge(text.xs.medium.tabular))
        ..layout();
      final iconWithCount =
          painter.textScaler.scale(DsSize.iconLg) +
          DsSpace.s1 +
          painter.width +
          2 * DsSpace.s2;
      return shell.destinations.every((d) {
        // Conta quem pode ter contagem, mesmo zerada: a barra não muda de
        // forma quando chega uma pendência.
        if (d.countLabel != null && iconWithCount > width - 2 * DsSpace.s1) {
          return false;
        }
        painter
          ..text = TextSpan(text: d.label, style: style)
          ..layout();
        // Maior palavra: o rótulo pode quebrar entre palavras, nunca no meio.
        return painter.minIntrinsicWidth <= width - 2 * DsSpace.s1;
      });
    } finally {
      painter.dispose();
    }
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.destination,
    required this.position,
    required this.selected,
    required this.showIcon,
    required this.onPressed,
  });

  final DsDestination destination;
  final String position;
  final bool selected;
  final bool showIcon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final ds = DsTheme.of(context);
    final c = ds.colors;
    final color = selected ? c.textPrimary : c.textSecondary;
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: [
        destination.label,
        if (destination.count > 0)
          '${destination.count} ${destination.countLabel}',
        position,
      ].join(', '),
      // A borda e o peso marcam o atual sem depender da cor (5.1.1.18).
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              width: 2,
              color: selected ? c.accent : const Color(0x00000000),
            ),
          ),
        ),
        child: DsPressable(
          onPressed: onPressed,
          builder: (context, state) => ExcludeSemantics(
            child: DsFocusRing(
              visible: state.focused,
              radius: 0,
              inner: true,
              child: Container(
                alignment: Alignment.center,
                color: state.pressed ? c.bgMuted : null,
                padding: const EdgeInsets.symmetric(
                  horizontal: DsSpace.s1,
                  vertical: DsSpace.s2,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: DsSpace.s1,
                  children: [
                    if (showIcon)
                      _WithCount(
                        destination.count,
                        Icon(
                          selected
                              ? destination.selectedIcon ?? destination.icon
                              : destination.icon,
                          size: DsSize.iconLg,
                          applyTextScaling: true,
                          color: color,
                        ),
                      ),
                    _WithCount(
                      showIcon ? 0 : destination.count,
                      Text(
                        destination.label,
                        textAlign: TextAlign.center,
                        style: (selected ? ds.text.sm.semibold : ds.text.sm)
                            .copyWith(color: color),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Contagem ao lado do ícone ou, sem ícone, do rótulo.
class _WithCount extends StatelessWidget {
  const _WithCount(this.count, this.child);

  final int count;
  final Widget child;

  @override
  Widget build(BuildContext context) => count == 0
      ? child
      : Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: DsSpace.s1,
          children: [
            child,
            DsBadge(count > 9 ? '9+' : '$count', tone: DsTone.danger),
          ],
        );
}
