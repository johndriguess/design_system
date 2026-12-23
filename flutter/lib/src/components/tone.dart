import 'package:flutter/material.dart';

import '../tokens/ds_colors.dart';

/// Status de uma mensagem ou registro. Nunca só pela cor: vem com ícone,
/// prefixo falado ou texto (NBR 17060, 5.1.1.18).
enum DsTone {
  info('Informação', Icons.info_outline),
  success('Sucesso', Icons.check_circle_outline),
  warning('Atenção', Icons.warning_amber),
  danger('Erro', Icons.error_outline);

  const DsTone(this.spoken, this.icon);

  /// Lido antes do texto: "Erro: não foi possível…".
  final String spoken;
  final IconData icon;

  Color solid(DsColors c) => switch (this) {
    info => c.statusInfo,
    success => c.statusSuccess,
    warning => c.statusWarning,
    danger => c.statusDanger,
  };

  Color onSolid(DsColors c) => switch (this) {
    info => c.onStatusInfo,
    success => c.onStatusSuccess,
    warning => c.onStatusWarning,
    danger => c.onStatusDanger,
  };

  Color subtle(DsColors c) => switch (this) {
    info => c.statusInfoSubtle,
    success => c.statusSuccessSubtle,
    warning => c.statusWarningSubtle,
    danger => c.statusDangerSubtle,
  };
}
