import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../tokens/ds_metrics.dart';
import 'ds_theme.dart';

/// Marca um trecho com fundo preenchido (`bgInverse`, `accent` ou status
/// sólido). Dentro dele o anel de foco usa `focusRingInverse`.
///
/// OBRIGATÓRIO nesses fundos: o anel padrão não atinge 3:1 sobre eles
/// (NBR 17060, 5.1.1.15 e 5.1.1.17).
class DsInverseSurface extends InheritedWidget {
  const DsInverseSurface({super.key, required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DsInverseSurface>() != null;

  @override
  bool updateShouldNotify(DsInverseSurface oldWidget) => false;
}

/// Anel de foco do sistema: 2px, afastado 2px do elemento.
///
/// Aparece com teclado, controle por botões ou D-pad. O foco do TalkBack e do
/// VoiceOver é desenhado pelo próprio leitor.
class DsFocusRing extends StatelessWidget {
  const DsFocusRing({
    super.key,
    required this.visible,
    required this.radius,
    this.inner = false,
    required this.child,
  });

  final bool visible;

  /// Raio do elemento envolvido.
  final double radius;

  /// Desenha por dentro, para elemento colado na borda da tela ou em outro.
  final bool inner;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = DsTheme.of(context).colors;
    return CustomPaint(
      foregroundPainter: visible
          ? _RingPainter(
              DsInverseSurface.of(context) ? c.focusRingInverse : c.focusRing,
              radius,
              inner,
            )
          : null,
      child: child,
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.color, this.radius, this.inner);

  final Color color;
  final double radius;
  final bool inner;

  @override
  void paint(Canvas canvas, Size size) {
    const half = DsSize.focusRingWidth / 2;
    final inflate = inner ? -half : DsSize.focusRingOffset + half;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        (Offset.zero & size).inflate(inflate),
        Radius.circular(math.max(0, radius + inflate)),
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = DsSize.focusRingWidth
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.color != color || old.radius != radius || old.inner != inner;
}
