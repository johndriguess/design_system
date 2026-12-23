# DsAlert e DsLiveText

> Lote: 4 · Código: `lib/src/components/alert.dart`, `loading.dart` · Itens NBR 17060: 5.1.1.17, 5.1.1.18, 5.1.1.20

| Situação | Use |
|---|---|
| Aviso que precisa continuar visível | **`DsAlert`** |
| Erro geral de uma ação ("Não foi possível salvar") | **`DsAlert`** `danger`, acima do botão que falhou |
| Contagem ou resultado que muda ("12 faturas encontradas") | **`DsLiveText`** |
| Ação concluída, sem nada a decidir | `showDsToast` |
| Erro de um campo | O próprio campo, com `DsForm` |

```dart
if (_erro != null)
  DsAlert(
    tone: DsTone.danger,
    title: 'Não foi possível salvar',
    message: _erro!, // o que fazer
    announce: true,
  ),
```

| Parâmetro | Regra |
|---|---|
| `tone` | `info`, `success`, `warning`, `danger`. Define ícone, cor e prefixo falado ("Erro:") |
| `message` | O que houve e o que fazer. **NUNCA** "Algo deu errado" sozinho |
| `actions` | Até 2 `DsButton` secundários |
| `onDismiss` | Mostra "Fechar aviso". Só se fechar não esconder algo necessário |
| `announce` | `true` só no aviso que **surge** depois de uma ação. Num aviso que já abre com a tela, atropelaria o nome dela |

- Ao tentar de novo, apague o erro antes (`_erro = null`). A mesma mensagem, sem sair da tela, não é dita outra vez.
- Ponha o aviso perto de onde a pessoa está. No topo de uma tela rolada, ninguém vê.
- No máximo 2 avisos por tela.

## DsLiveText

Deixe **sempre montado** e troque o texto: `DsLiveText(_resultado)`. `null` não ocupa espaço.

- É dito quando o texto **muda**, não quando a tela abre nem ao voltar para ela.
- **NUNCA** atualize a cada tecla nem a cada segundo.
- Não existe anúncio invisível: o que o leitor diz também está na tela.

## Critérios de aceite

- [x] Um nó só, com prefixo, título e texto
- [x] Falado só com `announce`, uma vez; não repete ao voltar para a tela
- [ ] Anúncio no TalkBack e no VoiceOver (manual)
