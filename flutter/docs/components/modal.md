# showDsConfirm e showDsSheet

> Lote: 4 · Código: `lib/src/components/modal.dart` · Itens NBR 17060: 5.1.1.21, 5.1.1.23, 5.1.2.14, 5.1.2.16

| Situação | Use |
|---|---|
| Ação **sem volta** | **`showDsConfirm`** |
| Ação que dá para desfazer | Faça e ofereça "Desfazer" no `showDsToast` |
| Detalhe curto ou escolha, sem sair da tela | **`showDsSheet`** |
| Formulário | `DsScreen` numa rota com `fullscreenDialog: true` |
| Escolher uma opção num formulário | `DsSelect` |

## showDsConfirm

```dart
if (await showDsConfirm(
  context,
  title: 'Excluir a fatura 1048?',
  message: 'A cobrança será cancelada. Não é possível desfazer.',
  confirmLabel: 'Excluir fatura',
  destructive: true,
)) {
  await excluir();
}
```

| Parte | Escreva | Não escreva |
|---|---|---|
| `title` | "Excluir a fatura 1048?" | "Tem certeza?" |
| `message` | O que se perde | "Esta ação é irreversível" sozinho |
| `confirmLabel` | "Excluir fatura" | "Sim", "OK" |

- Devolve `true` só ao confirmar. "Cancelar" e o gesto de voltar devolvem `false`; tocar fora não faz nada.
- Com teclado, o foco começa em "Cancelar": Enter por engano não confirma.

## showDsSheet

```dart
showDsSheet<void>(
  context,
  title: 'Taxas por forma de pagamento',
  builder: (context) => const Taxas(),
);
```

- Já traz título, "Fechar", rolagem e espaço do teclado. O conteúdo inteiro rola, para caber a 200%.
- Fecha por "Fechar", toque fora, voltar ou o gesto de sair do VoiceOver, sempre respeitando `PopScope`. **Não** fecha arrastando.
- O resultado vem de `Navigator.pop(context, valor)`.

## Regras

- **NUNCA** modal sobre modal: um `assert` recusa. Exceções: `DsSelect` e o aviso de sessão.
- **NUNCA** abra sozinho (promoção, avaliação, novidade).

## Leitor de tela

Pergunta e consequência são lidas juntas, antes dos botões. No Android o modal tem o nome do título; no iOS o foco já cai no título. Ao fechar, o Flutter devolve o foco ao que abriu.

## Critérios de aceite

- [x] Nome no Android e no iOS; pergunta e consequência num nó
- [x] Enter ao abrir não confirma; tocar fora não fecha a confirmação
- [x] Tela deitada, 200% e teclado: tudo alcançável
- [ ] Foco ao abrir e ao fechar no TalkBack e no VoiceOver (manual)
