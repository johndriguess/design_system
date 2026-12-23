import 'package:flutter/material.dart';

import '../form/ds_form_field.dart';
import '../theme/ds_theme.dart';
import '../tokens/ds_metrics.dart';
import 'button_style.dart';
import 'calendar.dart';
import 'icon_button.dart';
import 'modal.dart';
import 'text_field.dart';

/// Datas sem hora, em `dd/mm/aaaa`.
abstract final class DsDate {
  static final _slashed = RegExp(r'^(\d{1,2})/(\d{1,2})/(\d{4})$');
  static final _digits = RegExp(r'^(\d{2})(\d{2})(\d{4})$');
  static final _iso = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  /// Lê `25/12/2026`, `5/2/2026`, `25122026`, `25-12-2026`, `25.12.2026` e
  /// `2026-12-25`. `null` se não for uma data que existe.
  static DateTime? parse(String text) {
    final parts = _parts(text);
    if (parts == null) return null;
    final (y, m, d) = parts;
    return m >= 1 && m <= 12 && d >= 1 && d <= daysInMonth(y, m)
        ? DateTime(y, m, d)
        : null;
  }

  static (int, int, int)? _parts(String text) {
    final t = text.trim();
    final iso = _iso.firstMatch(t);
    if (iso != null) {
      return (int.parse(iso[1]!), int.parse(iso[2]!), int.parse(iso[3]!));
    }
    final br =
        _slashed.firstMatch(t.replaceAll(RegExp(r'[./\-\s]+'), '/')) ??
        _digits.firstMatch(t);
    if (br == null) return null;
    return (int.parse(br[3]!), int.parse(br[2]!), int.parse(br[1]!));
  }

  /// O dia 0 do mês seguinte é o último deste.
  static int daysInMonth(int year, int month) =>
      DateTime.utc(year, month + 1, 0).day;

  static String format(DateTime date) =>
      '${'${date.day}'.padLeft(2, '0')}/${'${date.month}'.padLeft(2, '0')}/'
      '${'${date.year}'.padLeft(4, '0')}';

  /// Compara só o dia, sem hora nem fuso.
  static int compare(DateTime a, DateTime b) => _key(a).compareTo(_key(b));

  static int _key(DateTime d) => d.year * 10000 + d.month * 100 + d.day;
}

/// Data digitada em `dd/mm/aaaa`, com calendário opcional. Spec:
/// `docs/components/date-field.md`.
///
/// ```dart
/// DsDateField(
///   label: 'Data de vencimento',
///   requiredMessage: 'Informe a data de vencimento',
///   firstDate: DateTime.now(),
///   calendar: true,
///   onChanged: (data) => _vencimento = data,
/// )
/// ```
class DsDateField extends StatefulWidget {
  const DsDateField({
    super.key,
    required this.label,
    this.name,
    this.help,
    this.requiredMessage,
    this.initialValue,
    this.firstDate,
    this.lastDate,
    this.validator,
    this.calendar = false,
    this.birthday = false,
    this.onChanged,
    this.onSaved,
    this.enabled = true,
  });

  final String label;
  final String? name;

  /// Vem antes do formato, que está sempre na ajuda (NBR 17060, 5.1.1.14).
  final String? help;
  final String? requiredMessage;

  /// Se mudar depois, como num cadastro que ainda carregava, o campo acompanha.
  final DateTime? initialValue;

  /// Primeiro e último dia aceitos, inclusive.
  final DateTime? firstDate;
  final DateTime? lastDate;

  /// Regra a mais, para uma data que existe e está no intervalo.
  final String? Function(DateTime date)? validator;

  /// Botão que abre o calendário. Só para data próxima de hoje: ninguém navega
  /// 35 anos de mês em mês.
  final bool calendar;

  /// Data de nascimento: o aparelho pode preencher (5.1.1.13).
  final bool birthday;

  /// `null` enquanto o texto não for uma data.
  final ValueChanged<DateTime?>? onChanged;
  final ValueChanged<DateTime?>? onSaved;
  final bool enabled;

  static String _format(String text) {
    final date = DsDate.parse(text);
    return date == null ? text : DsDate.format(date);
  }

  static const _type = DsTextFieldType(
    keyboardType: TextInputType.datetime,
    format: _format,
  );
  static const _birthdayType = DsTextFieldType(
    keyboardType: TextInputType.datetime,
    autofillHints: [AutofillHints.birthday],
    format: _format,
  );

  @override
  State<DsDateField> createState() => _DsDateFieldState();
}

class _DsDateFieldState extends State<DsDateField> {
  late final _controller = TextEditingController(
    text: widget.initialValue == null
        ? ''
        : DsDate.format(widget.initialValue!),
  );
  final _field = GlobalKey<DsFormFieldState<String>>();

  @override
  void didUpdateWidget(DsDateField old) {
    super.didUpdateWidget(old);
    final now = widget.initialValue;
    if (now == old.initialValue) return;
    // Só se for outro dia: o app pode devolver aqui o que veio de `onChanged`,
    // e o texto pela metade não pode sumir.
    bool same() {
      final typed = DsDate.parse(_controller.text);
      return now == null || typed == null
          ? now == typed
          : DsDate.compare(now, typed) == 0;
    }

    if (same()) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || same()) return;
      _controller.text = now == null ? '' : DsDate.format(now);
      final field = _field.currentState;
      if (field != null && field.hasError) field.validate();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String? _validate(String? text) {
    if (text == null || text.trim().isEmpty) return null;
    final date = DsDate.parse(text);
    if (date == null) {
      return DsDate._parts(text) == null
          ? 'Informe a data no formato dd/mm/aaaa, por exemplo 25/12/2026'
          : 'Esta data não existe. Confira o dia e o mês';
    }
    final (first, last) = (widget.firstDate, widget.lastDate);
    if (first != null && DsDate.compare(date, first) < 0) {
      return 'Informe uma data a partir de ${DsDate.format(first)}';
    }
    if (last != null && DsDate.compare(date, last) > 0) {
      return 'Informe uma data até ${DsDate.format(last)}';
    }
    return widget.validator?.call(date);
  }

  Future<void> _openCalendar() async {
    final ds = DsTheme.of(context);
    final picked = await Navigator.of(context, rootNavigator: true).push(
      dsSheetRoute<DateTime>(
        context,
        title: widget.label,
        bleed: true,
        builder: (context) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DsCalendar(
              selected: DsDate.parse(_controller.text),
              firstDate: widget.firstDate,
              lastDate: widget.lastDate,
              onSelected: (date) => Navigator.pop(context, date),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                DsSpace.s4,
                DsSpace.s3,
                DsSpace.s4,
                0,
              ),
              child: Text(
                'Hoje está sublinhado.',
                style: ds.text.sm.copyWith(color: ds.colors.textSecondary),
              ),
            ),
          ],
        ),
      ),
    );
    if (!mounted || picked == null) return;
    _controller.text = DsDate.format(picked);
    // O campo não teve foco: sem isto, um erro anterior continuaria.
    _field.currentState?.validate();
    widget.onChanged?.call(picked);
  }

  @override
  Widget build(BuildContext context) => DsTextField(
    key: _field,
    label: widget.label,
    name: widget.name,
    help: dsSentences([
      widget.help,
      'Formato dd/mm/aaaa, por exemplo 25/12/2026',
    ]),
    type: widget.birthday ? DsDateField._birthdayType : DsDateField._type,
    requiredMessage: widget.requiredMessage,
    validator: _validate,
    controller: _controller,
    enabled: widget.enabled,
    onChanged: (text) => widget.onChanged?.call(DsDate.parse(text)),
    onSaved: (text) => widget.onSaved?.call(DsDate.parse(text ?? '')),
    action: widget.calendar
        ? DsIconButton(
            icon: Icons.calendar_month_outlined,
            label: 'Abrir calendário de ${widget.label}',
            variant: DsButtonVariant.secondary,
            onPressed: widget.enabled ? _openCalendar : null,
          )
        : null,
  );
}
