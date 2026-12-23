import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/material.dart';

import '../form/ds_form_field.dart';
import '../theme/ds_theme.dart';
import '../tokens/ds_metrics.dart';
import 'button.dart';
import 'heading.dart';
import 'icon_button.dart';

/// Pede confirmação de uma ação **sem volta**. Devolve `true` só se a pessoa
/// confirmar. Spec: `docs/components/modal.md`.
///
/// ```dart
/// if (await showDsConfirm(
///   context,
///   title: 'Excluir a fatura 1048?',
///   message: 'A cobrança será cancelada. Não é possível desfazer.',
///   confirmLabel: 'Excluir fatura',
///   destructive: true,
/// )) excluir();
/// ```
Future<bool> showDsConfirm(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = 'Cancelar',
  bool destructive = false,
}) async {
  assert(debugNoModalOpen(context));
  final navigator = Navigator.of(context, rootNavigator: true);
  return await navigator.push(
        dsDialogRoute<bool>(
          context,
          (context) => DsModalDialog(
            title: title,
            message: message,
            children: [
              DsButton(
                label: confirmLabel,
                variant: destructive
                    ? DsButtonVariant.danger
                    : DsButtonVariant.primary,
                fullWidth: true,
                onPressed: () => Navigator.pop(context, true),
              ),
              DsButton(
                label: cancelLabel,
                fullWidth: true,
                // Enter por engano não confirma.
                autofocus: true,
                onPressed: () => Navigator.pop(context, false),
              ),
            ],
          ),
        ),
      ) ??
      false;
}

/// Detalhes ou escolhas curtas por cima da tela, com "Fechar". Spec:
/// `docs/components/modal.md`.
///
/// Formulário vai numa `DsScreen` com `fullscreenDialog`, não aqui.
Future<T?> showDsSheet<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
}) {
  assert(debugNoModalOpen(context));
  return Navigator.of(
    context,
    rootNavigator: true,
  ).push(dsSheetRoute<T>(context, title: title, builder: builder));
}

/// Interno. Recusa modal sobre modal: quem usa leitor de tela perde onde está.
bool debugNoModalOpen(BuildContext context) {
  Route<Object?>? top;
  // Só lê a rota de cima: o teste devolve sempre `true`, então nada sai.
  Navigator.of(context, rootNavigator: true).popUntil((route) {
    top = route;
    return true;
  });
  assert(
    top is! PopupRoute,
    'Modal sobre modal. Feche o atual ou faça a pergunta dentro dele.',
  );
  return true;
}

/// Interno. O toque fora não fecha.
DialogRoute<T> dsDialogRoute<T>(BuildContext context, WidgetBuilder builder) {
  final navigator = Navigator.of(context, rootNavigator: true);
  return DialogRoute<T>(
    context: navigator.context,
    themes: InheritedTheme.capture(from: context, to: navigator.context),
    barrierDismissible: false,
    barrierColor: DsTheme.of(context).colors.bgScrim,
    builder: builder,
  );
}

/// Interno. Sheet com o conteúdo inteiro rolando: parte fixa não caberia com
/// texto a 200%, teclado aberto ou tela deitada. Com [bleed], o conteúdo vai de
/// borda a borda.
ModalBottomSheetRoute<T> dsSheetRoute<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
  bool bleed = false,
}) {
  final ds = DsTheme.of(context);
  final navigator = Navigator.of(context, rootNavigator: true);
  return ModalBottomSheetRoute<T>(
    capturedThemes: InheritedTheme.capture(
      from: context,
      to: navigator.context,
    ),
    isScrollControlled: true,
    useSafeArea: true,
    // Arrastar fecharia sem consultar o PopScope.
    enableDrag: false,
    elevation: 0,
    backgroundColor: ds.colors.bgRaised,
    modalBarrierColor: ds.colors.bgScrim,
    // Nome diferente do botão, para o comando de voz não ficar em dúvida.
    barrierLabel: 'Fundo da tela',
    barrierOnTapHint: 'Fechar',
    clipBehavior: Clip.antiAlias,
    constraints: const BoxConstraints(maxWidth: DsSize.formMaxWidth),
    shape: RoundedRectangleBorder(
      side: BorderSide(color: ds.colors.borderFloating),
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(ds.brand.radiusContainer),
      ),
    ),
    builder: (context) => _ModalScope(
      title: title,
      child: SingleChildScrollView(
        // O sheet só protege o topo: aqui entram a barra do sistema e o teclado.
        padding:
            const EdgeInsets.symmetric(vertical: DsSpace.s4) +
            EdgeInsets.only(
              bottom:
                  MediaQuery.paddingOf(context).bottom +
                  MediaQuery.viewInsetsOf(context).bottom,
            ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: DsSpace.s4,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: DsSpace.s4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: DsSpace.s2,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: DsSpace.s2),
                      child: DsHeading(title, level: 2, size: DsHeadingSize.lg),
                    ),
                  ),
                  DsIconButton(
                    icon: Icons.close,
                    label: 'Fechar',
                    onPressed: () => Navigator.maybePop(context),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: bleed ? 0 : DsSpace.s4),
              child: builder(context),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Interno. Corpo de confirmação: pergunta e consequência num nó só.
class DsModalDialog extends StatelessWidget {
  const DsModalDialog({
    super.key,
    required this.title,
    required this.message,
    required this.children,
  });

  final String title;
  final String message;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final ds = DsTheme.of(context);
    return SafeArea(
      minimum: const EdgeInsets.all(DsSpace.s4),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: DsSize.dialogMaxWidth),
          child: _ModalScope(
            title: title,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: ds.colors.bgRaised,
                borderRadius: ds.radiusContainer,
                border: Border.all(color: ds.colors.borderFloating),
                boxShadow: ds.shadowOverlay,
              ),
              child: Material(
                type: MaterialType.transparency,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(DsSpace.s4),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: DsSpace.s3,
                    children: [
                      Semantics(
                        container: true,
                        header: true,
                        headingLevel: 2,
                        label: dsSentences([title, message]),
                        child: ExcludeSemantics(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: DsSpace.s2,
                            children: [
                              DsHeading(
                                title,
                                level: 2,
                                size: DsHeadingSize.lg,
                              ),
                              Text(
                                message,
                                style: ds.text.base.copyWith(
                                  color: ds.colors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: DsSpace.s1),
                      ...children,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Dá nome ao modal. No iOS fica sem nome, como no Material: o foco já cai no
/// título e ele seria lido duas vezes.
class _ModalScope extends StatelessWidget {
  const _ModalScope({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final silent =
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS;
    return Semantics(
      scopesRoute: true,
      namesRoute: !silent,
      explicitChildNodes: true,
      label: silent ? null : title,
      // Gesto de sair do VoiceOver (dois dedos em Z).
      onDismiss: () => Navigator.maybePop(context),
      child: child,
    );
  }
}
