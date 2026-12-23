# showDsToast

> Lote: 4 · Código: `lib/src/components/toast.dart` · Itens NBR 17060: 5.1.1.20, 5.1.2.6, 5.1.2.14

Confirma uma ação concluída, acima da navegação, sem tirar o foco do lugar.

```dart
showDsToast(context, 'Fatura 1048 enviada');

showDsToast(
  context,
  'Cliente arquivado',
  actionLabel: 'Desfazer',
  onAction: _desfazer,
);
```

- Só `success` (padrão) e `info`. Erro e atenção não podem sumir: um `assert` manda usar `DsAlert`.
- **NUNCA** como único lugar de uma informação necessária.
- **Não** use para o que já mudou à vista.
- Frase completa: "Fatura 1048 enviada", não "Sucesso".
- Chame **antes** do `Navigator.pop`: o toast continua na tela de baixo.
- Fica **atrás** de sheet e confirmação. Feche antes ou use `DsAlert` dentro.

| | Tempo |
|---|---|
| Sem ação | 6 s ou mais, conforme o tamanho do texto |
| Com ação | Fica até a pessoa agir ou fechar |

Um toast novo substitui o anterior. "Fechar mensagem" está sempre presente; arrastar é só um atalho.

## Critérios de aceite

- [x] Falado uma vez; a mesma mensagem de novo é falada de novo
- [x] Com ação, não some; continua ao voltar de tela
- [x] Texto longo a 200%, com a tela deitada, não sai da tela
- [ ] Toast logo após voltar de tela no VoiceOver: conferir se o nome da tela não corta a mensagem (manual)
