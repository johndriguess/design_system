import 'package:flutter/foundation.dart' show mapEquals;
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../form/ds_form_field.dart';
import '../theme/ds_theme.dart';
import '../tokens/ds_metrics.dart';
import '../tokens/ds_typography.dart';
import 'button.dart';
import 'checkbox.dart' show DsGroupLegend;
import 'icon_button.dart';
import 'progress_bar.dart';
import 'spoken.dart';

enum DsFileStatus { ready, uploading, done, failed }

/// Um arquivo da lista. Imutável: o app troca por [copyWith] conforme envia.
@immutable
class DsFile {
  DsFile({
    Object? id,
    required this.name,
    required this.bytes,
    this.data,
    this.status = DsFileStatus.ready,
    this.progress = 0,
    this.error,
  }) : id = id ?? Object(),
       _refused = false;

  DsFile._refuse(DsFile f, String reason)
    : id = f.id,
      name = f.name,
      bytes = f.bytes,
      data = f.data,
      status = DsFileStatus.failed,
      progress = 0,
      error = reason,
      _refused = true;

  final Object id;

  /// Com a extensão: "contrato.pdf".
  final String name;
  final int bytes;

  /// O que o app precisa para enviar: o caminho, o `XFile`.
  final Object? data;
  final DsFileStatus status;

  /// 0 a 1, durante o envio.
  final double progress;

  /// Motivo, quando [status] é `failed`: "Não foi possível enviar. Verifique a
  /// conexão".
  final String? error;

  /// Recusado pelo campo, e não por falha no envio.
  final bool _refused;

  DsFile copyWith({DsFileStatus? status, double? progress, String? error}) =>
      DsFile(
        id: id,
        name: name,
        bytes: bytes,
        data: data,
        status: status ?? this.status,
        progress: progress ?? this.progress,
        error: error,
      );
}

/// De onde vem o arquivo: um botão para cada.
@immutable
class DsFileSource {
  const DsFileSource({
    required this.label,
    required this.icon,
    required this.onPick,
  });

  /// "Selecionar arquivo", "Tirar foto".
  final String label;
  final IconData icon;

  /// Abre o seletor do app. Lista vazia se a pessoa desistiu.
  final Future<List<DsFile>> Function() onPick;
}

/// Anexos de um formulário. Spec: `docs/components/file-field.md`.
///
/// O app escolhe o pacote que abre câmera e arquivos ([sources]) e guarda a
/// lista ([files]). O campo confere tipo, tamanho e quantidade.
class DsFileField extends DsFormField<List<DsFile>> {
  DsFileField({
    super.key,
    required super.label,
    super.name,
    required String super.help,
    super.requiredMessage,
    super.enabled,
    required this.files,
    required this.sources,
    required this.onAdd,
    required this.onRemove,
    this.onRetry,
    this.extensions = const [],
    this.maxBytes,
    this.maxFiles = 1,
  }) : assert(maxFiles > 0),
       super(
         initialValue: _accepted(files),
         validator: (_) {
           if (files.any((f) => f.status == DsFileStatus.failed)) {
             return 'Remova ou troque os arquivos com erro';
           }
           return files.any((f) => f.status == DsFileStatus.uploading)
               ? 'Aguarde o fim do envio dos arquivos'
               : null;
         },
         builder: (state) => (state as _DsFileFieldState)._buildField(),
       );

  final List<DsFile> files;

  /// De 1 a 3.
  final List<DsFileSource> sources;

  /// Arquivos novos, os recusados com `failed` e o motivo. Comece o envio só
  /// dos que vierem com `ready`.
  final ValueChanged<List<DsFile>> onAdd;
  final ValueChanged<DsFile> onRemove;

  /// Mostra "Tentar de novo" num envio que falhou. Não aparece em arquivo
  /// recusado: tentar de novo não resolveria.
  final ValueChanged<DsFile>? onRetry;

  /// Sem ponto: `['pdf', 'jpg']`. Vazia aceita tudo.
  final List<String> extensions;
  final int? maxBytes;

  /// Com 1, o arquivo novo substitui o anterior.
  final int maxFiles;

  /// Só o que serve conta como preenchido.
  static List<DsFile> _accepted(List<DsFile> files) => [
    for (final f in files)
      if (f.status != DsFileStatus.failed) f,
  ];

  @override
  DsFormFieldState<List<DsFile>> createState() => _DsFileFieldState();
}

String _size(int bytes) {
  const mb = 1024 * 1024;
  if (bytes < mb) return '${(bytes / 1024).ceil()} KB';
  final v = (bytes / mb).toStringAsFixed(1).replaceAll('.', ',');
  return '${v.endsWith(',0') ? v.substring(0, v.length - 2) : v} MB';
}

class _DsFileFieldState extends DsFormFieldState<List<DsFile>> {
  @override
  final FocusNode errorFocusNode = FocusNode();
  final _sourceKey = GlobalKey();
  final _removeKeys = <Object, GlobalKey>{};
  final _removeFocus = <Object, FocusNode>{};
  late Map<Object, DsFileStatus> _statuses;
  bool _picking = false;
  String? _message;

  @override
  DsFileField get widget => super.widget as DsFileField;

  Map<Object, DsFileStatus> _snapshot() => {
    for (final f in widget.files) f.id: f.status,
  };

  @override
  void initState() {
    super.initState();
    _statuses = _snapshot();
  }

  @override
  void didUpdateWidget(DsFileField old) {
    super.didUpdateWidget(old);
    setValue(DsFileField._accepted(widget.files));
    // Cópia própria, e não `old.files`: o app pode ter mudado a mesma lista.
    final before = _statuses;
    _statuses = _snapshot();
    // Progresso ou outro rebuild do app não apaga um erro do servidor.
    if (mapEquals(before, _statuses)) return;

    final news = [
      for (final f in widget.files)
        if (before[f.id] == DsFileStatus.uploading)
          if (f.status == DsFileStatus.done)
            '${f.name} enviado'
          else if (f.status == DsFileStatus.failed)
            '${f.name} não foi enviado',
    ];
    if (news.isNotEmpty) {
      _message = news.join('. ');
    } else if (widget.files.any(
      (f) =>
          before[f.id] == DsFileStatus.failed &&
          f.status == DsFileStatus.uploading,
    )) {
      // Nova tentativa: se falhar de novo, a mesma mensagem é dita de novo.
      _message = null;
    }
    _removeKeys.removeWhere((id, _) => !_statuses.containsKey(id));
    _removeFocus.removeWhere((id, node) {
      if (_statuses.containsKey(id)) return false;
      WidgetsBinding.instance.addPostFrameCallback((_) => node.dispose());
      return true;
    });
    if (hasError) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) validate();
      });
    }
  }

  @override
  void dispose() {
    errorFocusNode.dispose();
    for (final n in _removeFocus.values) {
      n.dispose();
    }
    super.dispose();
  }

  String? _refusal(DsFile f, int room) {
    final w = widget;
    final dot = f.name.lastIndexOf('.');
    final extension = dot < 0 ? '' : f.name.substring(dot + 1).toLowerCase();
    if (w.extensions.isNotEmpty &&
        !w.extensions.any((e) => e.toLowerCase() == extension)) {
      return 'Tipo não permitido. Envie ${_either(w.extensions)}';
    }
    if (w.maxBytes != null && f.bytes > w.maxBytes!) {
      return 'Maior que ${_size(w.maxBytes!)}';
    }
    if (room > 0) return null;
    return w.maxFiles == 1
        ? 'Só 1 arquivo é aceito'
        : 'Limite de ${w.maxFiles} arquivos atingido';
  }

  static String _either(List<String> extensions) {
    final names = [for (final e in extensions) e.toUpperCase()];
    return names.length == 1
        ? names.single
        : '${names.sublist(0, names.length - 1).join(', ')} ou ${names.last}';
  }

  Future<void> _pick(DsFileSource source) async {
    if (_picking) return;
    _picking = true;
    // Some enquanto o seletor está aberto, para uma mensagem igual ser dita de
    // novo.
    setState(() => _message = null);
    List<DsFile> picked;
    try {
      picked = await source.onPick();
    } on Object {
      if (mounted) {
        showError(
          'Não foi possível abrir. Confira nos ajustes do aparelho se o '
          'aplicativo tem permissão',
        );
        reveal();
      }
      return;
    } finally {
      _picking = false;
    }
    if (!mounted || picked.isEmpty) return;

    final single = widget.maxFiles == 1;
    final current = value ?? const <DsFile>[];
    var room = single ? 1 : widget.maxFiles - current.length;
    final added = [
      for (final f in picked)
        switch (_refusal(f, room)) {
          null => () {
            room--;
            return f;
          }(),
          final reason => DsFile._refuse(f, reason),
        },
    ];
    final ok = DsFileField._accepted(added);
    // Um arquivo recusado não derruba o que já estava certo.
    if (single && ok.isNotEmpty) [...widget.files].forEach(widget.onRemove);
    widget.onAdd(added);
    setState(
      () => _message = _summary(
        ok,
        added.where((f) => f.status == DsFileStatus.failed).toList(),
      ),
    );
  }

  static String _summary(List<DsFile> ok, List<DsFile> refused) => [
    if (ok.length == 1) '${ok.single.name} adicionado',
    if (ok.length > 1) '${ok.length} arquivos adicionados',
    if (refused.length == 1)
      '${refused.single.name} recusado. ${refused.single.error}',
    if (refused.length > 1) '${refused.length} arquivos recusados',
  ].join('. ');

  void _remove(DsFile file) {
    final i = widget.files.indexOf(file);
    final next = i + 1 < widget.files.length
        ? widget.files[i + 1]
        : i > 0
        ? widget.files[i - 1]
        : null;
    widget.onRemove(file);
    setState(() => _message = '${file.name} removido');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final (node, key) = next == null
          ? (errorFocusNode, _sourceKey)
          : (_removeFocus[next.id], _removeKeys[next.id]);
      node?.requestFocus();
      key?.currentContext?.findRenderObject()?.sendSemanticsEvent(
        const FocusSemanticEvent(),
      );
    });
  }

  Widget _buildField() {
    final ds = DsTheme.of(context);
    assert(
      widget.sources.isNotEmpty && widget.sources.length <= 3,
      'De 1 a 3 origens.',
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: DsSpace.s2,
      children: [
        DsGroupLegend(field: this),
        for (final (i, s) in widget.sources.indexed)
          DsButton(
            key: i == 0 ? _sourceKey : null,
            label: s.label,
            semanticContext: 'de ${widget.label}',
            icon: s.icon,
            fullWidth: true,
            focusNode: i == 0 ? errorFocusNode : null,
            onPressed: widget.enabled ? () => _pick(s) : null,
          ),
        DsSpoken(
          text: _message,
          child: _message == null
              ? null
              : Text(
                  _message!,
                  style: ds.text.sm.copyWith(color: ds.colors.textSecondary),
                ),
        ),
        for (final f in widget.files) _row(f),
      ],
    );
  }

  Widget _row(DsFile f) {
    final ds = DsTheme.of(context);
    final c = ds.colors;
    final failed = f.status == DsFileStatus.failed;
    final details = [
      _size(f.bytes),
      switch (f.status) {
        DsFileStatus.ready => 'Pronto para enviar',
        DsFileStatus.done => 'Enviado',
        // A barra e o erro, logo abaixo, já dizem.
        DsFileStatus.uploading || DsFileStatus.failed => null,
      },
    ].nonNulls.join(' · ');
    final error = failed ? f.error ?? 'Não foi possível enviar' : null;

    return Container(
      key: ValueKey(f.id),
      padding: const EdgeInsetsDirectional.only(
        start: DsSpace.s3,
        bottom: DsSpace.s2,
      ),
      decoration: BoxDecoration(
        color: c.bgSurface,
        borderRadius: ds.radiusControl,
        border: Border.all(
          color: failed ? c.statusDanger : c.borderSubtle,
          width: failed ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: DsSpace.s1,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: DsSpace.s2,
            children: [
              Expanded(
                child: Semantics(
                  container: true,
                  label: dsSentences([
                    f.name,
                    details.replaceAll(' · ', ', '),
                    if (error != null) 'Erro: $error',
                  ]),
                  child: ExcludeSemantics(
                    child: Padding(
                      padding: const EdgeInsets.only(top: DsSpace.s2),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: DsSpace.s1,
                        children: [
                          Text(
                            f.name,
                            style: ds.text.base.medium.copyWith(
                              color: c.textPrimary,
                            ),
                          ),
                          Text(
                            details,
                            style: ds.text.sm.copyWith(color: c.textSecondary),
                          ),
                          if (error != null) DsErrorText(error),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              DsIconButton(
                key: _removeKeys[f.id] ??= GlobalKey(),
                icon: Icons.close,
                label: 'Remover arquivo ${f.name}',
                focusNode: _removeFocus[f.id] ??= FocusNode(),
                onPressed: widget.enabled ? () => _remove(f) : null,
              ),
            ],
          ),
          if (f.status == DsFileStatus.uploading)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: DsSpace.s3),
              child: DsProgressBar(label: 'Enviando', value: f.progress),
            ),
          if (failed && widget.onRetry != null && !f._refused)
            DsButton(
              label: 'Tentar de novo',
              semanticContext: 'enviar ${f.name}',
              size: DsButtonSize.sm,
              onPressed: () => widget.onRetry!(f),
            ),
        ],
      ),
    );
  }
}
