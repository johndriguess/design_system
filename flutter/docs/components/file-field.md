# DsFileField

> Lote: 5 · Código: `lib/src/components/file_field.dart` · Itens NBR 17060: 5.1.1.14, 5.1.1.20, 5.1.2.15

Anexos de um formulário. Regras comuns em [`form.md`](form.md).

O pacote **não** abre câmera nem arquivos: o app escolhe a biblioteca (`file_picker`, `image_picker`), guarda a lista e envia. O campo confere, mostra e avisa.

```dart
DsFileField(
  label: 'Contrato social',
  help: 'PDF ou JPG, até 10 MB', // tipos e tamanho, sempre
  requiredMessage: 'Envie o contrato social',
  extensions: const ['pdf', 'jpg', 'jpeg'],
  maxBytes: 10 * 1024 * 1024,
  files: _arquivos,
  sources: [
    DsFileSource(
      label: 'Tirar foto',
      icon: Icons.photo_camera_outlined,
      onPick: _tirarFoto, // devolve List<DsFile>; vazia se desistiu
    ),
    DsFileSource(
      label: 'Selecionar arquivo',
      icon: Icons.upload_file,
      onPick: _selecionar,
    ),
  ],
  onAdd: (novos) {
    setState(() => _arquivos = [..._arquivos, ...novos]);
    novos.where((f) => f.status == DsFileStatus.ready).forEach(_enviar);
  },
  onRemove: (f) => setState(
    () => _arquivos = [..._arquivos]..removeWhere((x) => x.id == f.id),
  ),
  onRetry: _enviar,
)
```

Durante o envio, troque o item: `f.copyWith(status: DsFileStatus.uploading, progress: 0.4)`. Compare sempre por `id`, porque `copyWith` cria outro objeto. Em `onRemove`, cancele o envio em andamento.

| Situação | O que o campo faz |
|---|---|
| Tipo, tamanho ou quantidade fora do limite | Entra na lista com o motivo; não conta como preenchido nem é enviado |
| `maxFiles: 1` (padrão) | O novo substitui o anterior, se for aceito |
| Envio em andamento | O formulário não passa: "Aguarde o fim do envio dos arquivos" |
| Falha no envio | `status: failed` e `error` com o motivo. Com `onRetry`, mostra "Tentar de novo" |
| Remover | O foco vai ao próximo arquivo, ao anterior ou ao botão de selecionar |
| O seletor lança erro | Mostra que não abriu e manda conferir a permissão |

- Sem foto ou arquivo como único caminho se a informação puder ser digitada.
- **NUNCA** peça a permissão da câmera antes de a pessoa tocar em "Tirar foto".

## Leitor de tela

Diz o que foi adicionado, recusado, enviado e removido, uma vez, numa linha que também está na tela. A porcentagem não é dita sozinha.

## Critérios de aceite

- [x] Recusado não satisfaz o obrigatório nem derruba o que já estava certo
- [x] Foco depois de remover, nos três casos
- [x] Erro do servidor continua até a lista mudar; recusa ou falha repetida é dita de novo
- [x] Desistir não muda nada; seletor que falha vira mensagem
- [ ] Volta da câmera e do seletor no TalkBack e no VoiceOver (manual)
