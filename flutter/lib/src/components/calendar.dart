import 'package:flutter/material.dart';

import '../theme/ds_surface.dart';
import '../theme/ds_theme.dart';
import '../tokens/ds_metrics.dart';
import '../tokens/ds_typography.dart';
import 'date_field.dart' show DsDate;
import 'icon_button.dart';
import 'pressable.dart';
import 'spoken.dart';

const _months = [
  'janeiro', 'fevereiro', 'março', 'abril', 'maio', 'junho', 'julho', //
  'agosto', 'setembro', 'outubro', 'novembro', 'dezembro',
];

/// De domingo a sábado.
const _weekdays = [
  'domingo', 'segunda-feira', 'terça-feira', 'quarta-feira', //
  'quinta-feira', 'sexta-feira', 'sábado',
];

/// Interno. Um mês por vez, no sheet do `DsDateField`.
///
/// Sete colunas dividem a largura toda: a 320, cada dia tem 45,7 x 48.
class DsCalendar extends StatefulWidget {
  const DsCalendar({
    super.key,
    this.selected,
    this.firstDate,
    this.lastDate,
    this.today,
    required this.onSelected,
  });

  final DateTime? selected;
  final DateTime? firstDate;
  final DateTime? lastDate;

  /// Para teste.
  final DateTime? today;
  final ValueChanged<DateTime> onSelected;

  @override
  State<DsCalendar> createState() => _DsCalendarState();
}

class _DsCalendarState extends State<DsCalendar> {
  late final DateTime _today = widget.today ?? DateTime.now();
  late DateTime _month;

  @override
  void initState() {
    super.initState();
    var start = widget.selected ?? _today;
    final (first, last) = (widget.firstDate, widget.lastDate);
    // Abre num mês com algum dia que dê para escolher.
    if (first != null && DsDate.compare(start, first) < 0) start = first;
    if (last != null && DsDate.compare(start, last) > 0) start = last;
    _month = DateTime(start.year, start.month);
  }

  bool _allowed(DateTime day) =>
      (widget.firstDate == null ||
          DsDate.compare(day, widget.firstDate!) >= 0) &&
      (widget.lastDate == null || DsDate.compare(day, widget.lastDate!) <= 0);

  void _move(int months) =>
      setState(() => _month = DateTime(_month.year, _month.month + months));

  @override
  Widget build(BuildContext context) {
    final ds = DsTheme.of(context);
    final c = ds.colors;
    final days = DsDate.daysInMonth(_month.year, _month.month);
    final lead = _month.weekday % 7;
    final name = _months[_month.month - 1];
    final title =
        '${name[0].toUpperCase()}${name.substring(1)} de '
        '${_month.year}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: DsSpace.s1),
          child: Row(
            children: [
              DsIconButton(
                icon: Icons.chevron_left,
                label: 'Mês anterior',
                onPressed: _allowed(DateTime(_month.year, _month.month, 0))
                    ? () => _move(-1)
                    : null,
              ),
              Expanded(
                child: DsSpoken(
                  text: title,
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: ds.text.base.semibold.copyWith(color: c.textPrimary),
                  ),
                ),
              ),
              DsIconButton(
                icon: Icons.chevron_right,
                label: 'Próximo mês',
                onPressed: _allowed(DateTime(_month.year, _month.month + 1))
                    ? () => _move(1)
                    : null,
              ),
            ],
          ),
        ),
        // Cada dia já diz o próprio dia da semana.
        ExcludeSemantics(
          child: Row(
            children: [
              for (final w in _weekdays)
                Expanded(
                  child: Text(
                    w[0].toUpperCase(),
                    textAlign: TextAlign.center,
                    style: ds.text.sm.medium.copyWith(color: c.textSecondary),
                  ),
                ),
            ],
          ),
        ),
        // Sempre 6 semanas: os botões de mês não mudam de lugar.
        for (var week = 0; week < 6; week++)
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: DsSize.touchTarget),
            child: Row(
              children: [
                for (var i = 0; i < 7; i++)
                  Expanded(
                    child: switch (week * 7 + i - lead + 1) {
                      final day when day >= 1 && day <= days => _day(day, i),
                      _ => const SizedBox(),
                    },
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _day(int day, int weekday) {
    final ds = DsTheme.of(context);
    final c = ds.colors;
    final date = DateTime(_month.year, _month.month, day);
    final selected =
        widget.selected != null && DsDate.compare(date, widget.selected!) == 0;
    final today = DsDate.compare(date, _today) == 0;
    final allowed = _allowed(date);
    return Semantics(
      container: true,
      button: true,
      enabled: allowed,
      selected: selected,
      label: [
        _weekdays[weekday],
        '$day de ${_months[date.month - 1]} de ${date.year}',
        if (today) 'hoje',
      ].join(', '),
      child: DsPressable(
        onPressed: allowed ? () => widget.onSelected(date) : null,
        builder: (context, state) => ExcludeSemantics(
          child: DsFocusRing(
            visible: state.focused,
            radius: ds.brand.radiusControl,
            inner: true,
            child: Container(
              constraints: const BoxConstraints(
                minHeight: DsSize.touchTarget,
                minWidth: double.infinity,
              ),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected
                    ? c.accent
                    : state.pressed
                    ? c.bgMuted
                    : const Color(0x00000000),
                borderRadius: ds.radiusControl,
              ),
              // Acima de 200% dois dígitos não cabem em 1/7 da tela.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '$day',
                  style: (selected ? ds.text.base.semibold : ds.text.base)
                      .tabular
                      .copyWith(
                        color: selected
                            ? c.onAccent
                            : allowed
                            ? c.textPrimary
                            : c.textSecondary,
                        decoration: TextDecoration.combine([
                          if (today) TextDecoration.underline,
                          if (!allowed) TextDecoration.lineThrough,
                        ]),
                        decorationThickness: 2,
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
