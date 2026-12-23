import 'package:flutter/material.dart';

import '../form/ds_form_field.dart';
import '../layout/list_screen.dart';
import '../theme/ds_surface.dart';
import '../theme/ds_theme.dart';
import '../tokens/ds_metrics.dart';
import 'empty_state.dart';
import 'modal.dart';
import 'option_tile.dart';
import 'pressable.dart';
import 'search_field.dart';

/// Uma entre 6 ou mais opções, numa lista que abre por cima da tela. Com muitas,
/// use [searchable]. Spec: `docs/components/select.md`.
class DsSelect<T extends Object> extends DsFormField<T> {
  DsSelect({
    super.key,
    required super.label,
    required this.options,
    super.name,
    super.help,
    super.requiredMessage,
    super.validator,
    super.initialValue,
    this.emptyLabel = 'Nenhuma',
    this.searchable = false,
    this.searchHelp,
    this.onChanged,
    super.onSaved,
    super.enabled,
  }) : super(builder: (state) => (state as _DsSelectState<T>)._buildField());

  final List<DsOption<T>> options;

  /// Opção que limpa a escolha. Só aparece em campo opcional. `null` quando
  /// sempre há um valor, como em "Ordenar por".
  final String? emptyLabel;

  /// Mais de 15 opções: abre uma tela cheia com busca.
  final bool searchable;

  /// O que dá para buscar: "Nome ou código do banco".
  final String? searchHelp;
  final ValueChanged<T?>? onChanged;

  @override
  DsFormFieldState<T> createState() => _DsSelectState<T>();
}

class _DsSelectState<T extends Object> extends DsChoiceFieldState<T> {
  @override
  final FocusNode errorFocusNode = FocusNode();

  @override
  DsSelect<T> get widget => super.widget as DsSelect<T>;

  @override
  void dispose() {
    errorFocusNode.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    // Na raiz: aberta num navegador interno, a lista ficaria atrás da navegação
    // inferior, que continuaria tocável.
    final navigator = Navigator.of(context, rootNavigator: true);
    // O registro separa "escolheu nenhuma" de "fechou sem escolher".
    final options = <_Option<T>>[
      if (widget.requiredMessage == null && widget.emptyLabel != null)
        (null, widget.emptyLabel!, null),
      for (final o in widget.options) (o.value, o.label, o.description),
    ];
    final themes = InheritedTheme.capture(from: context, to: navigator.context);
    final selected = value;
    final Route<({T? value})> route = widget.searchable
        ? MaterialPageRoute(
            fullscreenDialog: true,
            builder: (_) => themes.wrap(
              _SearchOptions<T>(
                title: widget.label,
                searchHelp: widget.searchHelp,
                options: options,
                selected: selected,
              ),
            ),
          )
        : dsSheetRoute(
            context,
            title: widget.label,
            builder: (_) =>
                _SelectOptions<T>(options: options, selected: selected),
          );
    final result = await navigator.push(route);
    if (!mounted) return;
    if (result != null && result.value != value) {
      didChange(result.value);
      widget.onChanged?.call(result.value);
    }
    // Só o foco do teclado: o do leitor o Navigator já devolve.
    errorFocusNode.requestFocus();
  }

  Widget _buildField() {
    final ds = DsTheme.of(context);
    final c = ds.colors;
    final selected = widget.options
        .where((o) => o.value == value)
        .firstOrNull
        ?.label;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: DsSpace.s2,
      children: [
        DsFieldHeader(field: this),
        Semantics(
          key: semanticsKey,
          container: true,
          button: true,
          enabled: widget.enabled,
          label: accessibleName,
          value: selected ?? 'Nada selecionado',
          child: DsPressable(
            onPressed: widget.enabled ? _open : null,
            focusNode: errorFocusNode,
            builder: (context, state) => ExcludeSemantics(
              child: Opacity(
                opacity: widget.enabled ? 1 : 0.5,
                child: DsFocusRing(
                  visible: state.focused,
                  radius: ds.brand.radiusControl,
                  child: Container(
                    constraints: const BoxConstraints(
                      minHeight: DsSize.controlMd,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: DsSpace.s3,
                      vertical: DsSpace.s2,
                    ),
                    decoration: BoxDecoration(
                      color: state.pressed ? c.bgMuted : c.bgSurface,
                      borderRadius: ds.radiusControl,
                      border: Border.all(
                        color: hasError ? c.statusDanger : c.borderControl,
                        width: hasError ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      spacing: DsSpace.s2,
                      children: [
                        Expanded(
                          child: Text(
                            selected ?? 'Selecione',
                            style: ds.text.base.copyWith(
                              color: selected == null
                                  ? c.textPlaceholder
                                  : c.textPrimary,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.expand_more,
                          size: DsSize.iconLg,
                          applyTextScaling: true,
                          color: c.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

typedef _Option<T> = (T?, String, String?);

class _SelectOptions<T> extends StatelessWidget {
  const _SelectOptions({required this.options, required this.selected});

  final List<_Option<T>> options;
  final T? selected;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [for (final o in options) _optionTile(context, o, selected)],
  );
}

Widget _optionTile<T>(BuildContext context, _Option<T> option, T? selected) {
  final (value, label, description) = option;
  return DsOptionTile(
    label: label,
    description: description,
    selected: value == selected,
    onPressed: () => Navigator.pop(context, (value: value)),
  );
}

/// Tela cheia, e não sheet: a lista é montada aos poucos e o teclado cabe.
class _SearchOptions<T> extends StatefulWidget {
  const _SearchOptions({
    required this.title,
    required this.searchHelp,
    required this.options,
    required this.selected,
  });

  final String title;
  final String? searchHelp;
  final List<_Option<T>> options;
  final T? selected;

  @override
  State<_SearchOptions<T>> createState() => _SearchOptionsState<T>();
}

class _SearchOptionsState<T> extends State<_SearchOptions<T>> {
  /// Sem acento uma vez só, e não a cada busca.
  late final _folded = [
    for (final (_, label, description) in widget.options)
      dsFold('$label ${description ?? ''}'),
  ];
  late List<_Option<T>> _found = widget.options;

  void _search(String query) {
    final words = dsFold(query).split(RegExp(r'\s+'));
    setState(
      () => _found = [
        for (final (i, o) in widget.options.indexed)
          if (words.every(_folded[i].contains)) o,
      ],
    );
  }

  @override
  Widget build(BuildContext context) => DsListScreen(
    title: widget.title,
    header: [
      DsSearchField(
        label: 'Buscar',
        help: widget.searchHelp,
        onSearch: _search,
      ),
    ],
    unit: (one: 'opção', many: 'opções'),
    itemCount: _found.length,
    // "Nenhuma" não é uma opção a contar.
    total: _found.where((o) => o.$1 != null).length,
    itemBuilder: (context, i) =>
        _optionTile(context, _found[i], widget.selected),
    empty: const DsEmptyState(
      title: 'Nenhuma opção encontrada',
      description: 'Confira o texto ou busque por uma parte do nome.',
    ),
  );
}
