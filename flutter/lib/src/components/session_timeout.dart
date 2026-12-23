import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/ds_theme.dart';
import '../tokens/ds_typography.dart';
import 'alert.dart';
import 'button.dart';
import 'modal.dart';
import 'tone.dart';

/// Avisa antes de a sessão expirar e deixa continuar (NBR 17060, 5.1.2.6).
/// Spec: `docs/components/session-timeout.md`.
///
/// Envolve a área logada, dentro de uma rota (não em `MaterialApp.builder`).
class DsSessionTimeout extends StatefulWidget {
  const DsSessionTimeout({
    super.key,
    required this.expiresAt,
    required this.onExtend,
    required this.onSignOut,
    required this.onExpire,
    this.warnBefore = const Duration(minutes: 2),
    this.now = DateTime.now,
    required this.child,
  });

  /// `null`: sem limite.
  final DateTime? expiresAt;

  /// Renova no servidor e devolve o novo horário. Se lançar erro, o aviso
  /// continua aberto e diz para tentar de novo.
  final Future<DateTime> Function() onExtend;
  final VoidCallback onSignOut;

  /// Chamado uma vez. O app **deve** guardar o que estava sendo preenchido.
  final VoidCallback onExpire;

  final Duration warnBefore;

  /// Relógio, para teste.
  final DateTime Function() now;
  final Widget child;

  @override
  State<DsSessionTimeout> createState() => _DsSessionTimeoutState();
}

typedef _Status = ({Duration left, bool speak, bool extending, bool failed});

class _DsSessionTimeoutState extends State<DsSessionTimeout>
    with WidgetsBindingObserver {
  static const _marks = [Duration(seconds: 60), Duration(seconds: 15)];

  final _status = ValueNotifier<_Status>((
    left: Duration.zero,
    speak: false,
    extending: false,
    failed: false,
  ));
  late NavigatorState _navigator;
  DateTime? _expiresAt;
  Route<void>? _warning;
  Timer? _timer;
  bool _ended = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _expiresAt = widget.expiresAt;
    _checkAfterFrame();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _navigator = Navigator.of(context, rootNavigator: true);
  }

  @override
  void didUpdateWidget(DsSessionTimeout old) {
    super.didUpdateWidget(old);
    if (old.expiresAt != widget.expiresAt) {
      _expiresAt = widget.expiresAt;
      _ended = false;
      _checkAfterFrame();
    }
  }

  /// Em segundo plano os timers param: vale o horário, não a contagem.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _check();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    final navigator = _navigator;
    final warning = _warning;
    if (warning != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (navigator.mounted && warning.isActive) {
          navigator.removeRoute(warning);
        }
      });
    }
    super.dispose();
  }

  void _checkAfterFrame() =>
      WidgetsBinding.instance.addPostFrameCallback((_) => _check());

  void _check() {
    _timer?.cancel();
    if (!mounted || _ended) return;
    final expiresAt = _expiresAt;
    if (expiresAt == null) return _close();

    final left = expiresAt.difference(widget.now());
    if (left <= Duration.zero) {
      // Renovação em andamento decide: quem pediu a tempo não perde a sessão.
      if (_status.value.extending) return;
      _ended = true;
      _close();
      widget.onExpire();
      return;
    }
    if (left > widget.warnBefore) {
      _close();
      _timer = Timer(left - widget.warnBefore, _check);
      return;
    }

    final before = _status.value.left;
    final opening = _warning == null;
    _status.value = (
      left: left,
      speak: !opening && _marks.any((m) => before > m && left <= m),
      extending: _status.value.extending,
      failed: _status.value.failed && !opening,
    );
    if (opening) _open();
    _timer = Timer(const Duration(seconds: 1), _check);
  }

  void _open() {
    final route = dsDialogRoute<void>(
      context,
      (_) => ValueListenableBuilder(
        valueListenable: _status,
        builder: (context, status, _) => _Warning(
          status: status,
          onExtend: _extend,
          onSignOut: () {
            _ended = true;
            _timer?.cancel();
            _close();
            widget.onSignOut();
          },
        ),
      ),
    );
    _warning = route;
    unawaited(_navigator.push(route));
  }

  /// Pela rota, não com `pop`: pode haver outra por cima.
  void _close() {
    final warning = _warning;
    _warning = null;
    if (warning == null || !warning.isActive) return;
    if (warning.isCurrent) {
      _navigator.pop();
    } else {
      _navigator.removeRoute(warning);
    }
  }

  Future<void> _extend() async {
    if (_status.value.extending) return;
    _set(extending: true, failed: false);
    DateTime? renewed;
    try {
      renewed = await widget.onExtend();
    } on Object {
      renewed = null;
    }
    if (!mounted) return;
    if (renewed != null) _expiresAt = renewed;
    _set(extending: false, failed: renewed == null);
    _check();
  }

  void _set({required bool extending, required bool failed}) {
    _status.value = (
      left: _status.value.left,
      speak: false,
      extending: extending,
      failed: failed,
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _Warning extends StatelessWidget {
  const _Warning({
    required this.status,
    required this.onExtend,
    required this.onSignOut,
  });

  final _Status status;
  final VoidCallback onExtend;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final ds = DsTheme.of(context);
    final seconds = (status.left.inMilliseconds / 1000).ceil();
    final time = [
      if (seconds >= 60) '${seconds ~/ 60} min',
      if (seconds % 60 > 0) '${seconds % 60} s',
    ].join(' ');
    return PopScope(
      canPop: false,
      // Fechar sem renovar deixaria a sessão cair em silêncio.
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onExtend();
      },
      child: DsModalDialog(
        title: 'Sua sessão vai expirar',
        message: 'Continue conectado para não perder o que está fazendo.',
        children: [
          // Viva só nos marcos: a cada segundo o leitor não pararia de falar.
          Semantics(
            container: true,
            liveRegion: status.speak,
            child: Text(
              'Tempo restante: $time',
              style: ds.text.base.tabular.copyWith(
                color: ds.colors.textSecondary,
              ),
            ),
          ),
          if (status.failed)
            const DsAlert(
              tone: DsTone.danger,
              message:
                  'Não foi possível renovar a sessão. Verifique a conexão e '
                  'tente de novo.',
              announce: true,
            ),
          DsButton(
            label: 'Continuar conectado',
            variant: DsButtonVariant.primary,
            fullWidth: true,
            autofocus: true,
            loading: status.extending,
            loadingLabel: 'Renovando a sessão',
            onPressed: onExtend,
          ),
          DsButton(label: 'Sair', fullWidth: true, onPressed: onSignOut),
        ],
      ),
    );
  }
}
