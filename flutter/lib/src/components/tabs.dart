import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import '../theme/ds_surface.dart';
import '../theme/ds_theme.dart';
import '../tokens/ds_metrics.dart';
import '../tokens/ds_typography.dart';
import 'pressable.dart';

@immutable
class DsTab {
  const DsTab({required this.label, required this.child});

  final String label;
  final Widget child;
}

/// Alterna entre partes da mesma tela. Spec: `docs/components/tabs.md`.
///
/// A aba só muda com toque, Enter ou Espaço, nunca ao receber foco (NBR 17060,
/// 5.1.2.11). Painel visitado mantém o estado.
class DsTabs extends StatefulWidget {
  const DsTabs({
    super.key,
    required this.tabs,
    this.initialIndex = 0,
    this.onChanged,
  });

  final List<DsTab> tabs;
  final int initialIndex;
  final ValueChanged<int>? onChanged;

  @override
  State<DsTabs> createState() => _DsTabsState();
}

class _DsTabsState extends State<DsTabs> {
  late int _index = widget.initialIndex;
  late final Set<int> _visited = {_index};

  @override
  void didUpdateWidget(DsTabs old) {
    super.didUpdateWidget(old);
    if (_index >= widget.tabs.length) {
      _index = widget.tabs.length - 1;
      _visited.add(_index);
    }
  }

  void _select(int index) {
    if (index == _index) return;
    setState(() {
      _index = index;
      _visited.add(index);
    });
    widget.onChanged?.call(index);
  }

  @override
  Widget build(BuildContext context) {
    final ds = DsTheme.of(context);
    final count = widget.tabs.length;
    assert(count >= 2 && count <= 5, 'De 2 a 5 abas.');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          role: SemanticsRole.tabBar,
          container: true,
          explicitChildNodes: true,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: ds.colors.borderSubtle)),
            ),
            // Quebra em vez de rolar: nenhuma aba fica escondida nem depende
            // de deslizar (5.1.2.12).
            child: Wrap(
              children: [
                for (final (i, tab) in widget.tabs.indexed)
                  _Tab(
                    label: tab.label,
                    position: 'aba ${i + 1} de $count',
                    selected: i == _index,
                    onPressed: () => _select(i),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: DsSpace.s6),
        for (final (i, tab) in widget.tabs.indexed)
          if (_visited.contains(i))
            Visibility(
              key: ValueKey(i),
              visible: i == _index,
              maintainState: true,
              child: Semantics(
                role: SemanticsRole.tabPanel,
                container: true,
                explicitChildNodes: true,
                child: tab.child,
              ),
            ),
      ],
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.position,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final String position;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final ds = DsTheme.of(context);
    final c = ds.colors;
    return Semantics(
      container: true,
      role: SemanticsRole.tab,
      button: true,
      selected: selected,
      // Android e iOS não recebem o papel de aba: vai no texto.
      label: '$label, $position',
      child: DsPressable(
        onPressed: onPressed,
        builder: (context, state) => ExcludeSemantics(
          child: DsFocusRing(
            visible: state.focused,
            radius: 0,
            inner: true,
            child: Container(
              constraints: const BoxConstraints(minHeight: DsSize.touchTarget),
              padding: const EdgeInsets.symmetric(
                horizontal: DsSpace.s3,
                vertical: DsSpace.s3,
              ),
              decoration: BoxDecoration(
                color: state.pressed ? c.bgMuted : null,
                border: Border(
                  bottom: BorderSide(
                    width: 2,
                    color: selected ? c.accent : const Color(0x00000000),
                  ),
                ),
              ),
              child: Text(
                label,
                style: (selected ? ds.text.sm.semibold : ds.text.sm).copyWith(
                  color: selected ? c.textPrimary : c.textSecondary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
