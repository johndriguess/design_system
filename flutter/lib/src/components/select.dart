import 'package:flutter/material.dart';

import '../form/ds_form_field.dart';
import '../theme/ds_surface.dart';
import '../theme/ds_theme.dart';
import '../tokens/ds_metrics.dart';
import '../tokens/ds_typography.dart';
import 'heading.dart';
import 'icon_button.dart';
import 'pressable.dart';

/// Uma entre 6 e umas 15 opções, numa lista que abre por cima da tela. Spec:
/// `docs/components/select.md`.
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
    this.onChanged,
    super.onSaved,
    super.enabled,
  }) : super(builder: (state) => (state as _DsSelectState<T>)._buildField());

  final List<DsOption<T>> options;

  /// Opção que limpa a escolha. Só aparece em campo opcional.
  final String emptyLabel;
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
    final ds = DsTheme.of(context);
    final duration = DsMotion.of(context, DsMotion.slow);
    // O registro separa "escolheu nenhuma" de "fechou sem escolher".
    // Na raiz: aberta num navegador interno, a lista ficaria atrás da navegação
    // inferior, que continuaria tocável.
    final navigator = Navigator.of(context, rootNavigator: true);
    final route = ModalBottomSheetRoute<({T? value})>(
      capturedThemes: InheritedTheme.capture(
        from: context,
        to: navigator.context,
      ),
      isScrollControlled: true,
      useSafeArea: true,
      elevation: 0,
      backgroundColor: ds.colors.bgRaised,
      modalBarrierColor: ds.colors.bgScrim,
      barrierLabel: 'Fechar lista',
      barrierOnTapHint: 'Fechar',
      clipBehavior: Clip.antiAlias,
      constraints: const BoxConstraints(maxWidth: DsSize.formMaxWidth),
      shape: RoundedRectangleBorder(
        side: BorderSide(color: ds.colors.borderFloating),
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(ds.brand.radiusContainer),
        ),
      ),
      sheetAnimationStyle: AnimationStyle(
        duration: duration,
        reverseDuration: duration,
      ),
      builder: (_) => _SelectSheet<T>(
        title: widget.label,
        options: [
          if (widget.requiredMessage == null) (null, widget.emptyLabel, null),
          for (final o in widget.options) (o.value, o.label, o.description),
        ],
        selected: value,
      ),
    );
    final result = await navigator.push(route);
    if (!mounted) return;
    if (result != null && result.value != value) {
      didChange(result.value);
      widget.onChanged?.call(result.value);
    }
    errorFocusNode.requestFocus();
    // Enquanto o sheet sai, a tela de baixo está fora da leitura e o pedido de
    // foco se perderia.
    await route.completed;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) focusSemantics();
    });
    WidgetsBinding.instance.ensureVisualUpdate();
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

/// Interno. O bottom sheet público vem no lote 4.
class _SelectSheet<T> extends StatelessWidget {
  const _SelectSheet({
    required this.title,
    required this.options,
    required this.selected,
  });

  final String title;
  final List<(T?, String, String?)> options;
  final T? selected;

  @override
  Widget build(BuildContext context) {
    final ds = DsTheme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            DsSpace.s4,
            DsSpace.s2,
            DsSpace.s2,
            DsSpace.s2,
          ),
          child: Row(
            spacing: DsSpace.s2,
            children: [
              Expanded(
                child: DsHeading(title, level: 2, size: DsHeadingSize.lg),
              ),
              DsIconButton(
                icon: Icons.close,
                label: 'Fechar',
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
        Divider(color: ds.colors.borderSubtle),
        Flexible(
          child: SingleChildScrollView(
            // O sheet só protege o topo: sem isto a última opção fica sob a
            // barra do sistema.
            padding:
                const EdgeInsets.all(DsSpace.s2) +
                EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (value, label, description) in options)
                  _SheetOption(
                    label: label,
                    description: description,
                    selected: value == selected,
                    onPressed: () => Navigator.pop(context, (value: value)),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SheetOption extends StatelessWidget {
  const _SheetOption({
    required this.label,
    required this.description,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final String? description;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final ds = DsTheme.of(context);
    final c = ds.colors;
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: dsSentences([label, description]),
      child: DsPressable(
        onPressed: onPressed,
        builder: (context, state) => ExcludeSemantics(
          child: DsFocusRing(
            visible: state.focused,
            radius: ds.brand.radiusControl,
            child: Container(
              constraints: const BoxConstraints(minHeight: DsSize.touchTarget),
              padding: const EdgeInsets.symmetric(
                horizontal: DsSpace.s2,
                vertical: DsSpace.s3,
              ),
              decoration: BoxDecoration(
                color: state.pressed ? c.bgMuted : const Color(0x00000000),
                borderRadius: ds.radiusControl,
              ),
              child: Row(
                spacing: DsSpace.s2,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style:
                              (selected ? ds.text.base.semibold : ds.text.base)
                                  .copyWith(color: c.textPrimary),
                        ),
                        if (description != null)
                          Text(
                            description!,
                            style: ds.text.sm.copyWith(color: c.textSecondary),
                          ),
                      ],
                    ),
                  ),
                  if (selected)
                    Icon(
                      Icons.check,
                      size: DsSize.iconLg,
                      applyTextScaling: true,
                      color: c.textPrimary,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
