import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/ds_theme.dart';
import '../tokens/ds_metrics.dart';
import 'button.dart';
import 'icon_button.dart';
import 'tone.dart';

/// Confirma uma ação concluída, acima da navegação e sem tirar o foco do lugar.
/// Continua ao voltar de tela. Spec: `docs/components/toast.md`.
///
/// Só informação e sucesso: erro fica na tela, em `DsAlert`.
///
/// Some sozinho em 6 s ou mais, conforme o tamanho do texto. Com ação, fica até
/// a pessoa fechar. Um toast novo substitui o anterior.
///
/// Chame **antes** do `Navigator.pop`: depois, o [context] pode não valer.
void showDsToast(
  BuildContext context,
  String message, {
  DsTone tone = DsTone.success,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  assert(
    tone == DsTone.success || tone == DsTone.info,
    'Erro e atenção não podem sumir: use DsAlert.',
  );
  assert(
    (actionLabel == null) == (onAction == null),
    'actionLabel e onAction vêm juntos.',
  );
  final messenger = ScaffoldMessenger.of(context);
  // Sem isto, um "Desfazer" aberto prenderia os próximos na fila.
  messenger.clearSnackBars();
  messenger.showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      elevation: 0,
      // Senão a sombra é cortada.
      clipBehavior: Clip.none,
      backgroundColor: const Color(0x00000000),
      padding: EdgeInsets.zero,
      margin: const EdgeInsets.fromLTRB(DsSpace.s4, 0, DsSpace.s4, DsSpace.s4),
      duration: actionLabel != null
          ? const Duration(days: 1)
          : Duration(milliseconds: math.max(6000, message.length * 100)),
      // Fora da rolagem, o texto sobe para o nó do SnackBar, que já é vivo.
      content: Semantics(
        label: '${tone.spoken}: $message',
        child: _ToastBody(
          message: message,
          tone: tone,
          actionLabel: actionLabel,
          onAction: () {
            messenger.hideCurrentSnackBar();
            onAction?.call();
          },
          onClose: messenger.hideCurrentSnackBar,
        ),
      ),
    ),
  );
}

class _ToastBody extends StatelessWidget {
  const _ToastBody({
    required this.message,
    required this.tone,
    required this.actionLabel,
    required this.onAction,
    required this.onClose,
  });

  final String message;
  final DsTone tone;
  final String? actionLabel;
  final VoidCallback onAction;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final ds = DsTheme.of(context);
    final c = ds.colors;
    return Align(
      heightFactor: 1,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: DsSize.formMaxWidth,
          // Com texto muito grande ou tela deitada, rola em vez de sair da tela.
          maxHeight: MediaQuery.sizeOf(context).height * 0.4,
        ),
        decoration: BoxDecoration(
          color: c.bgRaised,
          borderRadius: ds.radiusContainer,
          border: Border.all(color: c.borderFloating),
          boxShadow: ds.shadowOverlay,
        ),
        child: SingleChildScrollView(
          primary: false,
          padding: const EdgeInsets.fromLTRB(
            DsSpace.s4,
            DsSpace.s1,
            DsSpace.s1,
            DsSpace.s1,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                // "Fechar" no topo: à vista mesmo com texto longo.
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: DsSpace.s2,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: DsSpace.s3),
                    child: Icon(
                      tone.icon,
                      size: DsSize.iconLg,
                      applyTextScaling: true,
                      color: tone.solid(c),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: DsSpace.s3),
                      child: ExcludeSemantics(
                        child: Text(
                          message,
                          style: ds.text.base.copyWith(color: c.textPrimary),
                        ),
                      ),
                    ),
                  ),
                  DsIconButton(
                    icon: Icons.close,
                    label: 'Fechar mensagem',
                    onPressed: onClose,
                  ),
                ],
              ),
              if (actionLabel != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: DsSpace.s1),
                  child: DsButton(
                    label: actionLabel!,
                    size: DsButtonSize.sm,
                    onPressed: onAction,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
